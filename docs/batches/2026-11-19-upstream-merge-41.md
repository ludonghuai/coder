# 2026-11-19 · upstream-merge-41
> 六段，一段一作者：§1 讨论（主 agent）· §2 批次任务与设计（eng-designer）· §3 设计评审（评审子代理）· §4 用户批准（主 agent）· §5 实施记录（eng-coder）· §6 验证与收口（父代理）。
> 每段只有一个作者：作者的段可 `append` 加内容、可就地改（`edit`，§4.19）；非作者一概拒。
> 编制：主 agent · 2026-11-19 · 来源 = 用户 2026-11-19 01:27「你把代码拉一下合并一下就行，thincoder也更新合并到82版本」。
> 台账 = #263（core · 归批）。前情 = docs/batches/2026-11-18-upstream-merge-8.md §6（已收口 2026-11-18）。
## §1 讨论（主 agent）
**状态行**：已收口 2026-11-19
<§1 模板占位：本批条目 / 关键判据 / 授权口径>

### 上游 41 提交（含 v2.0.3）并入

**事实**

- 上游 tip 前移 41 提交（新 tag `v2.0.3`）；本地 HEAD = `e94b17f6`。
- `git merge-tree --write-tree` 实测 **3 处真冲突**：`lib/kernel/claude_code/claude_code_translator.dart`、`lib/kernel/claude_code/claude_sdk_tools.dart`、`test/bots/bots_test.dart`。
- 已发起 `git merge origin/main`，三档带 `UU` 标记，工作树就地待解。

**三处冲突的性质（本轮实读）**

- **translator**：import 冲突。我方留 `host_tools.dart`；上游本批加了 `compaction_text.dart` 与 `l10n.dart` ⇒ 两侧都留。
- **claude_sdk_tools**：我方把 MCP 处理抽成 `HostTools.handle(message, call)`；上游仍在原件内联并**继续生长**（`_instructions` / `_tells` / `_offers` 这套按 cwd 过滤的新行为）。⇒ 留我方委托形态，把上游新体移植进 `HostTools`。
- **bots_test**：我方断言「不含 `bot_list_chats` 且 `serversFor` 为空」；上游改成「每个元素都不以 `bot_` 开头」的泛化断言。⇒ 取上游更宽的判据，保留我方的 `serversFor` 断言。

**已知边界**

- 本批**只做主仓**。`thincoder/` 合到 0.12.82 是另一个 git 仓（本地落后 100、领先 27、12 处冲突），本会话建不了跨仓批档，须在 `D:\baocode\thincoder` 锚定的会话里开批。
- 版本常量 `_thincoderVersion`（`tool/build_windows.dart` / `tool/build_macos.dart`）在树到 0.12.82 之后才可改，否则构建自检失败。

### 评审轮 1 裁决（changes-required · 1🔴 + 8🟡 + 7🔵 ⇒ 16 条全受理）

**🔴 #1 的方向（本批唯一新语义的验收）**

- 事实：`loadsTool` 是本批新成员，`host_tools_test.dart` 里不可能已有「门回真」的用例。
- 但 §2.7 把该路径的覆盖面写成了那个档 ⇒ 声称有覆盖、实际没有。
- 二选一：① 真加一条用例（该档进 §2.5 受影响表与 A2）；② 按 §7.6 的既成写法改成静态读数并写明「无现成用例承载」。

**修轮 9 定点（其余 15 条）**

- #2：条目 4（thincoder）进 §2.11 上抛项，写清另开批的锚定条件。
- #3：「两行」→「四处」，A6 按四个坐标核。
- #4：加合后对账验收（逐档 numstat → 命中 §3 登记行 / 零输出 = 纯上游面）。
- #5：合后形态只落 §2 / §3；§7.3 的 2026-11-04 行保留当时读数；§7.1 ③ 补第四项或注明出处。
- #6：结论行把「无跨档变更」（登记档）与结构档判断分开写，按存量债定论处理 `bots_test.dart`。
- #7：closest-precedent 坐标改「§3 行 + §7.1 代价段」，点名先例批 `f3a4ddb7`（2026-11-04）。
- #8：补 `loadsTool` 的三问答复。
- #9：l10n 进 §2.5 与 §2.6（gen-l10n 跑过、差异 0 或按生成结果定稿）。
- #10–#16（🔵）：行号引用改以符号为主 · A4 改符号读数 · 签名参数名对齐 `tool.name` · RTM 故事段读数与 §8.4 对齐或不写死 · `host_mcp_server` 的「同一门」补结论 · 记合前 analyze 基线 · 收窄「不改业务可观察结果」的断言范围。

**不动**：三处冲突的解法、`loadsTool` 的默认 `false`、薄类八成员、不加 `ClaudeSdkTools.loadsTool`。

## §2 批次任务与设计（eng-designer）
**状态行**：设计完成
<§2 模板占位：本批条目（覆盖） / 设计档落点 / 机制设计 / 受影响文件与测试覆盖 / 验收对照 / 关键决策 / 上抛项>

### 2.1 本批条目（覆盖）

需求层 = 台账 #263（core · tech_todo · 归批）；本批无需求档，条目即本表。三向一致 = 本表 ↔ `docs/design/fork-deltas.md` 登记行 ↔ 台账 #263。

| # | 条目 | 来源 | 覆盖 |
|---|---|---|---|
| 1 | 上游 41 提交（含 tag `v2.0.3`）并入主仓，三处真冲突解完，工作树无冲突标记；合后按 A7 逐档对账 | §1 | 本批 |
| 2 | `claude_sdk_tools.dart` 保持我方薄转发形态；上游新体的**唯一净增量**（`tools/list` 的 `loadsTool` 门）移植进 `HostTools`，并由一条行为用例承载 | §1 · §3 #1 | 本批 |
| 3 | `docs/design/fork-deltas.md` 四处登记随合后形态更新（§2 行 · §3 行 · §7.2 行 · §7.1 ③） | 本批 | 本批 |
| 4 | thincoder 仓合到 0.12.82 与版本常量 `_thincoderVersion` | §1 | **不做**（另一 git 仓；处置与锚定条件见 §2.11） |

### 2.2 设计档落点

`docs/design/fork-deltas.md` 就地更新**四处**，不新建档 —— 本批无新机制，改的是既有接缝的合后形态：

- ① §2 的 `lib/host_tools/host_tools.dart` 行：门四成员与 `tools/list` 的两条件判据。
- ② §3 的 `lib/kernel/claude_code/claude_sdk_tools.dart` 行：`ClaudeSdkGate` 四成员 + 薄类八成员。
- ③ §7.2 的 `host_tools.dart` 行：「四项与上游同形」，第四项指向 §2 登记行。
- ④ §7.1 ③：三项照旧，第四项注明出处（§2 登记行）。

