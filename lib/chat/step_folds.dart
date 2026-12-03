import 'chat_models.dart';

part 'step_folds_boundaries.dart';

/// What a fold holds.
enum StepFoldKind {
  /// A run of quick steps: thoughts, reads, searches, commands.
  steps,

  /// A finished turn's work, all before its answer.
  work,
}

/// Items [start] to [end] (exclusive) of a history, shown as one line that
/// opens to them.
class StepFold {
  const StepFold(
    this.kind,
    this.start,
    this.end, {
    this.worked,
    this.stopped = false,
  });

  final StepFoldKind kind;
  final int start;
  final int end;

  /// How long the turn worked, for [StepFoldKind.work].
  final Duration? worked;

  /// The user stopped the turn, for [StepFoldKind.work].
  final bool stopped;

  /// The same for as long as the fold stands: a run of steps grows at its
  /// end, never its start.
  (StepFoldKind, int) get key => (kind, start);
}

/// What one row of the history shows: the line of each fold it begins,
/// and its own item unless a closed fold hides it.
typedef StepRow = ({StepFold? work, StepFold? steps, bool item});

/// How a history folds: each run of at least two quick steps into one line
/// ("Read 3 files, ran 2 commands"), and each finished turn's work into
/// one line before its answer ("Worked for 4m 32s"). Edits, subagents and
/// the agent's words stand apart: they break a run. A plan's card is never
/// folded.
///
/// Thoughts one after another, nothing between them, show as one (see
/// [mergeThoughts]): its row is the first's, the others show nothing.
class StepFolds {
  StepFolds._(
    this._steps,
    this._work,
    this._liveEnd,
    this._turnEnds,
    this._items,
    this._thoughtRuns,
    this._thoughtOf,
    this._supersededTodos,
    this._liveTodo,
  );

  /// Nothing folded.
  ///
  /// Shared: it is where a view starts, before its first fold. Never grown
  /// in place — [extend] would grow every view holding it.
  static final none = StepFolds._(
    <StepFold?>[],
    <StepFold?>[],
    null,
    <int, int>{},
    <ChatItem>[],
    <int, int>{},
    <int?>[],
    <int>{},
    null,
  );

  /// Folds the [count] items given by [itemAt]. While [live], the last turn
  /// is under way: it does not fold yet. [turns], when kept, say where the
  /// turns start (see [TurnMark]): each turn folds its own work only.
  factory StepFolds.of(
    int count,
    ChatItem Function(int index) itemAt, {
    required bool live,
    List<TurnMark> turns = const [],
  }) {
    final folds = StepFolds._(
      List<StepFold?>.filled(count, null, growable: true),
      List<StepFold?>.filled(count, null, growable: true),
      null,
      <int, int>{},
      [for (var i = 0; i < count; i++) itemAt(i)],
      <int, int>{},
      List<int?>.filled(count, null, growable: true),
      <int>{},
      null,
    );
    return folds.._rescan(0, live: live, turns: turns);
  }

  final List<StepFold?> _steps;
  final List<StepFold?> _work;
  final List<ChatItem> _items;

  /// Where each run of thoughts shown as one ends, by where it starts.
  final Map<int, int> _thoughtRuns;

  /// For each thought shown in an earlier one's row, where that run starts.
  final List<int?> _thoughtOf;

  /// Indices of earlier todo-list calls superseded by a newer one in the same
  /// turn: hidden from the chat stream so repeated TodoWrite calls do not stack.
  final Set<int> _supersededTodos;

  /// Index of the latest todo-list call of the live turn, if any.
  int? _liveTodo;

  /// Whether row [index] is an earlier todo-list call superseded by a newer one
  /// in the same turn.
  bool isSupersededTodo(int index) => _supersededTodos.contains(index);

  /// Whether row [index] is the active todo-list call of a live turn.
  bool isLiveTodo(int index) => _liveTodo == index;

  /// How many items it holds.
  int get count => _items.length;

  /// Where item [index] shows: the start of the run of thoughts it is one
  /// with, else itself.
  int rowOf(int index) => index >= 0 && index < _thoughtOf.length
      ? _thoughtOf[index] ?? index
      : index;

