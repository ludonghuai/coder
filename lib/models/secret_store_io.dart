import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

import '../platform/data_dir.dart';
import '../platform/process_host.dart';
import '../platform/shell_command_io.dart' show windowsPowerShell;
import 'secret_store.dart';

/// The system's keychain: the login keychain on macOS, the user's DPAPI
/// on Windows, the Secret Service on Linux; a file only the user reads
/// where it cannot be used (a system stripped of it, a keychain that will
/// not open).
SecretStore systemSecretStore() {
  final directory = p.join(DataDirectory.current.path, 'secrets');
  final file = FileSecretStore(directory);
  final SecretStore system;
  if (Platform.isMacOS) {
    system = KeychainSecretStore();
  } else if (Platform.isWindows) {
    system = DpapiSecretStore(directory);
  } else {
    system = SecretServiceStore(fallback: file);
  }
  return FallbackSecretStore(system, fallback: file);
}

/// [primary], and [fallback] for what it fails to keep: a key goes to the
/// fallback only when the primary will not take it, and leaves it when
/// the primary next does.
class FallbackSecretStore implements SecretStore {
  FallbackSecretStore(this.primary, {required this.fallback});

  final SecretStore primary;
  final SecretStore fallback;

  @override
  Future<String?> read(String id) async {
    Object? failure;
    try {
      final value = await primary.read(id);
      if (value != null) return value;
    } catch (error) {
      // Missing altogether too: `security` not there (ProcessException),
      // crypt32.dll not there (ArgumentError).
      failure = error;
    }
    final value = await fallback.read(id);
    if (value == null && failure != null) throw _wrapped('read', failure);
    return value;
  }

  @override
  Future<void> write(String id, String value) async {
    try {
      await primary.write(id, value);
    } catch (_) {
      await fallback.write(id, value);
      return;
    }
    await fallback.delete(id);
  }

  @override
  Future<void> delete(String id) async {
    try {
      await primary.delete(id);
    } catch (_) {}
    await fallback.delete(id);
  }

  static SecretStoreException _wrapped(String what, Object error) =>
      error is SecretStoreException
      ? error
      : SecretStoreException('The key could not be $what: $error');
}

/// Runs [executable] with [arguments], [input] on its stdin.
typedef SecretCommand = Future<ProcessResult> Function(
  String executable,
  List<String> arguments, {
  String? input,
});

/// The default [SecretCommand]: the process the host starts, in its own
/// isolate.
///
/// One PowerShell launch is some 460 ms on Windows, and every launch made
/// on the window thread froze the window for that long — a storm of them
/// every five minutes held it for six seconds (2026-10-26).
Future<ProcessResult> _run(
  String executable,
  List<String> arguments, {
  String? input,
}) async {
  try {
    final process = await ProcessHost.start(ProcessSpec(executable, arguments));
    // Leniently: what goes to stderr is not always UTF-8 (PowerShell's
    // progress, in the system's code page on a Chinese Windows).
    const decoder = Utf8Decoder(allowMalformed: true);
    // Listened to from the start, an error carried into a value: one on a
    // stream nothing is listening to yet would be reported as unhandled,
    // and this store's failure is a [SecretStoreException].
    var out = '';
    var err = '';
    Object? streamError;
    final read = Future.wait<void>([
      process.stdout
          .transform(decoder)
          .join()
          .then<void>((text) {
            out = text;
          }, onError: (Object error) {
            streamError = error;
          }),
      process.stderr
          .transform(decoder)
          .join()
          .then<void>((text) {
            err = text;
          }, onError: (Object error) {
            streamError = error;
          }),
    ]);
    if (input != null) {
      try {
        process.write(utf8.encode(input));
      } on StateError {
        // Gone already: its exit code and stderr say why.
      }
    }
    process.closeStdin();
    final code = await process.exitCode.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
    // A grace, not a wait: a process killed above may leave its pipes to a
    // child, and the answer then is what came, with the exit code saying
    // the rest.
    await read.timeout(
      const Duration(seconds: 5),
      onTimeout: () => const <void>[],
    );
    if (streamError != null) {
      throw SecretStoreException('The secret could not be reached: $streamError');
    }
    return ProcessResult(process.pid, code, out, err);
  } on ProcessHostUnavailable catch (error) {
    throw SecretStoreException('The secret could not be reached: $error');
  }
}

/// The macOS login keychain, through `security`: generic passwords of
/// the service `BaoCode`, by account. The secret goes on its stdin (in
/// hex), never in a command line.
class KeychainSecretStore implements SecretStore {
  KeychainSecretStore({@visibleForTesting SecretCommand? run})
    : _command = run ?? _run;

  final SecretCommand _command;

  static const service = 'BaoCode';

  /// `security`'s "not found".
  static const _notFound = 44;