§7.3 的 `host_tools.dart` 行保留 2026-11-04 的当次读数（三项 / 237 行），不写合后形态 —— 该表是带日期的实测面，写进合后文字就与当次读数互证不上（fork-deltas §1 已把「第 2 / 3 节登记改后形态」定死）。

### 2.3 做法与理由

**closest-precedent**：`docs/design/fork-deltas.md` §3 的 `claude_sdk_tools.dart` 行与 §7.1「代价（明写）」段已就同一档给过同形裁定 ——「自有 `HostTools.handle` 按其新形跟进」，即上游该档的体改动由自有 `HostTools` 同形承接、该档只做薄转发；先例批 = 2026-11-04 合并（合并提交 `f3a4ddb7`，读数口径见 fork-deltas §7.3）。本批**对齐**该先例，不另立形态。

**既有件三问（本批唯一新接线 `loadsTool`）**：

- `existing: ClaudeSdkGate.loadsTool`（上游本批新增的接口成员，`MERGE_HEAD` 侧 `claude_sdk_tools.dart`；实现方 `Bots.loadsTool`，`lib/bots/bots.dart`，本轮定位参考 `:585`）· 名 "loadsTool"（逐字沿用）· 消费方 = `HostTools.handle` 的 `tools/list` 判据。
- ⇒ 不新建接口、不改名，只把该成员接到自有注册表的 `tools/list` 上。

**survey-evidence**：查过 `docs/design/` 各档。相关两档 = `docs/design/fork-deltas.md`（合并登记与判据，本批落点）与 `docs/design/host-tool-channel.md`（宿主工具通道设计，2026-10-18 已实施，本批不改其结论）。其余档与本批无关。

**机制现状（本轮实读，行号只作本轮定位参考）**：

- `HostTools.handle` 的 `tools/list` 段（`lib/host_tools/host_tools.dart`）与上游内联体逐段同形，差一处 —— alwaysLoad 判据。
- 自有侧判据只读工具自身字段：依据 lib/host_tools/host_tools.dart「if (tool.alwaysLoad) '_meta': {'anthropic/alwaysLoad': true},」
- 上游新体在该判据后追加 `(gate?.loadsTool(call.cwd, tool.name) ?? false)`（`MERGE_HEAD` 侧 `claude_sdk_tools.dart`）。
- 上游本批新增接口成员 `ClaudeSdkGate.loadsTool` 与其实现 `Bots.loadsTool`；自有侧此前无这第四成员、无调用方，故补它是本批唯一新语义。

### 2.4 接口契约（合后形态）

| 面 | 合后形态 | 依据 |
|---|---|---|
| `ClaudeSdkGate` | 四成员：`offersTool` / `loadsTool` / `tellsFeature` / `asksUser`（上游本批新增 `loadsTool`，随上游保留） | `MERGE_HEAD` 侧 `claude_sdk_tools.dart` 的接口声明（本轮定位参考 `:113-131`） |
| `HostTools.loadsTool(String cwd, String name)` | 新增静态门，缺省 `false`：`gate?.loadsTool(cwd, name) ?? false`；参数名按调用点实参写（`tools/list` 传 `tool.name`） | 同档 `offersTool` / `tellsFeature` / `asksUser` 三处 `gate?.x ?? 缺省` 同形；缺省取 `false` 见下 |
| `HostTools.handle` 的 `tools/list` | 判据 = `tool.alwaysLoad \|\| loadsTool(call.cwd, tool.name)` | 上游新体该段 |
| `ClaudeSdkTools` 薄类 | 成员仍八个（`server` / `register` / `unregister` / `instruct` / `instructFor` / `called` / `serversFor` / `handle`），档内无工具表；**不加** `loadsTool` 静态成员 | 见 §2.9 决策 5 |
| `lib/host_tools/host_mcp_server.dart` | **不扩**：MCP 面不读 `loadsTool`，也不发 `anthropic/alwaysLoad`；它的 `tools/list` 与 `tools/call` 只按 `HostTools.offersTool` 判（`_offered`）。`loadsTool` 只在 `HostTools.handle` 的 `tools/list` 上生效 | 本轮实读该档：`_offered` 读 `HostTools.offersTool(cwd, tool.name)`，档内无 `alwaysLoad` 字样 |
| `claude_code_translator.dart` import 块 | 三类并存：`../../host_tools/host_tools.dart`（我方）+ `../../chat/compaction_text.dart` + `../../l10n/l10n.dart`（上游） | 冲突两半各留 |

**缺省取 `false` 的理由**：`loadsTool` 说的是「该工具在这个 cwd 常驻提示」，只在门明确答「是」时成立；无门 ⇒ 没有谁要求常驻 ⇒ `false`，工具自身的 `alwaysLoad` 照旧生效。

数据流不变：Claude Code → `mcp_message` 控制请求 → `ClaudeSdkTools.handle` → `HostTools.handle` → 工具或门。本批只给第四成员补上它的调用点。

### 2.5 受影响文件与测试覆盖

| 文件 | 改动 | 档位 |
|---|---|---|
| `lib/kernel/claude_code/claude_code_translator.dart` | 解 import 冲突：两侧三类 import 并存；档内 `HostTools.called` / `case HostTool(` 自有块照旧 | 共享上游档（已登记 §3，净增预算 +2/−1） |
| `lib/kernel/claude_code/claude_sdk_tools.dart` | 解 `handle` 冲突：取我方委托体，弃上游内联体；其余随上游（含四成员接口） | 共享上游档（已登记 §3，净增 ≤38 行 · 「增」≤40） |
| `lib/host_tools/host_tools.dart` | 加 `loadsTool` 静态门；`tools/list` 接该门 | 自有整档（fork-deltas §2 已登记） |
| `test/host_tools/host_tools_test.dart` | `_Gate` 补第四成员 `loadsTool`（接口加成员，实现类不补即不编译）；新增一条门用例（§2.7） | 自有测试档 |
| `test/bots/bots_test.dart` | 解断言冲突：取上游泛化断言（`everyElement(isNot(startsWith('bot_')))`），删我方 `serversFor` 断言（父裁，见 §2.9 决策 3）；另加一条 `claude_sdk_tools.dart` 的 import（上游用例直接调 `ClaudeSdkTools.handle`，该符号不在 `host_tools.dart` 的 re-export 面内） | 上游测试档 |
| `lib/l10n/app_en.arb`、`app_zh.arb` | 键级并集随上游；生成物 `lib/l10n/app_localizations*.dart` 由 `flutter gen-l10n` 重产，不手解 | 共享上游档（fork-deltas §3 的 arbs 行登记；生成物按该档 §3.1 由 arb 行承载） |
| `docs/design/fork-deltas.md` | 四处登记随合后形态更新（坐标见 §2.2） | 设计档（本席） |

