import SwiftUI
import MoostCore

/// 設定画面（design.md 6.6）。保存は各項目の変更時（Flutter 版と同じ）。
/// ログイン時自動起動は OS 実状態（SMAppService）を正とし、設定ファイルには持たない。
struct SettingsScreen: View {
    @EnvironmentObject var model: AppModel

    @State private var terminalApp = "Terminal.app"
    @State private var recentLimit = 20
    @State private var claudePath = ""
    @State private var piProvider = ""
    @State private var piModel = ""
    @State private var copyAnimation = true

    // MCP 連携（保存先: 外部ツール側。moost の設定ファイルには持たない）
    @State private var mcpClaudeCodeConnected = false
    @State private var mcpCodexConnected = false
    @State private var mcpClaudeDesktopConnected = false
    @State private var mcpHermesConnected = false
    @State private var mcpZedConnected = false
    @State private var mcpBusy = false
    @State private var mcpBusyTarget: String?
    @State private var mcpMessage: String?

    private let mcpService = McpSetupService()

    /// 実行中バイナリ自身を MCP サーバーとして登録する（<binary> mcp）。
    private var mcpBinaryPath: String {
        let raw = Bundle.main.executablePath ?? CommandLine.arguments[0]
        return URL(fileURLWithPath: raw).standardizedFileURL.path
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "設定") {
                model.backToList(returningTo: model.tab)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    label("復帰先ターミナル")
                    Picker("", selection: $terminalApp) {
                        Text("Terminal.app").tag("Terminal.app")
                        Text("iTerm2").tag("iTerm2")
                        Text("Kitty").tag("kitty")
                        Text("Zed").tag("zed")
                        Text("Herdr").tag("herdr")
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .onChange(of: terminalApp) { _, value in
                        save { $0.terminalApp = value }
                    }

                    label("直近セッション表示件数（5〜100、5 刻み）")
                    HStack {
                        Text("\(recentLimit) 件")
                            .font(.system(size: 12))
                        Spacer()
                        Stepper("", value: $recentLimit, in: 5...100, step: 5)
                        .onChange(of: recentLimit) { _, value in
                            save { $0.recentSessionLimit = value }
                        }
                    }

                    label("claude コマンドのパス（要約用）")
                    TextField("空欄で自動検出", text: $claudePath)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12))
                        .onSubmit {
                            save { $0.claudePath = claudePath }
                            model.detectClaudePath()
                        }
                    Text(model.detectedClaudePath)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)

                    divider()

                    label("pi の provider（起動時に --provider を渡す）")
                    TextField("空欄で pi の既定に従う", text: $piProvider)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12))
                        .onSubmit {
                            save { $0.piProvider = piProvider }
                        }

                    label("pi の model（起動時に --model を渡す）")
                    TextField("空欄で pi の既定に従う", text: $piModel)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 12))
                        .onSubmit {
                            save { $0.piModel = piModel }
                        }

                    divider()

                    label("コピー成功アニメーション")
                    Toggle("コピー時に円周スイープとチェックマークを表示する", isOn: $copyAnimation)
                        .toggleStyle(.switch)
                        .font(.system(size: 12))
                        .onChange(of: copyAnimation) { _, value in
                            save { $0.copyAnimation = value }
                        }
                    Text("OFF にするとスイープを省略し、チェックマークをやや長めに表示します")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)

                    divider()

                    Toggle("ログイン時に自動起動", isOn: Binding(
                        get: { model.autoLaunchEnabled },
                        set: { model.setAutoLaunch($0) }))
                        .toggleStyle(.switch)
                        .font(.system(size: 12))
                    Text("OS のログイン項目として管理されます（設定ファイルには保存しません）")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)

                    divider()

                    label("MCP 連携（Claude Code / Codex CLI / Claude Desktop / Hermes / Zed へ登録）")
                    Text("実行中の MoostApp（\(mcpBinaryPath)）を mcp サブコマンド付きで")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    Text("各エージェントの MCP サーバーとして登録します")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    Text("Zed の settings.json は JSONC コメント付きですが、登録時にコメントは保持されません（既存の設定キーは保持します）")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    mcpTargetRow(
                        title: "Claude Code",
                        connected: mcpClaudeCodeConnected,
                        connect: { try mcpService.registerClaudeCode(binaryPath: mcpBinaryPath) },
                        disconnect: { try mcpService.unregisterClaudeCode() })
                    mcpTargetRow(
                        title: "Codex CLI",
                        connected: mcpCodexConnected,
                        connect: { try mcpService.registerCodex(binaryPath: mcpBinaryPath) },
                        disconnect: { try mcpService.unregisterCodex() })
                    mcpTargetRow(
                        title: "Claude Desktop",
                        connected: mcpClaudeDesktopConnected,
                        connect: { try mcpService.registerClaudeDesktop(binaryPath: mcpBinaryPath) },
                        disconnect: { try mcpService.unregisterClaudeDesktop() })
                    mcpTargetRow(
                        title: "Hermes",
                        connected: mcpHermesConnected,
                        connect: { try mcpService.registerHermes(binaryPath: mcpBinaryPath) },
                        disconnect: { try mcpService.unregisterHermes() })
                    mcpTargetRow(
                        title: "Zed",
                        connected: mcpZedConnected,
                        connect: { try mcpService.registerZed(binaryPath: mcpBinaryPath) },
                        disconnect: { try mcpService.unregisterZed() })
                    if let mcpMessage {
                        Text(mcpMessage)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }

                    divider()

                    versionSection()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
        .onAppear {
            loadFromModel()
            refreshMcpState()
        }
    }

    private func mcpTargetRow(
        title: String,
        connected: Bool,
        connect: @escaping @Sendable () throws -> Void,
        disconnect: @escaping @Sendable () throws -> Void
    ) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12))
            Spacer()
            if mcpBusyTarget == title {
                ProgressView()
                    .controlSize(.small)
            } else if connected {
                Text("連携済み")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Button("解除") {
                    runMcpAction(title, disconnect, success: "解除しました")
                }
                .controlSize(.small)
                .disabled(mcpBusy)
            } else {
                Button("連携") {
                    runMcpAction(title, connect, success: "連携しました")
                }
                .controlSize(.small)
                .disabled(mcpBusy)
            }
        }
    }

    private func runMcpAction(_ title: String, _ action: @escaping @Sendable () throws -> Void, success: String) {
        mcpBusy = true
        mcpBusyTarget = title
        mcpMessage = nil
        Task {
            let result: Result<String, Error>
            result = await Task.detached {
                do {
                    try action()
                    return .success(success)
                } catch {
                    return .failure(error)
                }
            }.value
            switch result {
            case .success(let message): mcpMessage = "\(title): \(message)"
            case .failure(let error): mcpMessage = "\(title): \(error.localizedDescription)"
            }
            mcpBusy = false
            mcpBusyTarget = nil
            refreshMcpState()
        }
    }

    private func refreshMcpState() {
        Task {
            let values = await Task.detached(priority: .utility) { () -> (Bool, Bool, Bool, Bool, Bool) in
                let service = McpSetupService()
                return (service.isClaudeCodeConnected(),
                        service.isCodexConnected(),
                        service.isClaudeDesktopConnected(),
                        service.isHermesConnected(),
                        service.isZedConnected())
            }.value
            mcpClaudeCodeConnected = values.0
            mcpCodexConnected = values.1
            mcpClaudeDesktopConnected = values.2
            mcpHermesConnected = values.3
            mcpZedConnected = values.4
        }
    }

    private func divider() -> some View {
        Divider().padding(.vertical, 2)
    }

    /// バージョン表示 + 手動「更新を確認」（Issue #140）。
    /// 更新の実行導線自体はフッターの更新ボタン（Issue #12 移植）と同じ
    /// UpdateButtonView をその場で使い、モーダルは出さない（design.md 7章【5】）。
    private func versionSection() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            label("バージョン")
            Text("Moost \(AppInfo.displayVersion)")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                Button("更新を確認") { model.checkForUpdateNow() }
                    .controlSize(.small)
                    .disabled(model.manualUpdateCheck == .checking)
                updateCheckStatus
            }
        }
        .padding(.bottom, 4)
    }

    /// 「更新を確認」の結果表示。新版あり時は UpdateButtonView の full flow
    /// （確認ピル → brew 実行 → 再起動）をインラインで提示する。
    @ViewBuilder
    private var updateCheckStatus: some View {
        switch model.manualUpdateCheck {
        case .idle:
            EmptyView()
        case .checking:
            Text("確認しています…")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        case .upToDate:
            Text("最新です")
                .font(.system(size: 11))
                .foregroundStyle(.green)
        case .available(let info):
            UpdateButtonView(update: info,
                             isInstallBroken: false,
                             copyAnimation: model.settings.copyAnimation)
                .id(info.version)
        case .failed:
            Text("更新チェックに失敗しました。しばらくしてから再試行してください")
                .font(.system(size: 11))
                .foregroundStyle(.orange)
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
    }

    private func loadFromModel() {
        let s = model.settings
        terminalApp = s.terminalApp
        recentLimit = min(max(Int((Double(s.recentSessionLimit) / 5).rounded()) * 5, 5), 100)
        claudePath = s.claudePath
        piProvider = s.piProvider
        piModel = s.piModel
        copyAnimation = s.copyAnimation
    }

    /// 現在の編集値を反映した Settings を保存する。
    private func save(_ mutate: (inout MoostCore.Settings) -> Void) {
        var updated = model.settings
        mutate(&updated)
        model.saveSettings(updated)
    }
}