  /// Folds [count] items, [itemAt] giving them all, on from [this] as it
  /// was for the items before them: the last turn is read again, the
  /// history before stands as it was. Grows it in place, and returns it.
  StepFolds extend(
    int count,
    ChatItem Function(int index) itemAt, {
    required bool live,
    List<TurnMark> turns = const [],
  }) {
    assert(count >= _items.length, 'extend grows; it never cuts');
    if (count > _items.length) {
      _items.addAll([for (var i = _items.length; i < count; i++) itemAt(i)]);
      _steps.length = count;
      _work.length = count;
      _thoughtOf.length = count;
    }
    final from = _tailFrom(itemAt, count, turns);
    // A turn that was under way and has just ended (a prompt came after
    // it) folds now: it too is scanned again.
    final liveFrom = _liveStart;
    final start = liveFrom != null && liveFrom < from ? liveFrom : from;
    // What a turn ending changes may sit in place: its prompt's time, its
    // status row's place taken by the answer. Read again, not kept.
    for (var i = start; i < count; i++) {
      _items[i] = itemAt(i);
    }
    _steps.fillRange(start, count, null);
    _work.fillRange(start, count, null);
    _thoughtOf.fillRange(start, count, null);
    _thoughtRuns.removeWhere((run, _) => run >= start);
    _merged.removeWhere((run, _) => run >= start);
    // Only what a window read again ended at before: a turn's close moves
    // as its answer grows, and its start may sit before the mark (a queued
    // message taken up first). Nothing read again keeps every entry.
    if (start < count) _turnEnds.removeWhere((last, _) => last >= start);
    _rescan(start, live: live, turns: turns);
    return this;
  }