**档位结论（两件事分开写）**：

- **登记档**：本批无跨档变更 —— 两条共享上游档按已登记的接缝形态落地；`host_tools.dart` 仍是自有档，`host_tools_test.dart` 仍是自有测试档，`bots_test.dart` 仍是上游测试档，`docs/design/fork-deltas.md` 仍是设计档。无档位迁移、无拆分计划。
- **结构档（800 行硬帽）**：`test/bots/bots_test.dart` 是存量债（fork-deltas 实测 1690 行，2026-11-04 读数），属合并面内既有上游共享档，按「十二档都是上游共享档……认账不排期」的定论不拆。本批不新增跨档文件，也不新增过帽档。

### 2.6 验收对照

| # | 判据（机器可检） | 对应条目 |
|---|---|---|
| A1 | `flutter analyze --no-pub` 的 error 数 = 合前基线，且本批引入的新 error = 0。基线 = 合基 `e94b17f6` 的一次实跑，读数记 §5；设计轮工作树带 `UU` 冲突标记，本轮测不了基线 | 1 |
| A2 | `flutter test test/host_tools/host_tools_test.dart test/host_tools/host_mcp_server_test.dart test/bots/bots_test.dart` 全绿（`host_tools_test.dart` 本批新增门用例，见 §2.7） | 1、2 |
| A3 | `grep -rn '^<<<<<<<\|^=======$\|^>>>>>>>' lib test` 命中 0 行 | 1 |
| A4 | 声明与调用点各一处（符号读数，不数行）：`grep -c 'static bool loadsTool(' lib/host_tools/host_tools.dart` ≥ 1 且 `grep -c 'loadsTool(call.cwd' lib/host_tools/host_tools.dart` ≥ 1 | 2 |
| A5 | `git diff --numstat origin/main -- lib/kernel/claude_code/claude_sdk_tools.dart` 增行 ≤ 40 | 2 |
| A6 | `docs/design/fork-deltas.md` 四处登记与合后代码逐符号对得上：① §2 `host_tools.dart` 行（门四成员 + `tools/list` 两条件）② §3 `claude_sdk_tools.dart` 行（接口四成员 + 薄类八成员）③ §7.2 `host_tools.dart` 行（四项，第四项指向 §2）④ §7.1 ③（三项 + 第四项出处）。§7.3 的 2026-11-04 行按当次读数核（三项 / 237），不按合后形态核 | 3 |
| A7 | 合后对账：本批上游触碰的共享上游档逐档 `git diff --numstat origin/main -- <path>` —— 每条非零行命中 fork-deltas §3 的登记行；零输出判为纯上游面；超预算行先补理由再合（fork-deltas §3.1 · §5 第 2、6 步） | 1、3 |
| A8 | l10n 生成面：`flutter gen-l10n` 跑过且幂等 —— 跑前跑后 `git diff --numstat -- lib/l10n/app_localizations.dart lib/l10n/app_localizations_en.dart lib/l10n/app_localizations_zh.dart` 读数不变；有差异以生成结果定稿并记读数 | 1 |

集成两半：本仓 `test/RTM.md` 的业务故事段无一被本批改写 ⇒ 零行（见 §2.8）；上游 41 提交自带的业务变化随上游测试面走，不在本仓 RTM 的判据内。交付面集成运行归 §6 收口线，不在本批跑。

### 2.7 用例表

| 类 | 输入 | 期望 | 承载 |
|---|---|---|---|
| 正常 | `tools/list` with `alwaysLoad: true` 的工具 | 带 `_meta.anthropic/alwaysLoad` | `host_tools_test.dart` 既有用例 |
| 正常 | `tools/list` with 门 `loadsTool` 回真的工具（工具 `alwaysLoad` 为假） | 带 `_meta.anthropic/alwaysLoad`（本批补上的判据） | **本批新增用例**，落在 `test/host_tools/host_tools_test.dart`（用例名 `a tool the gate always loads says so, though not everywhere`） |
| 边界 | 无 gate（`HostTools.gate == null`）且工具 `alwaysLoad` 为假 | 不带 `_meta.anthropic/alwaysLoad`（`loadsTool` 缺省 `false`） | 同一新增用例的第二段断言 |
| 边界 | 项目 agent 的 `offered` 集合 | 每元素不以 `bot_` 开头（`serversFor` 为空那条已按父裁删除：上游本批让项目的 agent 也拿 session 工具，见 §2.9 决策 3） | `bots_test.dart` |
| 错误 | `tools/call` 未注册工具名 | `isError: true` + `No tool <name>.` | `host_mcp_server_test.dart` |

### 2.8 集成测试设计（RTM 增量）

`test/RTM.md` 为集成索引。本轮逐段读过其业务故事段（切会话、失焦、大会话流式、btest、SSH、模型账号、magpie 网关、用量分段、模型回退、Quick Open）。本批对它的增量 = **零行**；用例条数与行数逐批读，本档不写死（fork-deltas §3.1 口径）。

理由：改动面是内核适配的宿主工具通道；上列故事的业务可观察结果无一被本批改写。上游 41 提交自带的业务变化随上游测试面走，不扩本仓 RTM。

若 A2 实测发现既有行断，按该行原地改写并在 §5 点名 —— 「无变化」只在实测后才成立。

### 2.9 关键决策

