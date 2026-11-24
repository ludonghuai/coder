# 2026-11-23 · upstream-merge-19
> 六段，一段一作者：§1 讨论（主 agent）· §2 批次任务与设计（eng-designer）· §3 设计评审（评审子代理）· §4 用户批准（主 agent）· §5 实施记录（eng-coder）· §6 验证与收口（父代理）。
> 每段只有一个作者：作者的段可 `append` 加内容、可就地改（`edit`）；非作者一概拒。
> 编制：主 agent · 2026-11-23 · 来源 = 用户 2026-11-23 23:58「拉代码更新；这次拉代码的时候多看看我们是不是丢失了什么功能；另外thincoder和baocode都有更新，全部更新」。
> 台账 = #266（core · 归批）。前情 = docs/batches/2026-11-22-upstream-merge-89.md §6（已收口 2026-11-23）。
## §1 讨论（主 agent）
**状态行**：已收口 2026-11-24
批起 sha = 83ef73eaae2ac1fac5afb4c943dbd57b30de77d5
<§1 模板占位：本批条目 / 关键判据 / 授权口径>

**本批条目**：① 合 baocode 上游 19 提交（v2.0.5+38）② **功能丢失审计**（用户点名，见下）③ 版本行跟随上游 ④ 设计档按合后形态更新 ⑤ thincoder 侧核对（实测已 0 落后，无合并面）

**关键判据**：`merge-tree` 实测 **0 处冲突**；上游真正改动 **98 档**（按 merge-base `3e6ee91c` 计），其中只有 **9 档**命中我方登记表 —— 这 9 档是本批功能丢失审计的判据面；上游本批**删除 0 档**。

**授权口径**：用户 2026-11-23 23:58 原话。

### 本轮实测（fetch 后）

- **baocode**：HEAD `410f1c25`，落后 **19** 提交，`origin/main` = `3c12dc90`（末尾一条是 `Revert "chore: release 2.0.6"`，故 pubspec 读 `2.0.5+38`），新 tag `v2.0.5`。
- **thincoder**：落后 **0** / 领先 **29**，`thincoder-cli/package.json` = `0.12.82` —— **本批无合并面**，只需核对。
- **上游本批的大件**：Antigravity CLI 作为新内核经 ACP 接入（#1255）+ 后续五条（用量、搜索、全权审批、上下文面板、连接上限）；`bao_agent` 的 Read 对齐；代理 PDF；侧栏淡出等。

### 用户点名的功能丢失审计（本批的重点）

用户原话：「多看看我们是不是丢失了什么功能」。判据不靠印象，靠登记表与符号：

1. **逐档对账**：上游改到的 98 档里，命中我方登记表的 9 档 —— `lib/chat/chat_session.dart`、`lib/images/image_tools.dart`、`lib/kernel/claude_code/{claude_code_kernel,claude_code_translator,claude_code_transport}.dart`、`lib/sidebar/sidebar.dart`、`lib/update/version.dart`、`lib/workbench.dart`、`lib/workspace/workspace.dart` —— 逐档合后按符号核我方块仍在（不以行号判）。
2. **自有目录零触碰**：上游本批未改 `lib/kernel/thincoder/**`、`lib/browser/btest/**`、`lib/host_tools/**`（实测 `git diff --name-only 3e6ee91c origin/main` 无命中）⇒ 这些目录下的功能只可能被我方合并动作误删，要求合后 `git status` 零改动可见。
3. **用例面**：登记表里这些档的承载用例（`test/bots/bots_test.dart`、`test/chat/chat_history_rebuild_test.dart`、`test/host_tools/**`、`test/kernel/thincoder_kernel_test.dart` 等）合后全跑，红一条就是丢功能的证据。
4. **内核注册面**：判据仍要 —— 合后确认 thincoder 仍在注册表首位、可切换。（**本行原前提已订正**：上游本批未触 `kernel_registry` / `kernel_types`；Antigravity 是 Claude 内核的 ACP 传输（`c91bf2bd`），不是新注册的内核。判据零成本通过。）

## §2 批次任务与设计（eng-designer）
**状态行**：设计完成



### 2.1 本批条目（覆盖）

需求层 = 台账 #266（core · 归批）；本批无需求档，条目即本表。三向一致 = 本表 ↔ `docs/design/fork-deltas.md` 的登记行 ↔ 台账 #266。

| # | 条目 | 来源 | 覆盖 |
|---|---|---|---|
| 1 | baocode 上游 19 提交并入主仓（`410f1c25` → `origin/main` = `3c12dc90`）；`merge-tree` 实测 0 冲突；合后按 §2.5 逐档按符号核自有块 | §1 | 本批 |
| 2 | 功能丢失审计：9 档共有文件的符号级对账 + 三条硬判据（自有目录零改动 · 登记表承载用例全跑 · thincoder 内核仍在注册表首位） | §1 | 本批 |
| 3 | 版本行随上游：合后 `pubspec.yaml` 与 `lib/update/version.dart` 同为 `2.0.5+38` | §1 | 本批 |
| 4 | 设计档按合后形态更新：`docs/design/fork-deltas.md` 的 9 条已登记行按合后 numstat 重读 + 表外自有块补两行；`docs/design/thincoder-adapter.md` 只核不改 | §1 | 本批 |
| 5 | thincoder 侧核对：落后 0、无合并面，本批只记读数 | §1 | 本批（只核不动） |

### 2.2 设计档落点

`docs/design/fork-deltas.md` 就地更新，不新建档：

1. 第 3 节 9 条已登记行按合后 `git diff --numstat origin/main` 重读（A6）。
2. 补两行表外自有块，按第 1 节的登记形（文件 · 块 · 类型 · 接缝 · 行数预算）：
   - `lib/ide/terminal/links/terminal_link_resolver.dart` · 块 = `fileUriToPath` 的 `on FormatException` 早退（`%E4` 这类合法转义、字节非 UTF-8 ⇒ 返回 null） · 类型 = 修 bug · 接缝 = `file://` URI 到路径的转换（终端链接解析） · 行数预算 = 合后 `git diff --numstat origin/main` 实测值（设计轮预读 +4 / −6；减行是上游本批改动未合入的部分，合后以实测为准）。
   - `test/ide/terminal/links/terminal_link_resolver_test.dart` · 块 = 用例 `a percent escape that is not UTF-8 has no path`（`file:///a/%E4` 与 `file://%E4/foo` 两条断言） · 类型 = 修 bug · 接缝 = 同上 · 行数预算 = 合后实测值（设计轮预读 +13 / −3）。
   依据 `docs/design/fork-deltas.md`「表外发现自有块时先补第 3 节」与「先登记文件、块、类型、接缝和行数预算，再改代码」。