  /// The keychain new items go in, named in every command. Unnamed, `find`
  /// and the search of `add -U` go by the search list, which need not hold
  /// it (or stops at a keychain it cannot open): the keys read as none, and
  /// the add meets the item already there (-25299).
  late final Future<String?> _keychain =
      _command('/usr/bin/security', ['default-keychain', '-d', 'user']).then((
        result,
      ) {
        if (result.exitCode != 0) return null;
        final path = '${result.stdout}'.trim().replaceAll('"', '');
        return path.isEmpty ? null : path;
      }, onError: (_) => null);

  Future<ProcessResult> _find(String id, String? keychain) => _command(
    '/usr/bin/security',
    ['find-generic-password', '-s', service, '-a', id, '-w', ?keychain],
  );

  @override
  Future<String?> read(String id) async {
    final keychain = await _keychain;
    var result = await _find(id, keychain);
    if (keychain != null && result.exitCode != 0) {
      // Kept elsewhere in the search list, by an older version.
      final listed = await _find(id, null);
      if (listed.exitCode == 0 || result.exitCode == _notFound) result = listed;
    }
    if (result.exitCode == _notFound) return null;
    if (result.exitCode != 0) throw _failed('read', result);
    final value = '${result.stdout}'.replaceFirst(RegExp(r'\r?\n$'), '');
    return value.isEmpty ? null : value;
  }

  @override
  Future<void> write(String id, String value) async {
    final keychain = await _keychain;
    final hex = [
      for (final byte in utf8.encode(value))
        byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    final target = keychain == null ? '' : ' ${_quote(keychain)}';
    // Interactive: the command, the secret in it, read from stdin.
    Future<ProcessResult> add() => _command(
      '/usr/bin/security',
      ['-i'],
      input:
          'add-generic-password -U -s $service -a ${_quote(id)} -X $hex$target\n',
    );
    bool failed(ProcessResult result) =>
        result.exitCode != 0 || '${result.stderr}'.contains('error');
    var result = await add();
    if (failed(result) && '${result.stderr}'.contains('-25299')) {
      // There and not found all the same: replaced.
      await _delete(id, keychain);
      result = await add();
    }
    if (failed(result)) throw _failed('kept', result);
  }

  Future<void> _delete(String id, String? keychain) async {
    final result = await _command('/usr/bin/security', [
      'delete-generic-password',
      '-s',
      service,
      '-a',
      id,
      ?keychain,
    ]);
    if (result.exitCode != 0 && result.exitCode != _notFound) {
      throw _failed('removed', result);
    }
  }

  @override
  Future<void> delete(String id) async {
    final keychain = await _keychain;
    await _delete(id, keychain);
    if (keychain == null) return;
    // A copy an older version left elsewhere; a search list that fails is
    // no reason the key was not removed.
    try {
      await _delete(id, null);
    } on SecretStoreException catch (_) {}
  }

  static String _quote(String text) => '"${text.replaceAll('"', '')}"';
}

/// The user's DPAPI on Windows, through PowerShell: each secret encrypted
/// for the user, in a file of [directory].
class DpapiSecretStore implements SecretStore {
  DpapiSecretStore(this.directory, {@visibleForTesting SecretCommand? run})
    : _command = run ?? _run;

  final String directory;
  final SecretCommand _command;

  /// What each secret came to, per run: a decryption is a PowerShell
  /// launch, and a secret is read as often as it is needed (the forge
  /// reads its token on every request — some 120 launches in 36 seconds
  /// every five minutes, measured 2026-10-26). One decryption each, then.
  final Map<String, String> _values = {};

  /// The secrets being decrypted right now: a second [read] of one waits
  /// for that launch instead of starting another.
  final Map<String, Future<String?>> _reading = {};

  /// How many times each secret was changed here: a decryption that was
  /// under way when it changed does not write its answer over the change.
  final Map<String, int> _changed = {};

  /// No progress: PowerShell's first run of a session prepares its modules
  /// with a progress record on stderr.
  static const _prelude =
      r'$ErrorActionPreference = "Stop"; $ProgressPreference = "SilentlyContinue"; '
      r'Add-Type -AssemblyName System.Security; ';

  File _file(String id) => File(p.join(directory, '${_safe(id)}.dpapi'));

  Future<ProcessResult> _powershell(String script, String input) => _command(
    windowsPowerShell,
    ['-NoProfile', '-NonInteractive', '-Command', _prelude + script],
    input: input,
  );

  @override
  Future<String?> read(String id) async {
    final kept = _values[id];
    if (kept != null) return kept;
    final pending = _reading[id];
    if (pending != null) return pending;
    final changed = _changed[id] ?? 0;
    final reading = _decrypt(id);
    _reading[id] = reading;
    try {
      final value = await reading;
      // Kept only if the secret was not changed while it was being read:
      // what its file holds now is not what this launch read.
      if (value != null && (_changed[id] ?? 0) == changed) _values[id] = value;
      return value;
    } finally {
      _reading.remove(id);
    }
  }