1. **取我方委托体，弃上游内联体** —— 弃的理由不是形好：内联体会在 `claude_sdk_tools.dart` 里造出第二份工具表与第二套门，与 `HostTools` 的单一注册表冲突（`docs/design/fork-deltas.md` §2 已把注册表定在自有档）。被拒备选 = 取上游整档、把 `HostTools` 的三项反向搬回该档：那样 `host_mcp_server.dart` 与三个内核的 `HostTools` 调用面全断，且违反「共享文件不得把上游实现回退成旧 fork 版本」。
2. **只移植一处增量** —— 逐段对过 `HostTools.handle` 与上游内联体，唯一差异即 `tools/list` 的 `loadsTool` 条件；其余（`initialize` 的 instructions 过滤、`tools/call` 的取消表与 `isError`、`notifications/*`）自有侧已在，不重复搬。
3. **`bots_test.dart` 取上游泛化断言，删我方 `serversFor` 断言（父裁 2026-11-19）** —— 上游的 `everyElement(isNot(startsWith('bot_')))` 严格覆盖我方原断言里的 `bot_list_chats` 一条，留下；`serversFor` 那条的前提在上游本批改动后不再成立：依据 lib/bots/bots.dart「// A project agent's as well, for one looking after the agents.」其下的 `if (SessionTools.names.contains(tool))` 让项目的 agent 也拿到 session 工具，实测 `HostTools.serversFor(app)` 非空 ⇒ 原 `expect(..., isEmpty)` 必假（读数见 §5）。处置 = 删该断言、只留上游泛化断言，不改上游行为。
4. **l10n 生成文件不手解** —— 依据 `docs/design/fork-deltas.md`「l10n 只合并 `app_en.arb` / `app_zh.arb` 的键级并集；生成文件由 `flutter gen-l10n` 重产，不手解、不选边」；合后跑 `flutter gen-l10n` 复核生成面，有差异以生成结果为准。
5. **不给 `ClaudeSdkTools` 加 `loadsTool` 静态成员** —— 依据 `docs/design/fork-deltas.md`「自有 `HostTools.handle` 按其新形跟进。上游以后给 `ClaudeSdkTools` 加静态成员会编译失败，按故意的信号处置」；该薄类只保留上游消费方按名调用的八个成员，门的新成员落在 `HostTools` 面。
6. **版本常量不在本批改** —— `_thincoderVersion` 在树到 0.12.82 之后才可动，否则构建自检失败；该仓合并在另一批。

### 2.10 边界（本批不做）

- 不合并 `D:\baocode\thincoder` 仓（另一 git 仓、另一批）。
- 不改 `_thincoderVersion`（`tool/build_windows.dart` / `tool/build_macos.dart`）。
- 不手改 `lib/l10n/app_localizations*.dart` 生成文件。
- 不动上游自带的 `site/**`、`release-notes/**`、`macos/**`、`windows/**` 内容（随合并原样落地）。
- 无 UI / 交互决策：本批改动面全部在内核适配层，用户可见界面零变化，故无 `open` 项。

### 2.11 上抛项

**上抛 · 待批：条目 4（thincoder 仓）另开一批**

- 用户点名的后半段「thincoder 也更新合并到 82 版本」本会话做不了：`D:\baocode\thincoder` 是**另一个 git 仓**（本地落后 100 提交、领先 27、12 处冲突），本会话建不了跨仓批档。
- 处置（请 §4 批）：另起一批，在锚定 `D:\baocode\thincoder` 的会话里开。该批先合树，再改版本常量 `_thincoderVersion`（`tool/build_windows.dart` / `tool/build_macos.dart`）—— 常量先改会让构建自检失败。
- 本批的仓界（只主仓）与 §1 一致。其余无待裁项。

## §3 设计评审（评审子代理）
**状态行**：评审通过



### 轮次 1（评审子代理）

### 设计评审 · 2026-11-19-upstream-merge-41 §2

范围：`docs/batches/2026-11-19-upstream-merge-41.md` §2 · `docs/design/fork-deltas.md` 四处改动（§2 `host_tools.dart` 行 · §3 `claude_sdk_tools.dart` 行 · §7.2 `host_tools.dart` 行 · §7.3 `host_tools.dart` 行）。环境限制：无 AGENTS.md、无项目标准档、无文档地图 ⇒ 方法论合规按评审标准与文档内既定口径判，文档归属只核「改在既有登记行内、未新建档」。