3. 第 3.1 节的 numstat 口径原样执行：非零行必有登记行，零输出判纯上游面。

`docs/design/thincoder-adapter.md` 本批只核不改：版本一致性陈述上一批已改成等式形态，本批不动版本字面值；Antigravity 是 Claude 内核的 ACP 传输，不改 thincoder 适配面。若实施轮核出与盘上不符的陈述，按 D1 归设计席另改，不在本批静默改。

### 2.3 做法与理由

**closest-precedent**：上一批上游合并（`docs/batches/2026-11-22-upstream-merge-89.md`，合 89 提交、10 处冲突）同形 —— 合后逐档 numstat 对账、按符号核块、版本行随上游、登记表重读。本批唯一差异 = 冲突 0 ⇒ 没有逐处解冲突步骤，审计重心落到自动合并的静默丢失面。依据 `docs/design/fork-deltas.md`「冲突清单与 numstat 互为补集，缺一边就有一整类静默丢失」。

**既有件三问**：本批不新增名字 / 组件 / 端点 / 文案，三处都指向已有件。

- `appVersionString`：existing = `lib/update/version.dart` · 名逐字沿用 · 消费方 = `test/update/version_test.dart` 与界面版本读数。
- `KernelRegistry._all`：existing = `lib/kernel/kernel_registry.dart` · 名逐字沿用 · 消费方 = 内核选择列表与 `use()`。
- `HostTools` 接缝：existing = `lib/host_tools/host_tools.dart` · 名逐字沿用 · 消费方 = 3 个 `claude_code` 档与 `image_tools.dart`。

**survey-evidence**：查过 `docs/design/` 全部十一档；相关三档 = `fork-deltas.md`（对账口径与登记行，本批落点）、`thincoder-adapter.md`（只核不改）、`structure-splits.md`（大档拆分立场，本批不拆）。`PROJECT-MANIFEST.json` 读得 `"publicRepos": []` ⇒ 无独立文档仓；上游源码经 `origin` 远端在仓内读，查过，无外部相关来源。

**数据事实**：本批不需读数据 —— 全部断言是 git 树读数与符号计数（§2.5 已列），没有行数、枚举值、字段填充率这类只能靠数据落定的断言。

### 2.4 接口契约（合后形态）