  /// Item [index] from now on is [item] (it grew): what the run of thoughts
  /// it is in shows is made again, with its new words.
  void refreshTail(int index, ChatItem item) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = item;
    _merged.remove(rowOf(index));
  }

  /// The first item the last turn reaches back to: where it starts when the
  /// feed keeps its turns, else its prompt, or the start of a run of
  /// thoughts or steps the history ends in.
  int _tailFrom(
    ChatItem Function(int index) itemAt,
    int count,
    List<TurnMark> turns,
  ) {
    if (turns.isNotEmpty) {
      final start = turns.last.start;
      // A mark out of the history is no boundary: the messages tell.
      if (start >= 0 && start <= count) return start;
    }
    var prompt = 0;
    for (var i = count - 1; i >= 0; i--) {
      if (itemAt(i) case UserMessageItem(queued: false)) {
        prompt = i;
        break;
      }
    }
    var thoughts = count;
    while (thoughts > 0 && itemAt(thoughts - 1) is ThinkingItem) {
      thoughts--;
    }
    var steps = count;
    while (steps > 0 && isQuickStep(itemAt(steps - 1))) {
      steps--;
    }
    final first = prompt < thoughts ? prompt : thoughts;
    return first < steps ? first : steps;
  }

  /// Scans the items from [from] on as [of] scans them all: the runs of
  /// thoughts and steps, and the turns' work.
  void _rescan(int from, {required bool live, required List<TurnMark> turns}) {
    final count = _items.length;

    // Within each turn (and before the first prompt, if any), the todo-list
    // calls but the latest are superseded: shown as a light milestone, so
    // repeated TodoWrite calls never clutter the conversation. The plan itself
    // is docked over the composer (see `TodoDock`).
    var todoFrom = from;
    while (todoFrom > 0) {
      if (_items[todoFrom] case UserMessageItem(queued: false)) break;
      todoFrom--;
    }
    _supersededTodos.removeWhere((i) => i >= todoFrom);
    _liveTodo = null;
    final todoPrompts = [
      for (var i = todoFrom; i < count; i++)
        if (_items[i] case UserMessageItem(queued: false)) i,
    ];
    int? partitionTodos(int start, int end) {
      int? latest;
      for (var i = start; i < end; i++) {
        if (!hasTodoList(_items[i])) continue;
        if (latest != null) _supersededTodos.add(latest);
        latest = i;
      }
      return latest;
    }

    if (todoPrompts.isEmpty) {
      final latest = partitionTodos(todoFrom, count);
      if (live) _liveTodo = latest;
    } else {
      if (todoPrompts.first > todoFrom) {
        partitionTodos(todoFrom, todoPrompts.first);
      }
      for (var t = 0; t < todoPrompts.length; t++) {
        final start = todoPrompts[t] + 1;
        final end = t + 1 < todoPrompts.length ? todoPrompts[t + 1] : count;
        final latest = partitionTodos(start, end);
        if (live && t == todoPrompts.length - 1) _liveTodo = latest;
      }
    }

    for (var start = from; start < count;) {
      if (_items[start] is! ThinkingItem) {
        start++;
        continue;
      }
      var end = start + 1;
      while (end < count && _items[end] is ThinkingItem) {
        end++;
      }
      if (end - start >= 2) {
        _thoughtRuns[start] = end;
        _thoughtOf.fillRange(start + 1, end, start);
      }
      start = end;
    }

    for (var start = from; start < count;) {
      if (!isQuickStep(_items[start])) {
        start++;
        continue;
      }
      var end = start;
      var actions = 0;
      while (end < count && isQuickStep(_items[end])) {
        if (_items[end] is! ThinkingItem) actions++;
        end++;
      }
      if (actions >= 2) {
        final fold = StepFold(StepFoldKind.steps, start, end);
        _steps.fillRange(start, end, fold);
      }
      start = end;
    }

    final windows = _boundaries(from, count, turns);
    for (var t = 0; t < windows.length; t++) {
      final window = windows[t];
      final start = window.start;
      final prompt = window.prompt ?? start;
      final worked = window.worked;
      var last = t + 1 < windows.length ? windows[t + 1].start - 1 : count - 1;
      while (last > prompt &&
          (_items[last] is UserMessageItem ||
              _items[last] is LiveStatusItem ||
              _isDivider(_items[last]))) {
        last--;
      }
      // If a finished reply was already delivered to the user before later
      // unprompted work (e.g. a queued teammate message or background task
      // notification), end this turn at that reply so later work never folds
      // the completed summary back into the turn's work.
      final replyEnd = _firstFinalReplyEnd(_items, prompt, last);
      // The turn under way, and any queued after it, are not done — unless
      // its own finished reply already landed and later unprompted work is
      // what is currently live.
      if (live && t == windows.length - 1 && replyEnd == null) break;
      if (worked == null) continue;
      if (replyEnd != null) last = replyEnd;
      // Ending in thoughts, it ends at the row they show in; its footer, if
      // it has a message to take it, there.
      final footer = window.prompt ?? start;
      if (last > start) _turnEnds[_thoughtOf[last] ?? last] = footer;
      if (last <= start) continue;
      // The answer: the words after its last step, thoughts among them.
      // Stopped with none, all of it folds but what was said of why (an
      // error); ended so on its own, it shows as it is.
      var answer = last + 1;
      if (_items[last] case final AssistantTextItem tail) {
        for (var i = last; i > start; i--) {
          if (_items[i] case final AssistantTextItem text) {
            // An earlier intermediate message whose finalReply was cleared
            // (e.g. before a background task_notification) stays folded.
            if (tail.finalReply && !text.finalReply) break;
            answer = i;
          } else if (_items[i] is! ThinkingItem) {
            break;
          }
        }
      } else if (window.stopped) {
        while (answer - 1 > start && _items[answer - 1] is NoticeItem) {
          answer--;
        }
      } else {
        continue;
      }
      // A plan's card stands out of it: the work folded is what came
      // after the last (carrying it out, once approved); the planning
      // before stays as it is.
      var fold = start;
      while (fold < answer && _items[fold] is UserMessageItem) {
        fold++;
      }
      for (var i = answer - 1; i >= fold; i--) {
        if (_items[i] is PlanItem) {
          fold = i + 1;
          break;
        }
      }
      final shown = _items
          .sublist(fold, answer)
          .where((item) => item is! ThinkingItem)
          .length;
      if (shown < 2) continue;
      final work = StepFold(
        StepFoldKind.work,
        fold,
        answer,
        worked: worked,
        stopped: window.stopped,
      );
      _work.fillRange(fold, answer, work);
    }

    var liveEnd = count;
    if (count > 0 && _items[count - 1] is LiveStatusItem) liveEnd--;
    _liveEnd = live ? liveEnd : null;
    _liveStart = live && windows.isNotEmpty ? windows.last.start : null;
  }

  // The windows: see step_folds_boundaries.dart.
  List<_TurnBoundary> _boundaries(int from, int count, List<TurnMark> turns) =>
      _boundariesOf(this, from, count, turns);

  /// The runs of thoughts as one, as asked for.
  final Map<int, ThinkingItem> _merged = {};

  /// What row [index] shows of [item], the item there: the thoughts of the
  /// run it starts as one, else [item] itself.
  ChatItem shownAt(int index, ChatItem item) {
    final end = _thoughtRuns[index];
    if (end == null) return item;
    return _merged[index] ??= mergeThoughts([
      for (var i = index; i < end; i++) _items[i] as ThinkingItem,
    ]);
  }

  /// Whether item [index] is a thought shown in an earlier one's row.
  bool _mergedAway(int index) =>
      index < _thoughtOf.length && _thoughtOf[index] != null;

  /// The last item row [index] shows: of a run of thoughts it starts, the
  /// run's last.
  int _rowEnd(int index) => switch (_thoughtRuns[index]) {
    final end? => end - 1,
    null => index,
  };

  /// For the last item of each finished turn timed, its prompt's index.
  final Map<int, int> _turnEnds;

  /// The prompt of the finished turn item [index] ends, if it ends one.
  int? turnEndingAt(int index) => _turnEnds[index];

  /// Where the live turn's items end (before its status row); null when
  /// no turn is under way.
  int? _liveEnd;

  /// The start of the window the turn under way is in, while one is: what to
  /// scan again when it ends.
  int? _liveStart;

  /// The run of steps item [index] is in, if folded.
  StepFold? stepsAt(int index) => index < _steps.length ? _steps[index] : null;

  /// The turn's work item [index] is in, if folded.
  StepFold? workAt(int index) => index < _work.length ? _work[index] : null;

  /// What row [index] (holding [item]) shows, with the folds [isOpen]
  /// says are open.
  StepRow rowAt(int index, ChatItem item, bool Function(StepFold) isOpen) {
    final work = workAt(index);
    final workLine = work?.start == index ? work : null;
    if (work != null && !isOpen(work)) {
      // Pictures made stand out of it, as the answer would show them.
      return (work: workLine, steps: null, item: standsOutOfWork(item));
    }
    final own = !_mergedAway(index);
    final steps = stepsAt(index);
    if (steps == null) return (work: workLine, steps: null, item: own);
    final stepsLine = steps.start == index ? steps : null;
    // Closed, a run still under way shows its last step as it goes.
    final shown =
        own &&
        (isOpen(steps) ||
            (_rowEnd(index) == steps.end - 1 &&
                steps.end == _liveEnd &&
                isUnderWay(shownAt(index, item))));
    return (work: workLine, steps: stepsLine, item: shown);
  }
}