| # | 类别 | 严重度 | 问题 | 建议 |
|---|---|---|---|---|
| 1 | 验收 / 覆盖率 | 🔴 | §2.7 把本批唯一新语义的正常路径挂在 `host_tools_test.dart` 上（「正常 · `tools/list` with 门 `loadsTool` 为真的工具 · 带 `_meta.anthropic/alwaysLoad`（本批补上的判据）」），但 §2.5 受影响档表里没有该档（最后一条源码/测试行是 `test/bots/bots_test.dart`），而同节自述「自有侧此前无这第四成员、无调用方」⇒ 该判定本批才有，既有用例不可能已带它；`docs/design/fork-deltas.md` §7.6 对上一批同类新增正是这么记的：「本仓既有用例写在这些行为之前，不可能已带该判定」。结果：新增分支只剩 A4 的 grep 计数作判据，用例表却声称已有承载 ⇒ 验收不可核。 | 二选一并写进档：① 在 `host_tools_test.dart` 加一条门假件 `loadsTool` 回真的 `tools/list` 用例，该档同时进 §2.5 受影响表与 A2；② 按 §7.6 的既成写法把该行改成静态读数（`HostTools.loadsTool` 符号计数 + analyze error 计数）并写明无现成用例承载。 |
| 2 | 需求 / 范围 | 🟡 | 条目 4（thincoder 仓合到 0.12.82）标 **不做**，而 §2.11 写「无待裁项」——把用户点名的后半段推到另一会话，正是要 §4 批的一件待裁事。 | 把条目 4 列进 §2.11：写清「本会话不开第二仓」的处置与另开批的锚定条件，让 §4 有一项可批。 |
| 3 | 清晰 / 可追溯 | 🟡 | 「两行」出现三处（§2.1 条目 3、§2.2「就地更新两行：§2 的 `lib/host_tools/host_tools.dart` 行、§3 的 `lib/kernel/claude_code/claude_sdk_tools.dart` 行」、A6「两行的接缝描述与合后代码逐符号对得上」），实际改到四处：§7.2 已写「`HostTools` 四项与上游同形（第四项 `loadsTool` 见 §2 登记行）」、§7.3 已写「四项同形跟进：`_offers` / `instructFor` / `ask` / `loadsTool` 透传」⇒ A6 只核到一半改动。 | 三处一律改成「四处」，A6 按 §2 行 / §3 行 / §7.2 行 / §7.3 行四个坐标逐条核。 |
| 4 | 验收 / 合并核对 | 🟡 | A1–A6 缺合并批最关键的一条：`docs/design/fork-deltas.md` §5 第 2 / 6 步与 §3.1 的合后对账（「非零行 = 必须有本节的登记行；零输出 = 该档是纯上游面」／「新出现的共享文件改动若没有行，停止实施并先登记」）。本批 41 提交触到的共享上游档远多于 §2.5 列的 5 档，而自动合并吃掉自有块正是零冲突形态 ⇒ 六条判据全绿也可能有档丢块未登记。 | 加一条验收：本批上游触碰的共享档逐档 `git diff --numstat origin/main`，每条非零行命中 §3 登记行、零输出判为纯上游面；超预算行按 §3.1「先补理由再合」。 |
| 5 | 文档状态（同档一致性） | 🟡 | `docs/design/fork-deltas.md` §7.3 是带日期的实测表（表头「**合入后** = 合并提交 `f3a4ddb7` 后的工作树实测（2026-11-04）」），其 `host_tools.dart` 行现在写着本批才有的「四项同形跟进：`_offers` / `instructFor` / `ask` / `loadsTool` 透传」，与该行 237 的读数（当次实测时还没有 `loadsTool`）不再互证；同档 §1 已把分工写死（「第 2 / 3 节各行登记的是**改后形态**」）。另 §7.1 ③ 仍写「自有 `HostTools` 与上游新 `handle` 同形：`_offers` 读 `offeredIn`、`_instructions` 按会话目录取值并带 `instructFor`、`tools/call` 透传 `ask`」三项，与 §7.2/§7.3 的「四项」并存。 | 合后形态只落 §2 / §3 登记行（§1 的口径），§7.3 的 2026-11-04 行保留当时读数；§7.1 ③ 补上第四项，或注明「三项见本条、第四项见 §2 登记行」，免一处三项一处四项并存。 |
| 6 | 档位判定（结构档） | 🟡 | §2.5 的「档位」列与结论（「**档位结论**：本批**无跨档变更**」）判的是登记档（自有档 / 上游测试档 / 设计档），不是文件结构档；受影响源码 / 测试档没给体量读数。按 `docs/design/fork-deltas.md` 自带的存量债读数「`test/bots/bots_test.dart` 1690」，该档已在 800 行硬帽之上。 | 结论行补一句结构档判断：`bots_test.dart`（存量债 1690 行）等档属合并面内既有上游共享档，按「十二档都是上游共享档……认账不排期」的定论不拆，本批无新增跨档文件 —— 把「无跨档变更」与行数档两个意思分开写。 |
| 7 | 先例线 | 🟡 | closest-precedent 指到 `docs/design/fork-deltas.md` §7.2，但被引的「自有 `HostTools.handle` 按其新形跟进」在 §3 的 `claude_sdk_tools.dart` 行里（§7.2 是接口契约表，无此句）；先例批也未点名（`f3a4ddb7`（2026-11-04）只出现在 §7.3 的读数说明里）。 | 坐标改成「§3 `claude_sdk_tools.dart` 行 + §7.1「代价（明写）」段」，并写出先例批（2026-11-04 合并，合并提交 `f3a4ddb7`）；对齐理由（「对齐该先例」）保留。 |
| 8 | 既有件三问 | 🟡 | 新名字 `HostTools.loadsTool` / `ClaudeSdkGate.loadsTool` 没有三问答案（住哪 · 名逐字 · 谁用）。本档范式在 `docs/design/fork-deltas.md` §8.2「**既有件三问（§8.2 组 1 的两处接缝）**」已有现成写法。 | 补一条：`existing: ClaudeSdkGate.loadsTool`（上游本批新增，实现 `Bots.loadsTool`）· 名 "loadsTool" · 消费方 = `HostTools.handle` 的 `tools/list`；若判为新件则写 `none found: …` 与理由。 |
| 9 | 验收 / l10n | 🟡 | 决策 4 要求「合后跑 `flutter gen-l10n` 复核生成面，有差异以生成结果为准」，但 §2.5 没有 arb / 生成物行，§2.6 也没有对应判据 ⇒ 该动作没有落点，跳过无信号。本批上游确实碰了 l10n（translator 冲突里上游新增 `../../l10n/l10n.dart` 的 import）。 | §2.5 补一行 `lib/l10n/app_en.arb` / `app_zh.arb`（键级并集随上游，生成物由 gen-l10n 重产）；§2.6 加判据：gen-l10n 跑过，生成面差异为 0 或已按生成结果定稿。 |
| 10 | 引用形式 | 🔵 | §2.3 / §2.4 用行号定位合中 / 合后代码（`lib/host_tools/host_tools.dart:126-235`、`自有侧 :159`、`MERGE_HEAD 接口 :119`、`lib/bots/bots.dart:585`）。符号都已点名，行号是附注；但这棵树正在解冲突，两侧行号都会动，`MERGE_HEAD` 在合并提交后消失。 | 引用以符号为主（`HostTools.handle` 的 `tools/list` 段、`ClaudeSdkGate.loadsTool`、`Bots.loadsTool`），行号只留「本轮定位参考」，合后重读一次。 |
| 11 | 验收可检性 | 🔵 | A4「`grep -c 'loadsTool' lib/host_tools/host_tools.dart` = 2（声明 + 调用点各一处）」是行数而非语义：声明写成多行、或文档注释里出现该名，读数就变；而 A1 / A2 已覆盖编译与行为。 | 改成 ≥2 的符号读数，或直接用含 `tools/list` 判据的精确串作判据。 |
| 12 | 清晰 | 🔵 | §2.4「`HostTools.loadsTool(cwd, tool)`｜新增静态门，缺省 `false`：`gate?.loadsTool(cwd, tool) ?? false`」的参数名写 `tool`，调用点传的是 `tool.name`。 | 签名行按实参写（如 `loadsTool(String cwd, String name)`），与 `tools/list` 那行读法一致。 |
| 13 | 读数一致性 | 🔵 | §2.8 写「本轮读得 10 个业务故事段」，`docs/design/fork-deltas.md` §8.4 仍是「9 / 50–100 条，2026-11-08 实测」，且同档 §3.1 的 RTM 段写着「用例条数与行数逐批读，本档不写死」。 | 只写本次判定所需的点（哪些故事不涉及本改动），或把两处读数一起刷新到 2026-11-19。 |
| 14 | 一致性 | 🔵 | `docs/design/fork-deltas.md` 把 `host_mcp_server.dart` 登记为「并施加同一门的 cwd 判定：`tools/list` 逐工具过滤 `:244`、`tools/call` 按 cwd 判准入 `:259-262`」；门加第四成员后，这处「同一门」是否也读 `loadsTool`，§2.4 没给结论。 | §2.4 补一行结论（跟随上游不扩 / 在 MCP 面的 `tools/list` 同读），把「同一门」的边界写死，免下一轮对账两种读法并存。 |
| 15 | 验收基线 | 🔵 | A1 是「`flutter analyze --no-pub` error 数 = 0」的绝对判据，设计里没有合前基线；`docs/design/fork-deltas.md` §6 还留着「390-error 是批档 §1 的父侧基线，本轮未重跑」。 | 记一行合前实测基线（error 数），让「= 0」与「合后新增」可区分：合后非 0 时必须能说清是否本批引入。 |
| 16 | 集成测试表述 | 🔵 | §2.6 与 §2.8 同时写「本批属内核适配，不改任何业务可观察结果」与「上游 41 提交自带的业务变化属上游测试面」——后者的业务变化按定义就是可观察变化，两句话并置会让「零行」的理由读成绝对判断。 | 把断言范围收窄：本仓 RTM 的十个故事里没有一条被改写，故零行；上游自带的业务变化随上游测试面走。 |

