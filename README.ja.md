**言語 / Language:** [简体中文](README.zh.md) · [English](README.md) · [日本語](README.ja.md)

**リリース:** [最新](https://github.com/SashaMC-Minecraft/PixelShooter/releases/latest) · [v2.2](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.2) · [v2.1](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.1) · [v2.0](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.0) · [v1.0](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v1.0) · [⚡ ワンクリックインストール](#one-click-setup)

![PixelShooterIcon](icon.png)
# PixelShooter

依存関係ゼロの Java ピクセルシューティングゲーム：ソースは単一ファイル、チップチューンの効果音は実行時に合成、外部アセットは一切なし。Windows / macOS / Linux 向けのワンクリックインストーラーですぐに遊べます。

## ゲーム内容

小さな宇宙船を操縦し、画面上部から押し寄せる敵機を撃退します。長く生き残るほどスコアが伸びます。

- **5 種類の敵**：グリント（蛇行降下）、ダート（高速漂流）、タンク（HP3）、ガンナー（下方射撃）、そして 30 秒ごとに出現し 3 方向弾幕を放つ **BOSS**（画面下部に HP バーを表示）
- **5 種類のアイテム**：敵を撃破すると確率でドロップ
  | アイコン | 効果 |
  | --- | --- |
  | W（黄） | 武器レベルアップ：単発 → 連射 → 3 方向散射 |
  | R（青） | 8 秒間連射速度アップ |
  | S（緑） | 10 秒間シールド、衝突と弾に無敵 |
  | B（橙） | 画面全体の爆弾、敵と敵弾を一掃 |
  | +（ピンク） | ライフ +1（最大 5） |
- **コンボシステム**：連続キルでスコア倍率が上昇、最大 x4
- **レベル進行**：スコアが高いほど出現速度と敵強度が上昇、BOSS の HP もレベル連動
- **ハイスコア保存**：`~/.pixelshooter_hi.txt` に自動保存（Windows ではユーザーディレクトリの同名ファイル）

## 操作方法

| キー | 動作 |
| --- | --- |
| ← / → または A / D | 左右移動 |
| スペース | 射撃 / ゲーム開始 |
| P または ESC | 一時停止 / 再開 |
| R | リスタート（プレイ中・停止中・ゲームオーバー後いつでも） |
| M | 効果音 ON / OFF |

<a id="one-click-setup"></a>

## ⚡ ワンクリックインストール（Setup プログラム）

プラットフォームやファイル選びはお任せください。お使いの OS に合わせたコマンドを実行すると、**システムを自動判定し、latest.yml 索引から最新版をダウンロードしてインストールします**：

| システム | コマンド |
| --- | --- |
| Windows 10/11 | [setup.bat](https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.bat) をダウンロードしてダブルクリック、または PowerShell で `iwr https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.bat -OutFile setup.bat; .\setup.bat` |
| Linux / macOS | `curl -fsSL https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.sh \| bash` |

スクリプトはリポジトリ直下の [latest.yml](latest.yml) をダウンロード索引として読み込みます。ネイティブパッケージがない環境（Intel Mac など）では自動的に共通 JAR にフォールバックします。

手動ダウンロードは次のセクションを参照してください。

## ダウンロードとインストール

[Releases ページ](https://github.com/SashaMC-Minecraft/PixelShooter/releases/latest) でプラットフォームに合ったファイルをダウンロードしてください。すべてのインストーラーに Java ランタイム同梱のため、**Java の別途インストールは不要**です。

| プラットフォーム | ファイル | インストール方法 |
| --- | --- | --- |
| Windows 10/11 (x64) | `PixelShooter-Windows-PatchEXE.zip` | 解凍後 `PixelShooter\PixelShooter.exe` を実行 |
| macOS (Apple Silicon M シリーズ) | `PixelShooter-macOS-AppleSilicon-v2.0.zip` | 解凍後 `PixelShooter.app` をアプリケーションにドロップ |
| macOS (Intel) | 現在なし | ビルド環境の制約により当面提供なし |
| Linux (Debian / Ubuntu / Deepin) | `pixelshooter_2.0_amd64.deb` | `sudo apt install ./pixelshooter_2.0_amd64.deb` |
| Linux (Fedora / RHEL / openSUSE) | `pixelshooter-2.0-1.x86_64.rpm` | `sudo dnf install ./pixelshooter-2.0-1.x86_64.rpm` |
| Java 11+ がインストール済みなら任意の OS | `PixelShooter-universal.jar` | `java -jar PixelShooter-universal.jar` |

### 初回起動時の警告について

- **macOS**：Apple の公証未取得のため、初回起動時に「開発元を検証できません」と表示されます。**アプリアイコンを右クリック（または二本指クリック）→「開く」**で確認してください。「システム設定 → プライバシーとセキュリティ」の「そのまま開く」でも可能です。
- **Windows**：コード署名証明書未取得のため、SmartScreen にブロックされたら「詳細情報 → 続行（そのまま実行）」をクリックしてください。

### システム要件

- グラフィカルデスクトップ環境（Windows / macOS / Linux X11 または XWayland）。純粋なコマンドライン環境ではウィンドウを表示できません
- サウンドカードがない、または音声デバイスが使用中の場合は、自動的にミュートして動作を継続します

## ソースから実行

JDK 11 以上のみ必要です（JDK 25 で開発・検証）：

```bash
git clone https://github.com/SashaMC-Minecraft/PixelShooter.git
cd PixelShooter
javac -encoding UTF-8 -d out src/PixelShooter.java
java -cp out PixelShooter
```

ゲーム全体は `src/PixelShooter.java` の 1 ファイルです。閲覧・改造歓迎です。

## インストーラーを自作する

JDK 16+ 同梱の `jpackage` を使います。例：

```bash
jar --create --file pkg/PixelShooter.jar --main-class PixelShooter -C out .
jpackage --type app-image --name PixelShooter --app-version 2.0 \
  --input pkg --main-jar PixelShooter.jar --main-class PixelShooter --dest dist
```

`--type` を `msi`（WiX ツールセットが必要）、`deb`、`rpm`、`dmg`（macOS のみ）に変えると各プラットフォームのインストーラーが生成できます。

本リポジトリの [.github/workflows](.github/workflows) には自動化設定がすでに含まれています：Actions ページで **Build Linux Packages** または **Build macOS Packages** を手動実行すると、成果物が最新の Release に自動公開されます。

## よくある質問

- **ウィンドウがぼやける**：表示スケーリングが原因です。起動引数に `-Dsun.java2d.uiScale=1.0` を追加してください（インストーラーには既定で組み込み済み）
- **ハイスコアをリセットしたい**：ユーザーディレクトリの `.pixelshooter_hi.txt` を削除して再起動
- **R を押し続けると連続リスタートする？** しません。リスタートはキーを押した瞬間に 1 回だけ発動します

## ライセンス

[MIT](LICENSE) © 2026 SashaMC-Minecraft