  /// [id]'s secret out of its file: null when there is no file. A failure
  /// is not remembered — the next [read] tries again.
  Future<String?> _decrypt(String id) async {
    final file = _file(id);
    if (!file.existsSync()) return null;
    final result = await _powershell(
      r'$b = [Convert]::FromBase64String([Console]::In.ReadToEnd().Trim()); '
      r'$p = [Security.Cryptography.ProtectedData]::Unprotect($b, $null, "CurrentUser"); '
      r'[Console]::Out.Write([Convert]::ToBase64String($p))',
      await file.readAsString(),
    );
    if (result.exitCode != 0) throw _failed('read', result);
    try {
      return utf8.decode(base64.decode('${result.stdout}'.trim()));
    } on FormatException {
      throw const SecretStoreException(
        'The key could not be read: what is kept is not what this build wrote',
      );
    }
  }

  @override
  Future<void> write(String id, String value) async {
    final result = await _powershell(
      r'$b = [Convert]::FromBase64String([Console]::In.ReadToEnd().Trim()); '
      r'$p = [Security.Cryptography.ProtectedData]::Protect($b, $null, "CurrentUser"); '
      r'[Console]::Out.Write([Convert]::ToBase64String($p))',
      base64.encode(utf8.encode(value)),
    );
    if (result.exitCode != 0) throw _failed('kept', result);
    final file = _file(id);
    await file.parent.create(recursive: true);
    await file.writeAsString('${result.stdout}'.trim(), flush: true);
    _values[id] = value;
    _changed[id] = (_changed[id] ?? 0) + 1;
  }

  @override
  Future<void> delete(String id) async {
    _values.remove(id);
    _changed[id] = (_changed[id] ?? 0) + 1;
    final file = _file(id);
    if (file.existsSync()) await file.delete();
  }
}

/// The Secret Service (GNOME Keyring, KWallet), through `secret-tool`;
/// [fallback] where it is not installed.
class SecretServiceStore implements SecretStore {
  SecretServiceStore({
    required this.fallback,
    @visibleForTesting SecretCommand? run,
  }) : _command = run ?? _run;

  final SecretStore fallback;
  final SecretCommand _command;

  Future<bool>? _available;

  Future<bool> get _hasTool => _available ??= _command('which', [
    'secret-tool',
  ]).then((result) => result.exitCode == 0, onError: (_) => false);

  List<String> _attributes(String id) => ['service', 'baocode', 'account', id];

  @override
  Future<String?> read(String id) async {
    if (!await _hasTool) return fallback.read(id);
    final result = await _command('secret-tool', [
      'lookup',
      ..._attributes(id),
    ]);
    // Not found: exit 1 and nothing said.
    if (result.exitCode != 0) {
      if ('${result.stderr}'.trim().isEmpty) return fallback.read(id);
      throw _failed('read', result);
    }
    final value = '${result.stdout}';
    return value.isEmpty ? null : value;
  }

  @override
  Future<void> write(String id, String value) async {
    if (!await _hasTool) return fallback.write(id, value);
    final result = await _command('secret-tool', [
      'store',
      '--label=BaoCode: $id',
      ..._attributes(id),
    ], input: value);
    if (result.exitCode != 0) throw _failed('kept', result);
    await fallback.delete(id);
  }

  @override
  Future<void> delete(String id) async {
    if (await _hasTool) {
      await _command('secret-tool', ['clear', ..._attributes(id)]);
    }
    await fallback.delete(id);
  }
}

/// Files only the user reads (0600, in a folder of 0700; on Windows, the
/// profile's own: the data folder is the user's alone): for where the
/// system keeps no secrets.
class FileSecretStore implements SecretStore {
  FileSecretStore(this.directory);

  final String directory;

  File _file(String id) => File(p.join(directory, _safe(id)));

  @override
  Future<String?> read(String id) async {
    final file = _file(id);
    if (!file.existsSync()) return null;
    final value = await file.readAsString();
    return value.isEmpty ? null : value;
  }

  @override
  Future<void> write(String id, String value) async {
    final folder = Directory(directory);
    // No chmod on Windows (nor a process at all: a policy may refuse one).
    final posix = !Platform.isWindows;
    if (!folder.existsSync()) {
      await folder.create(recursive: true);
      if (posix) await Process.run('chmod', ['700', directory]);
    }
    final file = _file(id);
    // Made empty and closed to others before the secret goes in.
    await file.writeAsString('');
    if (posix) await Process.run('chmod', ['600', file.path]);
    await file.writeAsString(value, flush: true);
  }

  @override
  Future<void> delete(String id) async {
    final file = _file(id);
    if (file.existsSync()) await file.delete();
  }
}

/// [id] as a file name.
String _safe(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

SecretStoreException _failed(String what, ProcessResult result) {
  final said = '${result.stderr}'.trim();
  return SecretStoreException(
    'The key could not be $what${said.isEmpty ? ' (exit ${result.exitCode})' : ': $said'}',
  );
}