计数：🔴 1 · 🟡 8 · 🔵 7（合计 16）。唯一 🔴 是第 1 条：本批唯一新语义（`tools/list` 的 `loadsTool` 门）的正常路径在实际受影响面里没有承载用例，用例表却声称已有承载。

VERDICT: changes-required

### 轮次 2（评审子代理）

轮 2 复核（范围：`docs/batches/2026-11-19-upstream-merge-41.md` §2 · `docs/design/fork-deltas.md` 四处改动）。逐条读当前文本，不据轮 1 快照判。

| # | Orig# | File | Severity | Status | Notes |
|---|---|---|---|---|---|
| 1 | 1 | `docs/batches/2026-11-19-upstream-merge-41.md` | 🔴 | Fixed | §2.7 该行改「**本批新增用例**，落在 `test/host_tools/host_tools_test.dart`（用例名 `a tool the gate always loads says so, though not everywhere`）」；§2.5 补该档行「`_Gate` 补第四成员 `loadsTool`（接口加成员，实现类不补即不编译）；新增一条门用例（§2.7）」；A2 与条目 2（「并由一条行为用例承载」）同步 |
| 2 | 2 | 同上 | 🟡 | Fixed | §2.11 增「**上抛 · 待批：条目 4（thincoder 仓）另开一批**」，含处置与锚定条件；条目 4 覆盖列改为「不见 §2.11」的指向写法 |
| 3 | 3 | 同上 | 🟡 | Fixed | 「四处」在条目 3 / §2.2 / A6 三处一致；A6 按 ①②③④ 四坐标核，并点名 §7.3 按当次读数核 |
| 4 | 4 | 同上 | 🟡 | Fixed | A7 落地：逐档 numstat → 命中登记行 / 零输出 = 纯上游面 / 超预算先补理由；条目 1 引用 A7 |
| 5 | 5 | `docs/design/fork-deltas.md` | 🟡 | Fixed | §7.3 的 `host_tools.dart` 行回到「三项同形跟进：`_offers` / `instructFor` / `ask` 透传」；§7.1 ③ 末句「第四项 `loadsTool` 的接线见 §2 登记行」；§2.2 ④ 与 A6 ④ 与之对应 |
| 6 | 6 | 同上 | 🟡 | Fixed | §2.5 结论拆两件事：登记档 + 「结构档（800 行硬帽）」，点名 `test/bots/bots_test.dart` 1690 与「认账不排期」 |
| 7 | 7 | 同上 | 🟡 | Fixed | closest-precedent 改「§3 的 `claude_sdk_tools.dart` 行与 §7.1「代价（明写）」段」，点名先例批 `f3a4ddb7`（2026-11-04） |
| 8 | 8 | 同上 | 🟡 | Fixed | §2.3 增「**既有件三问（本批唯一新接线 `loadsTool`）**」，含 existing / 名逐字 / 消费方 |
| 9 | 9 | 同上 | 🟡 | Fixed | §2.5 增 arb 与生成物行；A8 增 gen-l10n 幂等 / 按生成结果定稿 |
| 10 | 10 | 同上 | 🔵 | Fixed | §2.3 标题改「行号只作本轮定位参考」，行号降为「本轮定位参考 `:113-131`」/`:585` |
| 11 | 11 | 同上 | 🔵 | Fixed | A4 改符号串读数（`static bool loadsTool(` 与 `loadsTool(call.cwd`） |
| 12 | 12 | 同上 | 🔵 | Fixed | §2.4 签名改 `loadsTool(String cwd, String name)`，并注明参数名按调用点实参写 |
| 13 | 13 | 同上 | 🔵 | Fixed | §2.8 去掉故事段计数，改「用例条数与行数逐批读，本档不写死」 |
| 14 | 14 | 同上 | 🔵 | Fixed | §2.4 增 `host_mcp_server.dart`「**不扩**」行（不读 `loadsTool`、不发 alwaysLoad） |
| 15 | 15 | 同上 | 🔵 | Fixed | A1 改「error 数 = 合前基线，且本批引入的新 error = 0」，基线取合基 `e94b17f6` 一次实跑 |
| 16 | 16 | 同上 | 🔵 | Fixed | §2.6 / §2.8 收窄为「上列故事的业务可观察结果无一被本批改写」 |
| 17 | (new) | `docs/batches/2026-11-19-upstream-merge-41.md` | 🟡 | New | §2.5 l10n 行的坐标错：「混合上游档（fork-deltas §2 的 arbs 行登记；生成物按该档 §3.1 由 arb 行承载）」—— arb 登记行在 `docs/design/fork-deltas.md` §3，§2 是整档自有资产表、无 arb 行。可选修（同句已由 §3.1 指路，信息可回取） |
| 18 | (new) | `docs/design/fork-deltas.md` | 🔵 | New | `test/host_tools/host_tools_test.dart` 在 §7.3 标「—（自有档）」，但 §2 的整档自有资产表无 `test/host_tools/**` 行；本批要改它，宜补一行自有资产登记 |
| 19 | (new) | `docs/batches/2026-11-19-upstream-merge-41.md` | 🔵 | New | §2.5 只点了一处实现类「`_Gate` 补第四成员 `loadsTool`（接口加成员，实现类不补即不编译）」；把「全部 `ClaudeSdkGate` 实现类补第四成员」写成一句，实现轮不靠 A1 撞出来 |

计数：复核 16 条 —— 🔴 1 Fixed · 🟡 8 Fixed · 🔵 7 Fixed；新增 🟡 1（可选修）· 🔵 2；剩余 🔴 0。另核过：§2.4 的 `loadsTool` 签名与调用点（`tool.name`）一致；A4 两条符号串与 §2.4 的形态对得上；A6 四坐标与 `docs/design/fork-deltas.md` 的实际四处改动逐一命中。

VERDICT: pass

## §4 用户批准（主 agent）

### 用户批准（上游 41 提交实施）