/// Whether [item] is a non-failed todo call that carries a full todo list
/// (`TodoWrite` or `TaskList` with parsed items).
bool hasTodoList(ChatItem item) {
  if (item is! ToolCallItem ||
      item.kind != ToolKind.todo ||
      item.status == ToolStatus.failed) {
    return false;
  }
  return switch (item.tool) {
    'TodoWrite' => switch (item.input['todos']) {
      final List todos => todos.any((e) => e is Map),
      _ => false,
    },
    'TaskList' => _taskLinePattern.hasMatch(item.output ?? ''),
    _ => false,
  };
}

final _taskLinePattern = RegExp(r'^#\S+ \[\w+\] .+', multiLine: true);

/// Whether [item] is a quick step, folded with others like it: a thought,
/// or a tool call that only looks around or runs something. Not an edit
/// (shown on its own), a subagent, a message to another agent, a question
/// to the user (with what they answered), a goal proposed, pictures made,
/// a todo list snapshot (shown as a card or milestone), a refused call, nor
/// a command left running in the background.
bool isQuickStep(ChatItem item) => switch (item) {
  ThinkingItem() => true,
  ToolCallItem(:final kind, :final status) =>
    status != ToolStatus.denied &&
        !hasTodoList(item) &&
        switch (kind) {
          ToolKind.edit ||
          ToolKind.agent ||
          ToolKind.message ||
          ToolKind.question ||
          ToolKind.goal ||
          ToolKind.image => false,
          _ => true,
        },
  TerminalItem(:final background) => !background,
  _ => false,
};

/// Index of the last item of the first finished reply in `(prompt, last]`,
/// or null if none is marked [AssistantTextItem.finalReply].
///
/// Consecutive assistant text items (with only thoughts between them) remain
/// part of that reply; any intervening step (tool call, subagent, edit, etc.)
/// ends it so later unprompted work does not fold the finished reply.
int? _firstFinalReplyEnd(List<ChatItem> items, int prompt, int last) {
  int? first;
  for (var i = prompt + 1; i <= last; i++) {
    if (items[i] case AssistantTextItem(finalReply: true)) {
      first = i;
      break;
    }
  }
  if (first == null) return null;
  var end = first;
  for (var i = first + 1; i <= last; i++) {
    if (items[i] case AssistantTextItem(worked: null)) {
      end = i;
    } else if (items[i] is! ThinkingItem) {
      break;
    }
  }
  return end;
}

