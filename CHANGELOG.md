# Changelog

形式は [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/) に、
バージョニングは [Semantic Versioning](https://semver.org/lang/ja/) に従う。

見出しは**プラットフォーム別**（`## macOS <semver> - YYYY-MM-DD` / `## Windows <semver> - YYYY-MM-DD`）。
バージョンはプラットフォームごとに独立した系列で、リリース時に `Unreleased` を
`<semver> - YYYY-MM-DD` に確定する（[release.md](RELEASE.md) 1.1.2）。

## Windows Unreleased

### Added

- Windows native 版（フェーズ D）の実装を進行中（C#/.NET 10 + WPF・コード共有なし・ADR-006）。
  進捗は EPIC #110 を参照。

## macOS 2.5.1 - 2026-11-29

### Added

- 設定画面のバージョン欄に**「更新を確認」ボタン**を追加（Issue #140）。再チェック間隔を
  待たず即実行し、結果をその場で表示する — 「最新です」／通信失敗時は
  「更新チェックに失敗しました」／**新版あり時はその場で UpdateButtonView の full flow
  （確認ピル → brew 実行 → 再起動）**。フッターの更新ボタン（Issue #12 移植）と
  同じコンポーネントを再利用し、モーダルは出さない（design.md 7章【5】）。
  UpdateChecker に upToDate / available / failed を区別する `checkOutcome` を追加
  （既存 `check()` はマッパーとして契約不変）。

### Fixed

- **メモ行をクリックしても編集画面へ遷移しなかった**のを修正（Issue #141）。
  Dart 版はメモ行タップ → EditMemoScreen（root_screen.dart の onTapMemo）だったが、
  Swift ポートで MemoRow のタップハンドラが欠落していた（AppModel.openEditMemo は
  実装済みだが UI からの経路が無い状態）。行内の復帰/コピー/削除ボタンは従来どおり。

## macOS 2.5.0 - 2026-11-23

### Added

- MCP 自動登録の対象に **Hermes** と **Zed** を追加（#132）。設定画面の MCP 連携に
  「Hermes」「Zed」のワンクリック登録/解除行が増える。Hermes は
  `~/.hermes/config.yaml` の `mcp_servers.moost` を、Zed は
  `~/.config/zed/settings.json` の `context_servers.moost` を、既存の他サーバー定義・
  設定キーを保持したまま行単位／キー単位でマージする。Zed の settings.json は
  JSONC（コメント可）だが、登録時の再シリアライズでコメントは保持されない
  （既存のコメント行は失われる。設定キー・値自体は保持される）。
- **Zed 復帰先対応**: 復帰先ターミナルに Zed（zed.dev）を選択できるように
  した（Issue #131）。設定の「復帰先ターミナル」に Zed を追加し、復帰は
  Zed CLI（`/Applications/Zed.app/Contents/MacOS/cli` など）でプロジェクトの
  ワークスペースウィンドウを開いたうえで、復帰コマンドをクリップボードへ
  コピーし、トーストで「Zed で ⌃` を押してターミナルを開き ⌘V でペーストして
  実行」と案内する。**コマンドの自動実行は行わない** — Zed には外部から
  統合ターミナルへコマンドを渡す CLI / AppleScript 辞書 / ソケット API が
  無く（zed-industries/zed Discussion #57026 で機能依頼が進行中）、キー注入は
  Accessibility 権限が必要で脆いため、Issue の候補 (a) 相当が現状の上限。
  Zed.app が見つからない場合はトーストでお知らせする。
- **Herdr 復帰先対応**: 復帰先ターミナルに Herdr（herdr.dev）を選択できるように
  した（Issue #130）。設定の「復帰先ターミナル」に Herdr を追加し、復帰は
  `herdr-app do tab.new`（focus なし）で現在のスペースの新規タブとして
  復帰ターミナルを開く（ユーザーの前面タブは切り替えない）。Herdr.app が
  未起動の場合は Moost が `open -a Herdr` で起動を代行し、起動を待ってから
  再試行する（最大 8 秒、応答が進まない場合は早めに諦める）。ターミナル名は `moost:resume`。
  herdr-app は `/Applications/Herdr.app/Contents/MacOS/Herdr` →
  `~/.local/bin/herdr-app` → PATH の順で探す（`.app` 直バイナリが CLI として
  動くことを実機検証済み・2026-11-19）。

## macOS 2.4.0 - 2026-10-23

### Added

- **Hermes エージェント対応（Nous Research の自律エージェント・v0.22.3）**:
  直近セッション一覧・メモ登録・復帰・要約の対象に 4 番目のエージェントとして追加。
  セッションは `~/.hermes/state.db`（SQLite・WAL）から**読み取り専用**で読み取る
  （書き込みは一切しない。`~/.hermes/sessions/` は v0.22.3 では未使用で空）。
  - 一覧は CLI 起点（`source IN ('local','oneshot')`）かつメッセージありのものだけ
    （gateway / acp 起点は除外。起動スタブも除外）。自動タイトル・作業ディレクトリを表示
  - 復帰は `hermes chat --resume <id>`、新規は `hermes chat`（復帰時は記録済みの
    作業ディレクトリへ cd してから起動。`hermes` 側の cwd 自動復帰と二重だが無害）
  - Hermes はヘッドレス要約コマンドを持たないため、要約は state.db からの
    会話抜粋をそのまま表示する（pi と同じ方針・API 消費ゼロ）
- **一覧・バッジの表示**: Hermes セッションには紫色のバッジ（表示名 Hermes）。
  プロジェクトタブの新規セッションアイコンにも Hermes を追加。
  空一覧ヒント・MCP ツール説明も 4 エージェントに更新

## macOS 2.3.1 - 2026-10-21

### Fixed

- **Kitty のタブ復帰が効かなかった問題を修正**: kitty.conf 由来の `listen_on` は
  実際のソケットに PID が付与される（`unix:/tmp/moost-kitty.sock` →
  `/tmp/moost-kitty.sock-<pid>`。CLI の `--listen-on` では付与されない）。
  固定パスだけに接続していたため、kitty.conf に 2 行を設定してもタブが開けなかった。
  画面の kitty ウィンドウのオーナー PID からソケット候補を構築し、
  前面のインスタンスから順に試すように変更（CGWindowList + `kitten @ ... ls` で生存確認）。
  複数インスタンスでも「今開いている」ウィンドウへタブを開く。
- **Kitty の設定案内文言を更新**: タブで開くには kitty.conf への 2 行に加えて
  Kitty の再起動が必要（`listen_on` はリロードでは反映されません）ことを明記

## macOS 2.3.0 - 2026-10-21

### Added

- **設定に「Kitty」を追加（タブ対応）**: 復帰先ターミナルに Kitty を追加。
  Kitty は AppleScript 非対応のためリモコン経路（`kitten @ launch --type=tab`）で
  フォーカス中のウィンドウに新規タブを開く。タブにするには
  `~/.config/kitty/kitty.conf` に「`allow_remote_control yes`」と
  「`listen_on unix:/tmp/moost-kitty.sock`」の 2 行が必要（既定は OFF）。
  未設定・Kitty 未起動時は `/usr/bin/open -n -a kitty` で新しいウィンドウとして
  開き、設定案内のトーストを初回のみ表示する

## macOS 2.2.1 - 2026-10-14

### Fixed

- **コピーボタンのアイコンサイズを 2.1.0 以前と同じに戻した**: 2.2.0 でアイコンに
  明示的に 18pt フォント + 8pt 余白フレームを適用したため、隣のアイコン
  （ターミナル / ゴミ箱）より大きく・間隔も広がって統一感が崩れていた。
  旧実装と同じ「フォント指定なし（既定サイズ）」に戻し、円弧は overlay で描画
  （レイアウトサイズに影響しない）ように変更。フッターの「復帰コマンドをコピー」
  も Label 構成に戻し、他ボタンと同じ見た目になった

## macOS 2.2.0 - 2026-10-14

### Added

- **コピー成功アニメーション（Flutter 版 `CopyIconButton` の移植）**: コピーすると
  アイコンの円周を緑の線が時計回りに一周（250ms）→ 緑のチェックマーク（400ms）→
  元のアイコンに戻る。スナックバー/トーストは出さない（Flutter と同じ）。
  OS の「視差効果を減らす」有効時や設定 OFF 時はスイープを省略して即チェック
  （`CopyFeedbackTiming` の既定値と同一）。セッション一覧 / メモ一覧 / セッション
  詳細・要約フッター / セッション ID / 更新失敗ピルのエラーコピーに適用
- **設定に「コピー成功アニメーション」トグル**: ON/OFF（設定キー `copyAnimation`、
  既定 ON）を設定画面に追加。設定ファイル `~/.moost/v2/settings.json` に保存
- **セッション詳細メタ情報のセッション ID コピーボタン**: セッション ID の横に
  コピーボタンを新設（Dart 版は compact な CopyIconButton、design.md 6.1「コピー付き」）

### Changed

- **コピー成功時のトーストを廃止**: `復帰コマンドをコピーしました` トーストを
  削除し、フィードバックはボタン自体のアニメーションに一本化（Flutter と同じ）

## macOS 2.1.0 - 2026-10-14

### Added

- **フッターの更新ボタン（Flutter 版 Issue #12 の完全移植）**: 新しいバージョンが
  公開されるとフッターに「アップデート」ボタンが現れ、確認（アップデートしますか?）
  → はい: `brew update && brew upgrade --cask moost` を実行 → 再起動、
  いいえ: コマンドコピー確認 → コピー（3 秒で元に戻る）の遷移を再現。
  更新チェックは `docs/app-update-check-methods.md` 方式 7（リダイレクト、レート
  制限なし・失敗時は沈黙）。起動時 + ポップオーバー表示時にチェック（5 分間隔）
- **インストール破損の検知と修復（Issue #58）**: 中断された brew アップグレード
  （`*.upgrading` 残骸 / 実行ファイル欠落）を検知すると、フッターが「修復」に
  変わり `brew reinstall --cask moost` を案内・実行（失敗時は壊れたアプリを
  削除して再試行）。brew 管理下（Caskroom にレコードあり）のときだけ対象

### Changed

- **設定画面の更新チェック（2.0.2 の簡易実装）をフッターの更新ボタンに統合**:
  設定画面はバージョン表示のみになり、更新の確認・実行はフッターに一本化
  （手動導入はリリースページを開く、brew 管理下は brew 更新を案内）
- **更新チェックの方式を GitHub Releases API → リダイレクト方式に変更**
  （docs/app-update-check-methods.md 方式 7。レート制限の考慮・キャッシュが不要）

## macOS 2.0.2 - 2026-10-13

### Added

- **設定画面に更新チェック**: GitHub Releases API（/releases/latest）を参照し、
  新しいバージョンが公開されていれば「リリースページを開く」/「brew コマンドを
  コピー」ボタンを表示。最新なら「最新版です」、取得失敗なら理由と再確認ボタン
  （Flutter 版 Issue #12 の native 移植、移行計画 5.2）

## macOS 2.0.1 - 2026-10-13

### Fixed

- **macOS native 版でコピー&ペーストが効かない問題**: トレイ常駐のため
  mainMenu を設定しておらず、Cmd+C / Cmd+V / Cmd+X / Cmd+A などがメニュー
  キー等価として解決されなかった。アプリメニュー + 編集メニュー
  （取り消し / やり直し / カット / コピー / ペースト / スタイルを合わせて
  ペースト / 削除 / すべてを選択）を `MainMenuBuilder` で構築し
  `NSApp.mainMenu` に設定（ユーザー報告 2026-10-05）

## macOS 2.0.0 - 2026-10-04

macOS 向け **native（Swift/AppKit）版** の正式リリース（Flutter 版から移行・ADR-005）。
タグ規約を **`v<semver>-<platform>`** に変更（本リリース = `v2.0.0-macos`。
Linux / Windows はフェーズ D で `v2.0.0-linux` / `v2.0.0-windows` として追加予定）。

### Added

- **macOS native 版**（SwiftPM / AppKit・`apps/macos`）: トレイ常駐アプリとして
  一覧 3 タブ（直近セッション / メモ一覧 / プロジェクト）・メモ登録・編集・
  セッション詳細・要約・設定・注意の 8 画面
- **セッション要約**: Claude（haiku 固定）/ Codex / pi の **3 経路**・直近 NB（1〜20）/
  全体の 2 範囲・バックグラウンド実行 + メモリキャッシュ・`[Moost要約]` マーカー排除
- **MCP 連携**: アプリ内蔵 `moost mcp`（JSON-RPC 2.0 over stdio・自前実装）と
  設定画面からの Claude Code / Codex CLI / Claude Desktop への登録
- **メモ登録 ⇄ 要約 ⇄ 詳細の相互遷移**: 要約画面（SummaryScreen）新設・
  フッターボタン統一（メモ登録 / 要約 / 詳細）・`detailReturnTo` で下書き保持
- **プロジェクトタブ**: モノレポ・複数プロジェクトのセッションを切り分けて表示
- **一覧行のワンクリック再開**・メモ削除ボタン・セッション詳細の常時表示（トグル廃止）
- **pi モデル 404 対策**: 設定の `piProvider` / `piModel` + `PiModelProbe` による自動検出
- **データ移行**: `~/.moost/v1` → `~/.moost/v2`（`DataMigration`・memos.json /
  settings.json の形式は v1 と同一のまま）

### Fixed

- **iTerm2 復帰の -2741 でターミナルが起動しない問題**（AppleScript アプリ名 "iTerm"）
- **iTerm2 で 2 窓が開く問題**（復元タブ再利用方式・フロント化タイミング）
- **メモ・プロジェクト CRUD のラグ**・起動時の暗転・ピッカーが moost の背面に
  回る問題・一覧行の重複表示
- **Issue #68: pi セッションの再開・新規作成でモデル 404 になる問題**:
  pi は起動時に現在の既定 model/provider を使うため、セッションが使っていた
  ローカルモデルがサーバーで配信されていないと再開・新規作成とも最初の
  やり取りで 404 になるのを、以下で回避。
  - 設定画面から pi の provider / model を指定して `pi --provider <p> --model <m>`
    で起動（設定はアプリ再起動後に反映）
  - **未設定時は自動検出**: `~/.pi/agent/models.json` の各 provider に
    `/v1/models` を問い合わせ、実際にサーバーが配信しているモデルを
    1 組選んで渡す（PiModelProbe）。配信なし・接続不可なら設定なし起動に
    戻る

### Removed

- **Flutter 版のビルド・配布**（`apps/desktop` / `apps/mcp_server` / Linux `.deb`）: リリース
  ワークフローは Swift 版（macOS）のみに変更（Linux / Windows はフェーズ D で native 版）

## macOS 1.11.0 - 2026-09-03

### Added (Linux / Ubuntu)

- **Linux (Ubuntu 24.04) 対応**: Flutter Linux デスクトップビルドを追加し、
  `.deb` パッケージ（`scripts/linux/package_deb.sh`）をリリースに自動添付するように
  （Q1）。`.deb` は `/opt/moost/` に展開し、ランチャーのデスクトップエントリと
  `moost` コマンドのシンボリックリンクを用意
- **トレイ常駐**: AppIndicator 経由。Ubuntu 標準の GNOME では既定で有効。
  拡張がない環境では通常ウィンドウとして動作するフォールバックを実装（Q4）
- **復帰先ターミナル**: 設定に `gnome-terminal` を追加。Linux では
  gnome-terminal（無ければ `x-terminal-emulator`）を bash ログインシェルで起動し
  復帰コマンドを実行（Q3）。macOS 専用ターミナル値（Terminal.app / iTerm2）が
  設定に残っていても gnome-terminal へ正規化
- **PATH 自動検出の Linux 対応**: `claude`/`codex` のパス解決を macOS の
  zsh に加えて Linux では bash（`-ic`）で行うように
- **更新通知の Linux 対応**: brew のない環境ではリリースページを開く手動導線に。
  `xdg-open` を利用。InstallHealthChecker（macOS cask 固有）は Linux では
  無効
- **MCP 連携の Linux 対応**: Claude Desktop 設定パスを Linux では
  `~/.config/Claude/claude_desktop_config.json` に。同梱 moost-mcp バイナリの
  配置先も Linux バンドルに合わせて解決
- **Linux の日本語表示修正**: Flutter Linux エンジンは既定フォント族から CJK へ
  fallback せず豆腐（□）化するため、ThemeData の fontFamilyFallback に
  Noto Sans CJK JP / Yu Gothic / Hiragino 等を明示指定（macOS は上書きなし）
- **Linux のトレイ体験改善**: (1) ダークパネルで見えるよう白版アイコン
  （tray_icon_white.png）を Linux で使用、(2) blur での自動非表示を Linux では
  やめ、メニュー経由の「開く」でウィンドウが一瞬で隠れる問題を解消
  - 起動時はトレイだけ・ウィンドウ非表示（runner の first_frame 自動表示を
    no-op 化。自動表示が起動時に出る真因だった）
  - 表示位置は**トレイアイコンの直下**（Linux は setPosition 非対応のため
    setBounds でカーソル直下に配置）
- **Linux のトレイクリック動作を「標準の 2 アクション起動」に整理**: 
  シングルクリック=メニュー表示、メニューの「Open Moost」で開く（既定）。
  小細工（XRecord/XTest 合成・ESC 自動クローズ）は設定
  `trayClickMode`（Linux のみ設定画面で選択）で有効化できる選択肢に:
  - なし（既定）: シングルクリックはメニューのみ（AboutToShow で
    ウィンドウを勝手に開かない）。メニューの「Open Moost」で開く
  - A(fakeDouble): XRecord でトレイ領域の 1 クリックを検知し XTest で
    2 発目を合成して「ダブル扱い」に → メニューなしで直接開く
  - B(closeMenu): 開いた直後にメニューへ ESC を送って自動クローズ
  - ビルド依存に libxtst-dev を追加（release.yml も追記）
- **NVIDIA EGL/GLX 環境での Flutter 描画クラッシュ対策**: ランナー
  （main.cc）で Flutter engine をソフトウェアレンダリング
  （`FLUTTER_ENGINE_SWITCHES=--enable-software-rendering`）に設定。
  一部の NVIDIA ドライバでウィンドウ表示時の描画スレッドが
  libnvidia-*core.so 内で SIGSEGV する問題を回避（環境変数があれば尊重）
- **pi エージェント対応**: pi（この coding agent）のセッション
  （`~/.pi/agent/sessions/**/*.jsonl`）を直近一覧・メモ・復帰の対象に追加。
  復帰は `pi --session <id>`、要約はローカル抽出（API 消費なし）。
  MCP サーバー側も pi を追加

## macOS 1.10.0 - 2026-08-15

### Added

- 中断された brew アップグレードでインストールが壊れた状態（Caskroom に
  `*.upgrading` の中間ディレクトリが残り `/Applications/Moost.app` が
  空になる等）を起動時に検知し、フッターのアップデートボタンと同じ場所に
  「修復」ボタンを表示するように（#58）。`brew reinstall --cask moost`
  を実行し、空になったアプリが邪魔で失敗する場合は取り除いて自動的に
  再試行する
- アップデート/修復の失敗時、エラーメッセージをクリップボードへ
  コピーできるボタンを追加（#58）

### Fixed

- `claude`/`codex` の PATH 自動検出が、`.zshrc` 経由で PATH を追加する
  環境（nvm/pyenv/asdf 等）では最小 PATH のアプリ起動時に見つからないこと
  があった問題を修正（#53）。ログインシェル解決を `zsh -lc` から
  `zsh -lic`（対話シェル）に変更し、`.zshrc` まで読み込むようにした。
  あわせて、対話シェル化によって `.zshrc` 自体の出力が標準出力に混ざる
  ケースに備え、実行結果は標準出力の最終行のみを採用するようにした

## macOS 1.9.1 - 2026-08-15

### Fixed

- Moost 自身のプロセスが Claude Code 由来の環境変数
  （`CLAUDE_CODE_CHILD_SESSION` 等）を保持していると、要約用の `claude -p`
  や、復帰・新規セッション開始でターミナルへ渡すコマンドにそのまま
  引き継がれ、開始したセッションが「子セッション」と誤認識されて
  transcript が保存されなくなることがあった問題を修正（#52）。除去対象は
  `CLAUDE_` プレフィックスの変数を広く判定する方式にし、固定リストに
  ない新しい変数（例: `CLAUDE_PID`）にも追従できるようにした

## macOS 1.9.0 - 2026-08-15

### Added

- 設定画面から MCP 連携をワンクリックで登録・解除できるように（#45）:
  Claude Code / Codex CLI は `mcp add`/`mcp remove` を内部的に実行、
  Claude Desktop は `claude_desktop_config.json` の `mcpServers` を安全に
  マージ更新する。連携済みの相手は行ごとに「連携済み」表示＋解除ボタンに
  切り替わり、誤って再登録することもない。連携状態の確認は外部プロセス
  起動を伴い遅いため、設定画面本体の表示とは切り離して非同期に反映する。
  同梱バイナリ（`moost-mcp`）を Moost.app に追加し、Homebrew cask からも
  `moost-mcp` として直接呼べるようにした
- （開発者向け）設定画面のデバッグ欄に、`moost-mcp` バイナリ自体の
  自己診断（`initialize` ハンドシェイクの疎通確認）を追加

## macOS 1.8.0 - 2026-07-27

### Added

- MCP サーバー対応（読み取り専用）（#43）: Claude Desktop / Claude Code 等の
  MCP ホストから、直近セッション・メモ・登録プロジェクトを読み取れる新パッケージ
  `apps/mcp_server` を追加。誤書き換えリスクを避けるため v1 は読み取り専用の
  4 ツール（`list_recent_sessions` / `list_memos` / `list_registered_projects` /
  `get_resume_command`）のみ。`packages/core` の既存ロジックをそのまま再利用

## macOS 1.7.1 - 2026-07-23

### Fixed

- 直近セッション一覧・メモ一覧・プロジェクト一覧の3タブとも、素の一覧だと
  スクロール可能なことが見た目で分からなかったため、常時表示のスクロール
  バーを追加した

## macOS 1.7.0 - 2026-07-23

### Added

- 登録プロジェクト機能（#28）: セッション履歴が1件もないディレクトリでも、
  明示的に登録しておけば新規セッションをワンクリックで開始できる。
  「プロジェクト」タブの一覧上部の「登録」ボタンから OS のフォルダ選択
  ダイアログでディレクトリを選ぶ。各行にエージェント（Claude Code / Codex）
  ごとの起動ボタンを並べ、エージェントは登録時ではなく起動時に選ぶ（ADR-004）。
  エージェント別の起動アイコンは各社公式サイトの配色（Claude: `#D97757`、
  Codex: `#6867AA`）で色分け（商標ロゴは無提携の第三者アプリでは
  使用できないため）。削除（登録解除）はメモと同じインライン確認 UI
- プロジェクトタブの一覧上部に、登録の意味を説明するキャプションを追加

### Changed

- フォルダ選択ダイアログを osascript 経由から `file_selector` パッケージに
  切り替え。macOS では `NSOpenPanel` をポップオーバー自身のウィンドウへ
  シート表示するため、ダイアログ表示中にポップオーバーがフォーカスを失って
  隠れることがなくなった

### Fixed

- フォルダ選択ダイアログを開いている間に別アプリを操作すると、ポップオーバーが
  隠れてしまい、かつネイティブ側のダイアログの状態が壊れて次回以降ダイアログが
  開かなくなる（システムのビープ音のみが鳴る）不具合を修正。ダイアログ表示中は
  ポップオーバーを隠す全ての経路（フォーカス喪失・トレイアイコンのトグル・
  ウィンドウを閉じる操作）で自動非表示を止めるようにした

## macOS 1.6.1 - 2026-07-20

### Added

- MIT ライセンスを追加（`LICENSE`、README にリンク）

## macOS 1.6.0 - 2026-07-20

### Added

- 設定画面の見出し直下にアプリバージョンを常時表示（アップデートが実際に
  反映されたか一目で分かるように）

### Changed

- フッターの更新ボタンを、コマンドをコピーするだけの UI から実際に更新できる
  フローに変更。ボタン自体が丸い確認ピル（「アップデートしますか? はい/いいえ」）に
  変化し、「はい」で brew 導入時は `brew update && brew upgrade --cask moost` を
  アプリが実際に実行（進捗は不確定インジケーター。brew の CLI 出力に数値の進捗が
  ないため）→ 完了で「再起動」ボタンを表示し、手動クリックで新版を起動する
  （自動再起動はしない）。手動導入の場合はこれまでどおりリリースページを開くのみ。
  「いいえ」を選ぶと、自動実行の代わりにコマンドをコピーするか尋ねる導線があり、
  コピー後は同じピルの中で「コピーしました」を表示してから自動で最初に戻る
  （表示時間はデバッグビルドで ms 単位に調整可能）
- フッターの終了ボタンを設定画面へ移動（更新ボタンの確認 UI と幅を取り合わないように）
- リリースノートのインストール手順を簡略化。Homebrew 利用者は `brew upgrade --cask moost`
  の1行、非利用者は dmg をダウンロードして `open` するだけ（あとは通常どおり
  Applications へドラッグ）。`hdiutil`/`cp -R` での直接上書きは廃止

## macOS 1.5.0 - 2026-07-20

### Added

- 設定に「コピー成功アニメーション」の ON/OFF を追加（`settings.json` に永続化）

### Changed

- コピー操作（復帰コマンド・セッション ID・更新コマンド）の成功表示を、
  スナックバーのメッセージから「円周を緑の線が一周 → アイコンが緑のチェックマークに変わる」方式へ変更
- コピー操作のフィードバック表示中（スイープ・チェック保持中）は連打で
  再トリガーされないようボタンを一時的に無効化

### Fixed

- 上記の連打対策で `onPressed: null` を使っていたため、フィードバック表示中に
  アイコンを叩くとタップが親の行（ListTile）へ素通りしてメモ登録/編集画面へ
  誤遷移していた。ハンドラは常に渡し、busy 判定は内部で行うよう修正

## macOS 1.4.0 - 2026-07-20

### Added

- アプリ内更新通知（#12）: 新しいバージョンがあるとフッターに「vX.Y.Z が利用可能」を表示。
  brew 導入なら更新コマンドをコピー、手動導入ならリリースページを開く。
  チェックは GitHub の `releases/latest` リダイレクト方式（レート制限なし・失敗時は沈黙）

## macOS 1.3.0 - 2026-07-19

### Added

- Homebrew tap（`rami2076/tap`）で配信。release.yml がリリース時に cask を自動 bump（#11）

### Fixed

- マルチディスプレイ: 拡張ディスプレイのトレイアイコンをクリックしても主ディスプレイ側に
  ポップオーバーが開いていた。クリック位置のあるディスプレイのメニューバー直下に開くよう修正（#16）

## macOS 1.2.0 - 2026-07-16

### Added

- apps/desktop: セッション一覧・メモ一覧の各行に最終利用/更新日時を表示（サブタイトル行の右端）
- apps/desktop: メモ一覧の各行にゴミ箱アイコンを追加。押した行だけが確認表示
  （「〈タイトル〉を削除しますか？」+ キャンセル / 削除）に置き換わり、その場で削除できる

## macOS 1.1.0 - 2026-07-16

### Added

- Codex CLI 対応（AgentAdapter の第 2 実装）
  - packages/core: CodexAdapter（`~/.codex/history.jsonl` 集約 + rollout JSONL の
    `session_meta.cwd` でプロジェクトパス補完、`codex resume` 復帰、
    `codex exec --ephemeral` 要約（直近抜粋 / `exec resume` 全体の 2 モード））
  - packages/core: AdapterRegistry（複数エージェントの直近セッションを時系列マージ、
    agentId による adapter ルーティング）
  - apps/desktop: 統合リスト + エージェントバッジ（セッション / メモの両タブ）、
    セッション詳細にエージェント行、要約ボタンをエージェント名表示に

## macOS 1.0.0 - 2026-07-16

Dart/Flutter 版の初回リリース（Swift 版 claude-session-memo 1.0.4 の後継）。

### Added

- packages/core: フェーズ 1 の初期実装
  - 直近セッション一覧の取得（history.jsonl 集約 + ai-title 末尾走査）
  - メモ CRUD（`~/.moost/v1/memos.json`、アトミック書き込み・破損時退避）
  - 復帰コマンドの組み立て（シェルエスケープ込み）
  - セッション要約（`claude -p`、直近 N ラリー抜粋 / 全体 fork の 2 モード）
  - SummaryCache（メモリのみ）/ TerminalLauncher（osascript）
  - CLI サンプル（一覧表示・メモ登録・復帰コマンド出力）
- apps/desktop: フェーズ 2 の macOS デスクトップ UI
  - 一覧（直近セッション / メモの 2 タブ、自動再読込）
  - メモ登録・編集フォーム（タイトル初期値 = セッションタイトル、インライン削除確認）
  - セッション詳細 + 要約実行（範囲切替・ラリー数ステッパー・キャッシュ）
  - 設定（ターミナル種別・表示件数・claude パス）/ 注意画面 / フッター
  - ターミナル起動（Terminal.app / iTerm2）
  - システムトレイ常駐（tray_manager + window_manager、LSUIElement で Dock 非表示）
  - i18n（日英、gen_l10n）

### Changed

- macOS の App Sandbox を無効化（`~/.claude/` 読み取りと claude サブプロセス起動に必須）