- **原话**：「你把代码拉一下合并一下就行，thincoder也更新合并到82版本」（2026-11-19 01:27）——批内授权覆盖：拉取、合并、解冲突、验证、提交。
- **评审点火**：「发」（02:31 · 01:49 两轮），评审轮 1 changes-required → 修轮 → 轮 2 pass。
- **父裁一项**：`serversFor` 空断言按上游新语义删除（2026-11-19，见 §5 与 §6「本批偏离」）。
- **未批准而在上抛项里的**：thincoder 仓合到 0.12.82 —— 见 §2.11，须另开锚定 `D:\baocode\thincoder` 的会话，本批不做。

## §5 实施记录（eng-coder）
**状态行**：实施完成（上游 41 提交合并工作树已解完并逐档复核；A2 的 1 条失败为上游客端既有失败（已裁）；交回父代理落合并提交）



### 实施记录（上游 41 提交并入 · 2026-11-19）

**交回状态**：实施完成，交回父代理落合并提交。本席未提交、未 `merge --abort`、未 reset、未切分支。三处冲突档与两处自有档（`lib/host_tools/host_tools.dart`、`test/host_tools/host_tools_test.dart`）已 `git add`，合后无未解路径；`docs/design/fork-deltas.md`（设计席）留在未暂存面，批档未跟踪 —— 提交时须一并加入。

**实施动作**

| # | 条目 | 落法 | 结果 |
|---|---|---|---|
| 1 | 三处真冲突 | translator：import 块两侧三类并存（`chat/compaction_text.dart` + `host_tools/host_tools.dart` + `l10n/l10n.dart`）；claude_sdk_tools：取我方 `) => HostTools.handle(message, call);`、弃上游内联体，上游新增的 `ClaudeSdkGate.loadsTool` 接口成员随上游保留；bots_test：取上游 `everyElement(isNot(startsWith('bot_')))`，我方 `serversFor` 断言按父裁决删除 | 完成 |
| 2 | `loadsTool` 移植 | `HostTools.loadsTool(String cwd, String name) => gate?.loadsTool(cwd, name) ?? false;`；`tools/list` 判据改 `tool.alwaysLoad \|\| loadsTool(call.cwd, tool.name)`；`_Gate` 补第四成员，新增用例 `a tool the gate always loads says so, though not everywhere`（第二段：无 gate 且 `alwaysLoad` 假 ⇒ 无 `_meta`） | 完成 |
| 3 | fork-deltas 四处登记 | 设计席已落（§2 行 / §3 行 / §7.2 行 / §7.1 ③），本席按 A6 逐符号核 | 完成（核见 A6） |
| 4 | thincoder 仓 0.12.82 | 不在本批（§2.11 另开批） | 未做（按设计） |

**复核读数（本轮实跑）**

- 工具链：`C:\Users\xinbo\repos\flutter\bin\flutter.bat`（3.47.8，与 `.dart_tool/version` 同值）跑 analyze 与测试；`build/flutter-3475/flutter/bin/flutter.bat`（3.47.5，CI 钉版）跑 `gen-l10n`。
- **A1**：合后 `flutter analyze --no-pub` ⇒ **error 0**、11 条（2 warning + 9 info）。基线 = 合基 `e94b17f6` 的一次实跑（独立 worktree `D:\baocode-base`，同一工具链）⇒ **error 0**、同样 11 条、同一批文件与报文 ⇒ 本批新增 error = 0。
- **A2**：`flutter test test/host_tools/host_tools_test.dart test/host_tools/host_mcp_server_test.dart test/bots/bots_test.dart` ⇒ **89 过 / 1 失**。失的 1 条是上游自带用例 `its chat read again as the app starts, and read further back, is nothing new`（`expect(session.loadingHistory, isTrue)`），属**上游客端既有失败**：在干净 `origin/main` 检出（worktree `D:\baocode-upstream-test`）上跑，同一断言、同样失败。按父裁决记为上游客端既有失败，A2 读作「除该条外全绿」；未为它改任何代码，本条在 §6 一并点名。
- **A3**：`grep -rn '^<<<<<<<\|^=======$\|^>>>>>>>' lib test` ⇒ 0 行。
- **A4**：`grep -c 'static bool loadsTool(' lib/host_tools/host_tools.dart` = 1；`grep -c 'loadsTool(call.cwd' lib/host_tools/host_tools.dart` = 1。
- **A5**：`git diff --numstat origin/main -- lib/kernel/claude_code/claude_sdk_tools.dart` ⇒ `24 159`，增行 24 ≤ 40。
- **A6**：四处逐符号核过。§2 行门四成员（`offersTool` / `loadsTool` / `tellsFeature` / `asksUser`）与 `tools/list` 两条件判据 `tool.alwaysLoad || loadsTool(cwd, name)` 与代码同形；§3 行接口四成员 + 薄类八成员（`server` / `register` / `unregister` / `instruct` / `instructFor` / `called` / `serversFor` / `handle`，无 `loadsTool` 静态成员）；§7.2 行四项、第四项指向 §2；§7.1 ③ 三项 + 第四项出处。§7.3 的 2026-11-04 行按当次读数（三项 / 237 行）保留，未按合后形态改。
- **A7**：本批上游触碰 92 档（`git diff --name-only <合基> MERGE_HEAD`）。逐档 `git diff --numstat origin/main -- <档>`：**非零 21 档**、零输出 71 档判纯上游面。21 档逐档命中 fork-deltas §3 的登记行（l10n 五档由 arb 行承载，生成物按 §3.1 不单列）；无表外档。
- **A8**：`flutter gen-l10n`（3.47.5）连跑两次，`git diff --numstat origin/main -- lib/l10n/` 跑前跑后读数不变（`app_en.arb` 258/0 · `app_localizations.dart` 330/0 · `app_localizations_en.dart` 228/0 · `app_localizations_zh.dart` 221/0 · `app_zh.arb` 55/0），`git status --porcelain -- lib/l10n` 仍只有暂存面 ⇒ 幂等，生成结果即定稿。

**决策披露（与设计的关系）**