/// Whether [item] is a conversation divider (a kernel handoff or compaction
/// boundary) rather than part of a turn's output.
bool _isDivider(ChatItem item) => switch (item) {
  KernelSwitchItem() || NoticeItem(kind: NoticeKind.compaction) => true,
  _ => false,
};

/// Whether [item] shows though its turn's work is folded: pictures an
/// image model made, which are what the user asked for; questions the user
/// answered, and what they said.
bool standsOutOfWork(ChatItem item) => switch (item) {
  KernelSwitchItem() || NoticeItem(kind: NoticeKind.compaction) => true,
  ToolCallItem(kind: ToolKind.image, :final status, :final images) =>
    status == ToolStatus.succeeded && images.isNotEmpty,
  ToolCallItem(kind: ToolKind.question, :final status) =>
    status == ToolStatus.succeeded,
  _ => false,
};

/// Whether [item] is still going: a thought streaming, a call or command
/// running.
bool isUnderWay(ChatItem item) => switch (item) {
  ThinkingItem(:final streaming) => streaming,
  ToolCallItem(:final status) => status == ToolStatus.running,
  TerminalItem(:final status, :final background) =>
    status == CommandStatus.running && !background,
  _ => false,
};

/// [thoughts], one after another, as one: their words a blank line apart,
/// their times added up. A model may think in many parts in one reply
/// (each kept apart, to be sent back as it was), most without words: one
/// thought to the user, as long as they all took. Still streaming while
/// one of them is, its time counting on from where the others' ends.
ThinkingItem mergeThoughts(List<ThinkingItem> thoughts) {
  final took = thoughts.fold(0, (sum, thought) => sum + (thought.seconds ?? 0));
  final streaming = thoughts.where((thought) => thought.streaming).lastOrNull;
  return ThinkingItem(
    text: [
      for (final thought in thoughts)
        if (thought.text.trim() case final text when text.isNotEmpty) text,
    ].join('\n\n'),
    tokens: thoughts.fold(0, (sum, thought) => sum + thought.tokens),
    seconds: streaming == null ? took : null,
    startedAt: streaming?.startedAt?.subtract(Duration(seconds: took)),
  );
}

/// What a quick step did, as a run's line counts it.
enum StepAction { read, search, list, fetch, run, browse, use }

/// The steps of a run, counted by what they did.
class StepTally {
  StepTally([Iterable<ChatItem> items = const []]) {
    for (final item in items) {
      add(item);
    }
  }

  /// Counts [item] when it is a quick step.
  void add(ChatItem item) {
    if (!isQuickStep(item)) return;
    final action = switch (item) {
      ToolCallItem(:final kind) => switch (kind) {
        ToolKind.read => StepAction.read,
        ToolKind.grep || ToolKind.search => StepAction.search,
        ToolKind.listDir => StepAction.list,
        ToolKind.web => StepAction.fetch,
        ToolKind.command => StepAction.run,
        ToolKind.browser => StepAction.browse,
        _ => StepAction.use,
      },
      TerminalItem(:final command) => commandAction(command),
      _ => null,
    };
    if (action != null) counts[action] = (counts[action] ?? 0) + 1;
    if (item case ThinkingItem(:final seconds?)) thought += seconds;
  }

  /// By action, in the order the line says them.
  final Map<StepAction, int> counts = {};

  /// Seconds spent thinking, all thoughts together.
  int thought = 0;

  /// Whether nothing was counted.
  bool get isEmpty => counts.isEmpty && thought == 0;
}

/// What a shell command does, as far as its words tell: one that only
/// prints files reads, one that looks for something searches. Anything
/// else (chained, redirected, editing in place) runs.
StepAction commandAction(String command) {
  var line = command.trim();
  // Where it runs says nothing of what it does.
  line = line.replaceFirst(RegExp(r'^cd\s+[^;&|]+&&\s*'), '');
  // Nor does where its errors go.
  line = line.replaceAll(RegExp(r'\s2>(&1|/dev/null)'), '');
  if (line.contains(RegExp(r'[\n;>]|&&|\|\|'))) return StepAction.run;
  final words = line.split('|').first.trim().split(RegExp(r'\s+'));
  return switch (words.first) {
    'cat' || 'head' || 'tail' || 'nl' || 'bat' || 'less' => StepAction.read,
    'sed' when words.contains('-n') && !words.any((w) => w.startsWith('-i')) =>
      StepAction.read,
    'grep' || 'egrep' || 'rg' || 'ag' || 'find' || 'fd' => StepAction.search,
    'ls' || 'tree' => StepAction.list,
    _ => StepAction.run,
  };
}