| 面 | 合后形态 | 依据 |
|---|---|---|
| `lib/update/version.dart` 的 `appVersionString` | `'2.0.5+38'` | 依据 `git show origin/main:lib/update/version.dart`「const appVersionString = '2.0.5+38';」 |
| `pubspec.yaml` 的 `version:` | `2.0.5+38` | 依据 `git show origin/main:pubspec.yaml`「version: 2.0.5+38」；上游末端提交是 `3c12dc90` Revert 2.0.6，故回到 2.0.5 且 build 号保留 38 |
| 两档同值 | `test/update/version_test.dart` 校验等式 | 依据 docs/design/fork-deltas.md「两档必须同值，一处改了另一处不跟就是发货缺陷」 |
| `KernelRegistry._all` | `[thincoder, claudeCode]`，thincoder 第一项 | 依据 lib/kernel/kernel_registry.dart「static List<KernelDescriptor> _all = [thincoder, claudeCode];」；合并树 `8f5b5a0f` 同读 |
| Antigravity 的接入面 | 不是 `KernelRegistry` 条目，而是 Claude 内核的 ACP 传输 | 上游提交 `c91bf2bd` 的标题「Antigravity CLI as an upstream, run over ACP as a transport of the Claude kernel (#1255)」；上游本批未触 `lib/kernel/kernel_registry.dart` 与 `lib/kernel/kernel_types.dart` |
| `terminal_link_resolver` 的早退 | `on FormatException` 在盘（转义字节非 UTF-8 时返回 null） | 依据 lib/ide/terminal/links/terminal_link_resolver.dart「on FormatException」；合并树 `8f5b5a0f` 同读 |

数据流不变：版本值只在构建与界面读取；注册表是静态列表；宿主工具通道的注册 → `HostTools.handle` 链路不动。

### 2.5 受影响文件与测试覆盖

**符号级对账（本批审计的主判据面）**：合后读数取合并树 `8f5b5a0f`（`git merge-tree --write-tree HEAD origin/main` 的输出，0 冲突），命令形 `git show 8f5b5a0f:<path> | grep -cF -- "<symbol>"`；合前读数取工作树同命令。逐符号相等 ⇒ 该块合后仍在。

| 档 | 我方块符号名（合前读数 = 合后读数） | 合后 | 依据 |
|---|---|---|---|
| `lib/chat/chat_session.dart` | `ChangesReverted` 1 · `_reviewEvent` 2 · `fallbackModel` 3 · `editorContext` 2 · `canPlanRevert` 1 · `pendingModel` 3 | 全在 | 合并树逐符号 `grep -cF`；合前同值 |
| `lib/images/image_tools.dart` | `HostTools.` 3 · `group: 'images'` 1 | 在 | 同上 |
| `lib/kernel/claude_code/claude_code_kernel.dart` | `host_tools/host_tools.dart` 1 · `HostToolCall` 2 | 在 | 同上 |
| `lib/kernel/claude_code/claude_code_translator.dart` | `HostTools.called` 1 · `HostTool(` 1 | 在 | 同上 |
| `lib/kernel/claude_code/claude_code_transport.dart` | `host_tools.dart` 1 | 在 | 同上 |
| `lib/sidebar/sidebar.dart` | `pendingTitle` 1 · `checksTitle: false` 1 · `onRenamed` 4 | 在 | 同上 |
| `lib/update/version.dart` | `appVersionString` 2 | 在（值随上游改 `2.0.5+38`，A5 核） | 同上 |
| `lib/workbench.dart` | `commandsOf` 2 · `_sidePanelRetryTimer` 4 · `scmScanFailed` 1 · `_sidePanelRetryAt` 4 | 在 | 同上 |
| `lib/workspace/workspace.dart` | `hostTitlesSession` 1 · `_titleAfter` 3 | 在 | 同上 |
| `lib/l10n/app_en.arb` / `app_zh.arb`（键并集行） | `modelsSwitchPending` en 2 · zh 1 | 在 | 同上；生成物由 `flutter gen-l10n` 重产 |
| `lib/ide/terminal/links/terminal_link_resolver.dart`（表外自有块，本批补行） | `on FormatException` 1 | 在 | 同上 |
| `test/ide/terminal/links/terminal_link_resolver_test.dart`（表外用例块，本批补行） | `FormatException` 1 | 在 | 同上 |

**三条硬判据（用户点名）**：

- **自有资产零改动**（判据域 = `docs/design/fork-deltas.md` 第 2 节整档自有资产的路径集；`lib/diagnostics/**` 里的 `frame_watch.dart` / `key_watch.dart` 是共享上游档、按第 3 节行核，从判据域排除）：`git diff --name-only <合并前 HEAD> <合并提交> -- lib/kernel/thincoder lib/browser/btest lib/chat/session lib/host_tools lib/chat/chat_session_overlay.dart lib/chat/editor_context.dart 'lib/platform/process_host*.dart' 'test/kernel/thincoder*_test.dart' test/host_tools test/RTM.md test/integration lib/diagnostics ':(exclude)lib/diagnostics/frame_watch.dart' ':(exclude)lib/diagnostics/key_watch.dart'` 输出 0 行；工作树 `git status --porcelain` 对同一组路径空。上游本批未改这组路径（`git diff --name-only 3e6ee91c origin/main` 同组路径零命中，本席实跑）⇒ 任何改动都来自我方合并动作。
- **登记表承载用例全跑**：`flutter test test/update/version_test.dart test/images/image_tools_test.dart test/host_tools/host_tools_test.dart test/host_tools/host_mcp_server_test.dart test/bots/bots_test.dart test/chat/chat_history_rebuild_test.dart test/chat/session_overlay_test.dart test/kernel/thincoder_kernel_test.dart test/workspace_test.dart test/workspace/preferred_kernel_test.dart test/ide/terminal/links/terminal_link_resolver_test.dart` 全绿（11 档，逐档在盘）；红一条即丢功能的证据。
- **thincoder 内核仍在首位、可切换**：合并树里 `KernelRegistry._all` 第一项 = `thincoder`（§2.4），`use(` 仍在档；`test/workspace/preferred_kernel_test.dart` 与 `test/kernel/thincoder_kernel_test.dart` 进上面那条全跑。

**受影响文件与档位结论**：

- 合后手工改动 = `pubspec.yaml` 与 `lib/update/version.dart`（合并自动取上游值，与上游同值即零手工行）；`docs/design/fork-deltas.md`（重读 + 补两行）。
- 合后生成改动 = `lib/l10n/app_localizations*.dart` 三档：上游本批改了 `app_en.arb` / `app_zh.arb`（本批改动面含这两档），生成物由 `flutter gen-l10n` 重产、零手改（与 A9 同一条）。
- 合后可能改动的档 = 上述 9 档共有文件 —— 仅当符号对账出现缺失时按登记块贴回；0 缺失则零改动。
- **档位结论**：本批不新增自有语义、不新建档；越 800 行的六档（`chat_session` `claude_code_kernel` `claude_code_translator` `sidebar` `workbench` `workspace`）都是上游共享档，按登记表第 3 节存量债裁定「认账不排期」，本批不拆；`image_tools`（602 行）不拆的理由 = 上游共享档 + 本批零新增自有语义。

**受影响文件（机读清单）**

```text
| 档 | 分拆方案 | 行数 |
|---|---|---|
| lib/chat/chat_session.dart | `lib/chat/chat_session.dart` 认账不拆（上游共享档，拆分让两半都成常驻 fork 差异，fork-deltas 第 3 节存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 1528 |
| lib/images/image_tools.dart | 上游共享档；本批零新增自有语义，不拆（拆分让两半都成常驻 fork 差异） | 602 |
| lib/kernel/claude_code/claude_code_kernel.dart | `lib/kernel/claude_code/claude_code_kernel.dart` 认账不拆（上游共享档，存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 4171 |
| lib/kernel/claude_code/claude_code_translator.dart | `lib/kernel/claude_code/claude_code_translator.dart` 认账不拆（上游共享档，存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 2487 |
| lib/kernel/claude_code/claude_code_transport.dart | — | 459 |
| lib/sidebar/sidebar.dart | `lib/sidebar/sidebar.dart` 认账不拆（上游共享档，存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 4678 |
| lib/update/version.dart | — | 112 |
| lib/workbench.dart | `lib/workbench.dart` 认账不拆（上游共享档，存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 6003 |
| lib/workspace/workspace.dart | `lib/workspace/workspace.dart` 认账不拆（上游共享档，存量债裁定）；本批落步 = 实施轮按符号核块后不拆档 | 4389 |
| pubspec.yaml | — | 181 |
| lib/ide/terminal/links/terminal_link_resolver.dart | — | 272 |
| test/ide/terminal/links/terminal_link_resolver_test.dart | — | 199 |
```

行数 = 批起快照 `83ef73ea` 上该档全文的内容行数（末行换行不计）；量法 = `countContentLines`（单源 `thincoder/thincoder-core/agent-tools/batch-tier-gate.mjs`），取数 = `git show 83ef73ea:<档>`。命令（本表 12 档一次跑完，逐行输出 = 行数 + 档名，与本表第三列逐档相等）：

```text
node -e "import('./thincoder/thincoder-core/agent-tools/batch-tier-gate.mjs').then(m=>{const{execFileSync}=require('node:child_process');for(const p of ['lib/chat/chat_session.dart','lib/images/image_tools.dart','lib/kernel/claude_code/claude_code_kernel.dart','lib/kernel/claude_code/claude_code_translator.dart','lib/kernel/claude_code/claude_code_transport.dart','lib/sidebar/sidebar.dart','lib/update/version.dart','lib/workbench.dart','lib/workspace/workspace.dart','pubspec.yaml','lib/ide/terminal/links/terminal_link_resolver.dart','test/ide/terminal/links/terminal_link_resolver_test.dart'])console.log(m.countContentLines(execFileSync('git',['show','83ef73ea:'+p],{encoding:'utf8'})),p)})"
```

### 2.6 验收对照

| # | 判据（机器可检） | 对应条目 |
|---|---|---|
| A1 | `flutter analyze --no-pub` 的 error 数 = 合前基线，且本批新增 error = 0；两读数记 §5 | 1 |
| A2 | §2.5 的 11 个承载用例档全绿（命令见 §2.5），0 挂 | 1、2 |
| A3 | 冲突标记 0：`grep -rn '^<<<<<<<\|^=======$\|^>>>>>>>' lib test` 0 行；`git merge-tree --write-tree --name-only <合并前 HEAD> origin/main` 只输出一个树行（本批预检 = `8f5b5a0f`，0 冲突） | 1 |
| A4 | 符号对账：§2.5 表中每个符号在合并树的 `grep -cF` 读数 = 合前读数；任一行不等 ⇒ 该块丢，按登记块贴回后重读 | 1、2 |
| A5 | 版本两档同值 = `2.0.5+38`：`pubspec.yaml` 的 `version:` 与 `appVersionString`；`git diff origin/main -- pubspec.yaml lib/update/version.dart` 零输出（纯上游面）；`test/update/version_test.dart` 绿 | 3 |
| A6 | numstat 对账两半：① 覆盖 —— 判据域 = 上游本批触碰的 98 档，逐档 `git diff --numstat origin/main -- <path>` 非零 ⇒ 命中登记表行（含本批补的两行），零输出 ⇒ 纯上游面，生成物由 arb 行承载；② 重读 —— 第 3 节 9 条已登记行的行数预算列改写成本批合后读数并读回相等，各读数 ≤ 该行预算（超预算 ⇒ 先补理由再合） | 1、4 |
| A7 | 自有目录零改动：命令见 §2.5，输出 0 行 | 1、2 |
| A8 | 内核注册首位、可切换：合并树的 `KernelRegistry._all` 第一项 = `thincoder`、`use(` 在档；A2 中 `preferred_kernel_test` 与 `thincoder_kernel_test` 绿 | 2 |
| A9 | l10n：合后跑 `flutter gen-l10n`，生成物含 `modelsSwitchPending`（arb 合并树读数 en 2 / zh 1），生成文件零手改 | 1、4 |
| A10 | thincoder 侧：`git -C thincoder rev-list --count origin/main..HEAD` 与 `status --porcelain` 读数记 §5；两档 `_thincoderVersion` 与树里 `thincoder-cli/package.json` 的 `version` 相等（本批不改） | 5 |

### 2.7 用例表

| 类 | 输入 | 期望 | 承载 |
|---|---|---|---|
| 正常 | 0 冲突合入 `3c12dc90` | 合并树逐符号读数 = 合前；A2 全绿 | §2.5 符号表 + A2 命令 |
| 正常 | 版本随上游 | 两档 = `2.0.5+38`，`git diff origin/main` 零输出 | `test/update/version_test.dart` |
| 边界 | 表外自有块（`terminal_link_resolver`）被自动合并 | `on FormatException` 仍在 ⇒ 先补登记行、不丢块 | 合并树 `grep -cF`；本批补行 |
| 错误 | 冲突标记残留 | A3 命中 > 0 ⇒ 不合格 | A3 的 grep |
| 错误 | 非零 numstat 而无登记行 | 停止实施，先补表再合 | `docs/design/fork-deltas.md` 第 3.1 节用例表 |
| 错误 | 两档版本不同值 | `version_test` 红 ⇒ 发货缺陷，改到同值 | `test/update/version_test.dart` |
| 错误 | 合后符号读数 ≠ 合前（A4 不等） | 该块判丢 ⇒ 按登记表该行贴回块，贴回后重读相等 | §2.5 符号表 + A4 |

### 2.8 集成测试设计（RTM 增量）

读 `test/RTM.md` 的十个业务故事段：切会话、失焦、大会话流式、btest、SSH、模型账号、magpie 网关、用量与上下文分段、模型回退、Quick Open（用例条数与行数逐批读，本档不写死）。

本批增量 = **零行**：不破行、不增行、不删行。理由：

- 本批的手工改动不改任何自有业务可观察结果：9 档块按符号核后行为面不变（§2.5），版本行与注释不进业务链。
- 上游 19 提交自带的新面（Antigravity、上下文面板、PDF 代理等）在本批不立新行：RTM 准入的两条来路都不成立——本批没有带进新的业务场景需求，也没有一条生产问题报告指向它们。上游能力面在 RTM 已有既有承载形（回溯需求列记上游能力、本仓无需求条目的五行：7-1 · 8-1 · 9-1 · 11-1 · 12-1），本批不改这些行。

收口按最近入口复跑用例体在盘的五段：

- 「切会话」（1-1）·「失焦」（2-1）·「大会话流式」（3-1）·「btest」（4-1 / 5-1 / 6-1）·「用量与上下文分段」（10-1 / 10-2）——上游本批改到 `chat_session.dart` / `sidebar.dart` / `workbench.dart` / `models/**` 与用量帧，这五段入口最近；用例体在 `test/integration/chat_flows_test.dart`、`btest_flows_test.dart`、`thincoder_usage_test.dart`。
- 「模型回退」（11-1）与「Quick Open」（12-1）的用例体不在盘（行已定、待 harness）⇒ 本批不装跑过。若上游改动使这两行需要重判，按该行原地改写并在 §5 / §6 点名。

### 2.9 关键决策

1. **直接 `git merge origin/main`，按实测 0 冲突走**。被拒备选 = 逐档 cherry-pick：19 提交逐笔落地会把一次树合并拆成 19 次验证，且上游内部依赖次序无人保证；merge 一次落定，审计在合后树上做。
2. **版本取上游自带的 `2.0.5+38`，不自造 2.0.6 线**。上游 `142feecf` 发 2.0.6 后 `3c12dc90` 撤回，pubspec 回到 2.0.5 而 build 号保留 38；本仓规则是跟随上游 patch + build。被拒备选 = 抬到 2.0.6+39，那是对着一次被撤回的发版走。
3. **审计不靠冲突清单，靠合后符号计数**。依据 fork-deltas 第 3.1 节：自有块被自动合并吃掉的形态正是零冲突。被拒备选 = 只核冲突档，那在 0 冲突的本批等于什么也没核。
4. **表外自有块先补登记再谈其它**。`terminal_link_resolver` 的 `on FormatException` 是本批审计自己抓出的第 10 处块；依据「表外不许改上游档」与「表外发现自有块时先补第 3 节」。被拒备选 = 删块让表干净，代价是那段产品语义永久消失。
5. **Antigravity 随上游接入，本仓不动注册表**。它不是内核条目，是 Claude 内核的 ACP 传输；`KernelRegistry._all` 保持 `[thincoder, claudeCode]`。被拒备选 = 把它另立内核条目，那要改自有注册表且无需求支持。

### 2.10 边界（本批不做）

- 不改上游实现，不把任何档回退成旧 fork 版本；0 冲突则不手工重写任何上游档。
- 不新建设计档；`docs/design/thincoder-adapter.md` 只核不改。
- 不手改 `lib/l10n/app_localizations*.dart` 生成物（`flutter gen-l10n` 重产）。
- 不拆越线大档（存量债裁定）；不修合前既有失败用例（出现就按归因记 §5，干净合前检出复跑对照）。
- 不跑全量与集成套件：父侧收口运行是唯一一次集成运行。
- 无 UI / 交互决策：本批不改界面，上游界面变化随上游，无 `open` 项。

### 2.11 上抛项与发现

- **[发现 · 知会] §1 条目 4 的前提与盘上不符**：`kernel_registry` / `kernel_types` 都不在上游本批改动面（`git diff --name-only 3e6ee91c origin/main` 无命中），Antigravity 按提交标题是 Claude 内核的 ACP 传输。判据本身仍成立且零成本通过（§2.4 / A8），故不阻断；§1 是否改写由主 agent 定。
- **[发现] 表外自有块**：`lib/ide/terminal/links/terminal_link_resolver.dart` 与其用例档在本批两侧都改、登记表无行 —— 这是「九档之外」的丢功能面，正是用户点名要查的那类。按第 3.1 节本批补两行（§2.2），不改产品语义。
- **[知会] thincoder 仓**：本轮实测领先 29 / 落后 0、工作树干净，本批无合并面；A10 只记读数。

## §3 设计评审（评审子代理）
**状态行**：评审通过



### 轮次 1（评审子代理）

**结算**：未签发（no-valid-echo）· 2026-11-24

    | # | Severity | Status | Evidence |
    |---|----------|--------|----------|
    | 1 | 🔴 | New | §2.6 A2 and §2.5 third hard criterion name `test/kernel/claude_sdk_tools_test.dart`; `**/claude_sdk_tools_test.dart` has no matches, and `host-tool-channel.md` §16 reads "旧档已删" |
    | 2 | 🟡 | New | §2.2 "`on FormatException` 3 行 + 用例 13 行" vs fork-deltas §1 "先登记文件、块、类型、接缝和行数预算，再改代码" |
    | 3 | 🟡 | New | §2.6 A6 "非零 ⇒ 命中登记表行（含本批补的两行）" — no line covers the re-read of the nine existing rows |
    | 4 | 🟡 | New | §2.5 "行数 = 批起快照 `83ef73ea` 上的 `countContentLines` 读数" — measure and snapshot, no command |
    | 5 | 🟡 | New | §2.7 错误 rows are "冲突标记残留" / "非零 numstat 而无登记行" / "两档版本不同值"; A4's symbol-drop condition absent |
    | 6 | 🟡 | New | §2.5 "`-- lib/kernel/thincoder lib/browser/btest lib/host_tools`" vs fork-deltas §2 whole-file asset list |
    | 7 | 🟡 | New | §2.8 "不为上游功能代拟用例" vs `test/RTM.md` §7 "上游本批能力，本仓无对应需求条目" (also §8/§9/§11/§12) |
    | 8 | 🔵 | New | §2.5 "合后手工改动 = `pubspec.yaml` 与 `lib/update/version.dart`" vs A9 "生成文件零手改" |
    | 9 | 🔵 | New | fork-deltas §8.2 "`lib/l10n/app_en.arb:8910`" — `modelsSwitchPending` now reads at en 9117 |
    本轮未回显有效 token（评审回执不完整）
    计数：🔴 1 · 🟡 6 · 🔵 2 · 未标 0


### 轮次 2（评审子代理）

**结算**：已签发（pass）· 2026-11-24

    | # | Severity | Status | Evidence |
    |---|----------|--------|----------|
    | 1 | 🔴 | Fixed | §2.5 "（11 档，逐档在盘）" + A2 "§2.5 的 11 个承载用例档全绿"; all 11 files resolve on disk, the stale `claude_sdk_tools_test.dart` path is gone |
    | 2 | 🟡 | Fixed | §2.2 now "类型 = 修 bug · 接缝 = `file://` URI 到路径的转换（终端链接解析） · 行数预算 = 合后 `git diff --numstat origin/main` 实测值" |
    | 3 | 🟡 | Fixed | A6 "② 重读 —— 第 3 节 9 条已登记行的行数预算列改写成本批合后读数并读回相等" |
    | 4 | 🟡 | Fixed | §2.5 "量法 = `countContentLines`（单源 `thincoder/thincoder-core/agent-tools/batch-tier-gate.mjs`）" + the 12-path `node -e` command; `export function countContentLines` confirmed |
    | 5 | 🟡 | Fixed | §2.7 row "合后符号读数 ≠ 合前（A4 不等）" |
    | 6 | 🟡 | Fixed | §2.5 sweep now names "lib/chat/session lib/host_tools … test/integration lib/diagnostics" with the two shared-file excludes |
    | 7 | 🟡 | Fixed | §2.8 "回溯需求列记上游能力、本仓无需求条目的五行：7-1 · 8-1 · 9-1 · 11-1 · 12-1" |
    | 8 | 🔵 | Fixed | §2.5 "合后生成改动 = `lib/l10n/app_localizations*.dart` 三档" |
    | 9 | 🟡 | Unfixed | §8.2 "内核 getter `lib/kernel/agent_kernel.dart:143`" — that anchor lands on the `tools` field doc; `String? get pendingModel;` sits elsewhere in the file |
    | 10 | 🟡 | New | §2.5 "按登记表第 3 节存量债裁定「认账不排期」" vs the registry list "**存量债（过 800 行的上游共享档，`wc -l` 实测）**：`lib/kernel/claude_code/claude_code_kernel.dart` 3881" — no `sidebar`/`translator` entry |
    | 11 | 🔵 | New | §2.2 "接缝 = `file://` URI 到路径的转换（终端链接解析）" vs §3 rows naming symbols such as `ConfirmsRename` |
    VERDICT: pass
    计数：🔴 1 · 🟡 8 · 🔵 2 · 未标 0

## §4 用户批准（主 agent）

**批准（用户原话）**：「拉代码更新；这次拉代码的时候多看看我们是不是丢失了什么功能；另外thincoder和baocode都有更新，全部更新」——批级授权，覆盖本批五条条目，并点名本批审计重点 = 丢功能面。

**设计评审**：第 1 轮 `VERDICT: changes-required`（🔴1 / 🟡6 / 🔵2）→ 设计席逐条修完 → 第 2 轮 `VERDICT: pass`。

**实施**：评审通过后按批级授权直接派实施（`eng-coder#5`），未再单点确认。

## §5 实施记录（eng-coder）
**状态行**：实施完成



### 5.1 交付摘要

| 面 | 落点 | 读数 |
|---|---|---|
| 合并 | `main` 的合并提交 `569c2fe3`（第一父 `ac669ccb`，第二父 `origin/main` = `3c12dc90`） | 0 冲突；上游 19 提交 / 98 档 |
| 合并树预检 | `git merge-tree --write-tree --name-only 410f1c25 origin/main` | 只输出一个树行 `8f5b5a0f`；与合并提交树只差 `docs/design/fork-deltas.md`（批起即暂存的一行，见 5.3-2） |
| 版本 | `pubspec.yaml` 的 `version:` 与 `lib/update/version.dart` 的 `appVersionString` | 两档 = `2.0.5+38`；`git diff origin/main -- pubspec.yaml lib/update/version.dart` 零输出 |
| 设计档 | `docs/design/fork-deltas.md`（`1e6870bd` + 去漂移行号一笔） | 9 条已登记行按合后 numstat 重读；补 2 行（terminal_link_resolver 与其用例档）；11 insertions / 9 deletions |
| 手工代码改动 | 无 | 上游自动合并即目标形态；`flutter gen-l10n` 重跑零 diff |
| 提交 | `ac669ccb`（批起暂存行）· `569c2fe3`（合并）· `1e6870bd`（登记表）· `f4a9156a`（image_tools 行去漂移行号） | 工作树只剩未跟踪的本批档 |

### 5.2 验收对照读数

| # | 读数 |
|---|---|
| A1 | `flutter analyze --no-pub`：合前（`410f1c25` 工作树）**11 issues / 0 error**（9 info + 2 warning，226.2s）；合后 **11 issues / 0 error**（26.0s）；两份输出 diff 为空 ⇒ 新增 error = 0，issue 集合逐条相同。 |
| A2 | 11 档一次跑完（命令即 §2.5 那条）：**339 通过 / 2 挂**。两挂 = `test/bots/bots_test.dart:1008`（`its chat read again as the app starts, and read further back, is nothing new`，`expect(session.loadingHistory, isTrue)` 得 false）与 `test/workspace_test.dart`（`a folder one kernel listed is still listed for another`，期望 `['/tmp/project']` 得 `[]`）。**归因（§2.10 的干净合前对照）**：`git worktree add ... 410f1c25` 的干净树里 `flutter pub get --offline` 后按同名单跑，两条以同一断言同一行号复红 ⇒ 合前既有，非本批丢功能；其余 9 档全绿。两条都属登记表承载面，是合前就存在的产品缺陷，本批不修（§2.10 边界），建议父侧单独立项。 |
| A3 | `grep -rn '^<<<<<<<\|^=======$\|^>>>>>>>' lib test` ⇒ **0 行**；合并树预检只输出一个树行（`8f5b5a0f`）。 |
| A4 | §2.5 符号表逐档逐符号 `grep -cF`：合前（`410f1c25`）与合后（`569c2fe3`）**13 个档位（12 行，其中 l10n 行含 `app_en.arb` / `app_zh.arb` 两档）全部相等，0 处不等**（逐符号读数见 5.6）。 |
| A5 | 两档同值 `2.0.5+38`；对 `origin/main` 零输出；`test/update/version_test.dart` 5 条全过（11 档回归内）。 |
| A6 | ① 上游本批触碰 **98 档**；对 `origin/main` 非零的 **15 档**逐档命中登记行 —— 9 条已登记行覆盖 8 个档（chat_session · image_tools · claude_code_kernel · claude_code_translator · claude_code_transport · sidebar · workbench · workspace），`app_en.arb` / `app_zh.arb` 由 l10n 行承载，`app_localizations*.dart` 三档生成物由 arb 行承载（第 3.1 节口径），本批补的两行覆盖 `terminal_link_resolver` 与其用例档；其余 **83 档零输出 = 纯上游面**（`version.dart` / `pubspec.yaml` 在零输出面内）。② 9 条已登记行按 2026-11-23 合后读数改写并读回相等：chat_session `+179 / −72`（净 107 ≤180）· image_tools `+5 / −3`（净 2，预算句按实测改正，见 5.3-1）· claude_code_kernel `+7 / −6`（净 1 ≤1）· workbench `+56 / −3`（面板 10 · 扫描 46，在预算内）· sidebar `+11 / −3` · claude_code_translator `+2 / −1` · claude_code_transport `+1 / −1` · workspace `+125 / −31`（四块 ≤40 存量）· version+pubspec `0 / 0`。两行新登记：terminal_link_resolver `+3 / −0`、其用例档 `+13 / −0`。 |
| A7 | 判据域命令（`git diff --name-only 410f1c25 569c2fe3 -- <§2.5 自有路径集>`）⇒ **0 行**；同路径 `git status --porcelain` ⇒ **0 行**。 |
| A8 | `lib/kernel/kernel_registry.dart`：`static List<KernelDescriptor> _all = [thincoder, claudeCode];`（thincoder 第一项）、`static void use(List<KernelDescriptor> kernels) => _all = kernels;` 在档；`preferred_kernel_test` 与 `thincoder_kernel_test` 在 11 档内全绿。 |
| A9 | `flutter gen-l10n` 重跑后 `git status -- lib/l10n/` 空（零手改）；`modelsSwitchPending` 读数：`app_en.arb` 2 · `app_zh.arb` 1 · `app_localizations.dart` 2 · `app_localizations_en.dart` 1 · `app_localizations_zh.dart` 1。 |
| A10 | thincoder 仓：`rev-list --count origin/main..HEAD` = **29**（领先）、`HEAD..origin/main` = **0**（落后）、`status --porcelain` = **0 行**；`tool/build_windows.dart` / `tool/build_macos.dart` 的 `_thincoderVersion` 均 `'0.12.82'` = `thincoder/thincoder-cli/package.json` 的 `"version": "0.12.82"`。本批不改该仓。 |

### 5.3 决策披露与偏离

1. **image_tools 行的预算句改正（设计档）**：原「净增 ≤1 行（第二根 import）」与登记块自身不符 —— 块含 `group` 行 1 行 + import 1 行 = 净 2。按 A6 ②「改写成本批合后读数」与第 1 节「首次登记行放实测值」改成 ≤2，并在行内写明证据：2026-10-29 首次登记当日按同口径实测已是 `+5 / −3`（`git diff --numstat <当日上游 tip> d9aa2342 -- lib/images/image_tools.dart`）⇒ 块未长大，是预算句少算了一行。这是设计档的一句预算文字，不是产品语义改动。
2. **批起暂存区的一处 fork-deltas 行**：批起时 `docs/design/fork-deltas.md` 已有一处暂存的 l10n 去行号改动（非本席撰写），它挡住了 `git merge`（`Your local changes to the following files would be overwritten by merge`）。为解锁合并，原样单独提交为 `ac669ccb`，未改一字。
3. **A2 的两条合前既有失败不修**：按 §2.10「不修合前既有失败用例（出现就按归因记 §5，干净合前检出复跑对照）」记在 5.2 A2。两条都属登记表承载面 ⇒ 是合前就存在的产品缺陷，不在本批授权内。
4. **`docs/design/thincoder-adapter.md` 只核不改，核出一处与盘上不符**：该档写「常量 `thincoderVerifiedVersion = '0.12.74'`」，而盘上是 `ThincoderLocator.verifiedVersion`（`lib/kernel/thincoder/thincoder_locator.dart:126`：`static const verifiedVersion = '0.12.74';`），代码面 `thincoderVerifiedVersion` 零命中（`lib/` / `test/` / `thincoder/` 皆无；只有该档自己的文字写着这个名字）。值不变（0.12.74），按 D1 归设计席另改，本批没动。
5. **设计评审第 2 轮第 9 条仍在盘**：`docs/design/fork-deltas.md` §8.2 的 `lib/kernel/agent_kernel.dart:143` 锚点（评审判定落错位、记 Unfixed；盘上 `String? get pendingModel;` 在 `:191`）本批未改 —— 设计席笔面，且不在 §2.2 的编辑集内。
6. **环境处置**：本机 PATH 无 `flutter`，用仓内 `build/flutter-3475/flutter/bin/flutter.bat`；`.dart_tool/hooks_runner` 的 hook dill 报 `Invalid SDK hash`（旧 SDK 编的缓存），移到 `.dart_tool/hooks_runner.stale-20261124` 后由 Flutter 重建（两者都在 git 忽略面内，不进交付）。失败归因用的临时 worktree `D:/baocode-premerge` 已 `git worktree remove --force` 清掉。

### 5.4 审计与评审轮次

| 轮 | 面 | 结论 | 处置 |
|---|---|---|---|
| 1 | explore 只读审计（对照 §2） | `AUDIT: findings 3` —— 三条全部是「§5 尚未写」，其余：无内容偏离、无表外改动、无 doc drift | 本节落地即闭合 |
| 2 | advisor code 评审（第 1 轮，全量） | `VERDICT: changes-required`：🔴 §5 空（A1/A10「读数记 §5」无落点）；🟡 §4 用户批准空；🟡 fork-deltas §8.2 行号锚点错；🔵 image_tools 行内坐标漂移 `:47`/`:49`（实为 `:48`/`:50`）；🔵 §2.5 机读清单漏 `app_en.arb`/`app_zh.arb` | 🔴 = 本节；🔵 image_tools 行已去行号（改符号名）；🟡 §4 空与 §2.5 机读清单归主 agent / 设计席；🟡 §8.2 锚点是设计席笔面且已由设计评审轮次 2 判 Unfixed，本批不动 |
| 3 | advisor code 评审（第 2 轮，只验修正） | 结论见下方「第 2 轮结果」 | — |

- 自修轮次：3（§5 落地；image_tools 行去漂移行号；第 2 轮 pass 后仅补记录 —— A4 单位、提交 sha、本轮结果，不触代码）。
- 终态：clean（第 2 轮 pass；余下条目均非 must-fix，分属主 agent / 设计席笔面）。

**第 2 轮结果**：`VERDICT: pass`。上一轮 5 条：🔴 1 已修（§5 落地）、🔵 1 已修（image_tools 行去行号）、🟡 2 与 🔵 1 判 Accepted（§4 空归主 agent；§2.5 机读清单漏 arb 归设计席；§8.2 锚点属设计席且设计评审已判 Unfixed）。本轮新提 5 条（🟡 3 + 🔵 2，均非 must-fix）：A2「0 挂」措辞与 §2.10 的并存交设计席改；image_tools 预算上限改正请设计席 ratified；两条合前红用例的立项归父侧；A4 单位与本清单提交 sha 已随本条一并补正。

### 5.5 落地核对

**落地核对：无** —— 合后读数已按 §2.2 写回 `docs/design/fork-deltas.md` 第 3 节；`docs/design/thincoder-adapter.md` 核出的符号名不符是合前既有陈述，不是本批落地造成（见 5.3-4）；§8.2 的锚点错同理（见 5.3-5）；无其它设计档陈述被本批改动变假。

### 5.6 A4 符号对账逐条读数（合前 `410f1c25` / 合后 `569c2fe3`，`grep -cF` 行计数）

| 档 | 逐符号读数 |
|---|---|
| `lib/chat/chat_session.dart` | `ChangesReverted` 1/1 · `_reviewEvent` 2/2 · `fallbackModel` 3/3 · `editorContext` 2/2 · `canPlanRevert` 1/1 · `pendingModel` 3/3 |
| `lib/images/image_tools.dart` | `HostTools.` 3/3 · `group: 'images'` 1/1 |
| `lib/kernel/claude_code/claude_code_kernel.dart` | `host_tools/host_tools.dart` 1/1 · `HostToolCall` 2/2 |
| `lib/kernel/claude_code/claude_code_translator.dart` | `HostTools.called` 1/1 · `HostTool(` 1/1 |
| `lib/kernel/claude_code/claude_code_transport.dart` | `host_tools.dart` 1/1 |
| `lib/sidebar/sidebar.dart` | `pendingTitle` 1/1 · `checksTitle: false` 1/1 · `onRenamed` 4/4 |
| `lib/update/version.dart` | `appVersionString` 2/2 |
| `lib/workbench.dart` | `commandsOf` 2/2 · `_sidePanelRetryTimer` 4/4 · `scmScanFailed` 1/1 · `_sidePanelRetryAt` 4/4 |
| `lib/workspace/workspace.dart` | `hostTitlesSession` 1/1 · `_titleAfter` 3/3 |
| `lib/l10n/app_en.arb` / `app_zh.arb` | `modelsSwitchPending` 2/2 · 1/1 |
| `lib/ide/terminal/links/terminal_link_resolver.dart` | `on FormatException` 1/1 |
| `test/ide/terminal/links/terminal_link_resolver_test.dart` | `FormatException` 1/1 |

## §6 验证与收口（父代理）

### 6.1 父侧独立复核（不复述 §5，只记我自己跑出来的读数）

| 判据 | 父侧读数 |
|---|---|
| 合并提交 | `569c2fe3` 在 `HEAD` 历史内；第一父 `ac669ccb`、第二父 `3c12dc90` |
| 落后上游 | `git rev-list --count HEAD..origin/main` = **0** |
| 冲突标记 | `<<<<<<<` / `=======` / `>>>>>>>` 在 `lib` `test` 内 **0 行** |
| 版本 | `pubspec.yaml` 与 `appVersionString` 两处 **`2.0.5+38`** |
| A4 复跑 | 按 §5.6 同符号集合再跑一遍 `grep -cF`（合前 `410f1c25` / 合后 `569c2fe3`）⇒ **全部相等，0 处丢块** |
| 工作树 | 只剩本批档（未跟踪 → 已 add），无其它改动 |

### 6.2 集成测试（父侧收口跑，§2.8 的那一次）

- 命令：`flutter test test/integration/`，在合并树 `569c2fe3`
- 读数：**+6 −2**（8 例，6 过 2 挂）
- 挂的两例：`chat_flows` **1-1**「切换两次会话五次：每次切换起一个进程，窗口不卡」与 **2-1**「窗口不可见时流式回复：不重绘，切回来内容还在原位」
- **归因（§2.10 口径，非推理）**：`git worktree add /d/bao-premerge-410f1c25 410f1c25` 建合并前独立树，`flutter test test/integration/chat_flows_test.dart` 得 **+1 −2** —— **同两例、同断言、同位置复红**（只有 3-1 绿）。⇒ **合前既有，非本批引入**
- 集成集现状：**8 / 50–100** 窗口；本批新增 **0** 例、改写 **0** 例（§2.8 声明零增量，理由已在 §2.8 落地）
- 归因用的工作树已删，环境复位

### 6.3 落地核对

§5.5 记「落地核对：无」。父侧确认成立：合后读数已按 §2.2 写进 `docs/design/fork-deltas.md` 第 3 节（9 行改写 + 补 2 行），没有设计档陈述被本批落地改假。§8.2 锚点错、thincoder-adapter 符号名不符均为**合前既有**，不记作本批落地造成。

### 6.4 文档门

`doc_check(mode:"gate", docs:["docs/design/fork-deltas.md"])` ⇒ **`DOC-CHECK GATE: PASS`**。本批档自身由 `close` 时的门再判一次（批档整档免悬空判据，段落长与行号锚仍判）。

### 6.5 本批新债

**本批新债 3 条**：#267 · #268 · #269

- **#267**（tech_todo · 归批）两条合前既有红单测：`bots_test` 的 `loadingHistory` 断言、`workspace_test` 的内核文件夹列表断言
- **#268**（tech_todo · 归批）`fork-deltas.md` 设计席待修五项：§8.2 四个行号锚、thincoder-adapter 符号名、§2.5 机读清单漏 `app_en.arb` / `app_zh.arb`、image_tools 预算上限改正待 ratified
- **#269**（tech_todo · 条件）两条合前既有红集成例：`chat_flows` 1-1 / 2-1

三条都不是本批能顺手修的：前两条属他人笔面（父侧不代写子席段落），第三条超出本批边界且需先判定产品缺陷还是用例过时。

### 6.6 台账结算

- **#266**（本批）在途 → 待核销 → 已核销
- 顺带清账：**#260**（thincoder 升 0.12.82）已核销 —— 落地核实 `thincoder-cli/package.json` = 两处 `_thincoderVersion` = `0.12.82` 三方同值
- 顺带清账：**#228**（空会话清理）已核销 —— 清理已执行（删 34 个 0 消息会话，有内容的 18 个按用户原话保留）
- 未动：**#255** 三能力批仍在途（非本批工作；设计已改完，自 2026-11-16 起停等评审）

### 6.7 收口回扫

- **deferred-batch re-check**：无暂缓批（`进行中` + 暂缓标记的档为 0）
- **user-doc face sync**：本批未改 `README.md` / `README_CN.md`，未触用户可见能力 ⇒ 无同步项
- **shelved-list re-check**：无搁置项
- **§2 ↔ §5 对账**：§2.6 十条判据逐条有 §5.2 读数；A2「0 挂」措辞与实际「339 过 / 2 挂（合前既有）」不一致 —— 已判**澄清成立**（挂的两条非本批引入，措辞由 #268 校准）

### 6.8 未收敛项（不入本批，已各有去处）

- `fork-deltas.md` §8.2 还剩四个行号锚 → #268
- §2.5 机读清单漏 arb 两档 → #268
- image_tools 行预算上限由 ≤1 改 ≤2 需设计席 ratified → #268
- 四条合前既有红用例（2 单测 + 2 集成）→ #267 / #269