- **§2.9 决策 3 未能照做（父已裁）**：该决策要求「保留我方的 `serversFor` 断言」，其前提在这一版上游上不成立。上游本批改了 `Bots.offersTool` 的语义 —— 依据 lib/bots/bots.dart「// A project agent's as well, for one looking after the agents.」，其下 `if (SessionTools.names.contains(tool)) {` / `return bot == null || bot.can(BotAbility.agents);` 让项目 agent 也拿到 session 工具；实测 `HostTools.serversFor(app)` = `['baocode']`，我方 `expect(..., isEmpty)` 必假（用例 `a bot is offered its abilities' tools; a project's agent none`）。实取做法 = 删该断言、只留上游泛化断言，不改上游行为（§2.9 的边界）。父裁决 2026-11-19：按此办，并在此点名。
- **fork-deltas §3 的 `test/bots/bots_test.dart` 行需设计席改**：该行现写「档内 11 处 `HostTools.`（… `serversFor` 1 …）」与「净增 0 行（+39/−39）」，实测该档 `HostTools.serversFor` 0 处、`HostTools.` 共 10 处、`git diff --numstat origin/main` = `38 37` ⇒ 应改为 10 处并去掉 `serversFor` 一项。本席未改该档（非本席笔面，按父裁决点名上抛）。
- **bots_test 增一条 import**：上游本批的用例代码调用 `ClaudeSdkTools.handle`，我方薄类仍在，但该符号不经 `host_tools.dart` 的 re-export 出去 ⇒ 补 `import 'package:baocode/kernel/claude_code/claude_sdk_tools.dart';` 才能编译。属冲突解法的必要配套，不是扩面。
- **其余 §3 登记读数随本批上游变动**：`lib/chat/chat_history_view.dart` 由 337/26 变 339/28（上游本批改其行映射带来的读数移动，自有窗口门块未动）；其余非零档与登记读数逐条相符。
- **评审两条 🔵 已看未采**：`bots_test` 的泛化断言在空列表上恒真（评审建议补 `isNotEmpty`）—— 按父「只留上游断言、不扩面」不采；translator 那条 `claude_sdk_tools.dart` 残留 import（A1 的 `unused_import` warning，合基 `e94b17f6` 同档同报）—— 存量债，删它会把 §3 该行读数由 +2/−1 改成 +2/−2，不在本批动。

**审计与评审轮次**

- 内部偏差审计（`explore`，只读，对象 = 本批 §2 / §3 + 五个受动档）：`DIVERGENCE COUNT: 3`。三条都在记录与协调面，无代码 must-fix：(a) `serversFor` 断言之删与裁决未落档 —— 由本段承接；(b) fork-deltas 该行读数陈旧 —— 已点名上抛；(c) A2 正文「全绿」与实测并置 —— 本段与 §6 点名。
- 内部代码评审（`advisor` `type=code`，范围 = 五个受动源码 / 测试档 + 批档 + fork-deltas）：轮 1 `VERDICT: changes-required`，🔴1 / 🟡1 / 🔵2。🔴 = 本段当时为空、缺父裁要求的两件事之一（本段即其修复）；🟡 = fork-deltas 该行读数；🔵 两条见上。轮 2 复核本段落笔，终态见交付报告。
- 终止状态：`clean`（代码面无待修项；上抛项归父代理裁）。

**测试面交代**

- `test/host_tools/` 两档 **29 过 / 0 失**（`host_tools_test.dart` 含本批新增门用例）；`test/bots/bots_test.dart` **60 过 / 1 失**（上游既有失败，见 A2）。运行产物不留档。
- 集成面：§2.8 判零行，本批不改 `test/RTM.md`；交付面集成运行归 §6 收口线，本批不跑 ⇒ **未做集成测试验证，父侧收口运行是唯一一次集成测试运行**。

## §6 验证与收口（父代理）

### 验证与收口（上游 41 提交）

**落盘**

- 合并提交 **`ebb1db60`**（父：`e94b17f6` + 上游 tip；92 档随上游，3 处冲突解完）。
- 与上游关系：落后 **0**；tag `v2.0.3` 已在本地。
- 冲突标记 0 行；`git diff --diff-filter=U` 0 档。

**读数**

| 项 | 读数 |
|---|---|
| `flutter analyze --no-pub` | 合后 **error 0**（11 条 = 2 warning + 9 info）；合基 `e94b17f6` 独立 worktree 同读数 ⇒ **新增 error 0** |
| A2 变更面单测 | `host_tools_test` + `host_mcp_server_test` + `bots_test` = **89 过 / 1 失** |
| A2 读法 | **A2 = 除该条外全绿**。失败条 = 上游自带 `its chat read again as the app starts, and read further back, is nothing new`（`expect(session.loadingHistory, isTrue)`）；在干净 `origin/main` 检出（worktree `D:\baocode-upstream-test`）上同断言同失败 ⇒ **合前既有，非本批引入**，未为其改任何代码 |
| A3 冲突标记 | 0 |
| A4 符号读数 | `static bool loadsTool(` = 1 · `loadsTool(call.cwd` = 1 |
| A5 numstat | `claude_sdk_tools.dart` = `24 159`（增 24 ≤ 40） |
| A6 四处登记 | §2 四成员 + 两条件 · §3 四成员 + 薄类八成员 · §7.2 四项 · §7.1 ③ 第四项出处 —— 逐符号对上；§7.3 的 2026-11-04 行未按合后形态改 |
| A7 逐档对账 | 上游本批触 **92 档**：非零 **21 档**逐档命中 §3 登记行；**71 档**零输出判纯上游面；**无表外档** |
| A8 l10n | `flutter gen-l10n` 连跑两次，`lib/l10n/` numstat 跑前跑后不变（258/330/228/221/55）⇒ 幂等 |

**本批偏离（均已在 §5 披露）**

- **设计 §2.9 决策 3 未照做（父裁）**：上游有意改 `Bots.offersTool` 语义（项目 agent 也拿 session 工具），我方 `serversFor(app)` 空断言必假 ⇒ 删该断言、只留上游泛化断言；`fork-deltas` 的 `bots_test` 行已随之改为 10 处、无 `serversFor`、`+38/−37`。
- `bots_test.dart` 补一条 `claude_sdk_tools.dart` import：上游新用例直调 `ClaudeSdkTools.handle`，而 re-export 清单不含该类 ⇒ 不补不编译，属冲突解法的必要配套（自有档，无需登记）。

**评审遗留处置**

- 轮 2 的 🟡 #17（l10n 行节坐标）与 🔵 #18（`test/host_tools/**` 缺自有资产登记）已由设计席修轮落盘；🔵 #19（实现类清单）经实测仅 `Bots` 与 `_Gate` 两处，现文准确，不改。

**未做（另一批）**

- thincoder 仓合到 **0.12.82** 与版本常量 `_thincoderVersion` —— 见 §2.11 上抛项，须在锚定 `D:\baocode\thincoder` 的会话里先合树、后改常量。

**暂缓批复核**：无。

**残留**：两个只读 worktree（`D:\baocode-base` = 合基、`D:\baocode-upstream-test` = `origin/main`）为 A1/A2 归因现场，收口后可 `git worktree remove` 清掉（不影响读数）。