/// 注意画面（design.md 6.1）。利用枠消費・権限・保持期間・更新タイミングを説明する。
struct NotesScreen: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "注意") {
                model.backToList(returningTo: model.tab)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    note("ターミナル操作の権限",
                         "セッションへの初回復帰時に macOS のオートメーション権限ダイアログが出ます"
                         + "（一度「許可」を選べば以後は出ません）。"
                         + "Terminal.app / iTerm2 は別ウィンドウで開きます。"
                         + "Kitty は AppleScript 非対応のためリモコン経由で開き、前面の"
                         + "ウィンドウに新規タブを追加します。"
                         + "タブで開くには ~/.config/kitty/kitty.conf に次の 2 行を追加し、"
                         + "Kitty を再起動してください（listen_on はリロードでは反映されません）:"
                         + "「allow_remote_control yes」と「listen_on unix:/tmp/moost-kitty.sock」"
                         + "（未設定でも新しいウィンドウで開きます。案内は初回のみ表示）。")
                    note("Zed での復帰",
                         "Zed を復帰先に選んだ場合、Moost は Zed でプロジェクトの"
                         + "ワークスペースを開き、復帰コマンドをクリップボードにコピーします。"
                         + "Zed 側で ⌃`（Control+バッククォート）を押して統合ターミナルを開き、"
                         + "⌘V でペーストして実行してください（コマンドは自動実行されません）。"
                         + "Zed は外部からターミナルへコマンドを渡す CLI / AppleScript を"
                         + "持たないため、これが現在の自動化工線の上限です"
                         + "（zed-industries/zed Discussion #57026 で機能依頼が進行中）。"
                         + "Zed.app が見つからない場合はトーストでお知らせするので、"
                         + "Zed をインストールするか他の復帰先へ切り替えてください。")
                    note("Herdr での復帰",
                         "Herdr（herdr.dev: herdr-core がターミナルを実行し、Herdr.app が"
                         + "表示する構成）を復帰先に選んだ場合、Moost は現在のスペースの"
                         + "新規タブとして復帰ターミナルを開きます（タブ名 moost:resume。"
                         + "前面のタブは切り替わりません）。"
                         + "Herdr.app が未起動の場合は Moost が起動を代行し、起動を待ってから"
                         + "タブを開きます。Herdr.app が見つからない場合はトーストで"
                         + "「Herdr.app が見つかりません」とお知らせするので、Herdr を"
                         + "インストールするか他の復帰先へ切り替えてください。")
                    note("セッションの保持期間",
                         "セッションは Claude Code が cleanupPeriodDays（デフォルト 30 日）に"
                         + "基づいて保持します。メモを登録していても、期限切れのセッションには"
                         + "復帰できない場合があります。")
                    note("Claude 要約について",
                         "要約は claude -p（モデル: Haiku）で実行され、実行のたびに利用枠を消費します。"
                         + "「直近」はローカルで抜粋するため高速・低コスト、"
                         + "「全体」はセッション全体を読むため時間と枠を多く消費します。"
                         + "要約ボタンはセッション詳細画面にあります（native 版対応済み）。")
                    note("一覧の更新タイミング",
                         "直近セッション一覧は、アプリを開いたとき・タブを切り替えたとき・"
                         + "フォームから戻ったときに更新されます。手動リロードはなく、"
                         + "開きっぱなしの間は更新されません。")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
    }

    private func note(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
            Text(body)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
    }
}
