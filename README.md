# SuperHenkan

JIS 配列キーボードの「変換」「無変換」を Super 修飾キーにする AutoHotkey v2 スクリプトです。

あまり使用されないこれらのキーを、ホームポジションから手を離さずに操作をするためのショートカットに活用することを目的としています。

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/keymap-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/keymap-light.svg">
  <img alt="JIS キーマップ図。変換を押しながら I/J/K/L で矢印、U/O で Home/End、A/D でタブ切替。CapsLock は通常 Backspace、無変換を押しながらだと Delete。" src="docs/assets/keymap-light.svg">
</picture>
</p>

- **`変換` を押しながら**: カーソル移動とタブ操作
- **`無変換` を押しながら**: 後方削除
- **`CapsLock` だけ**: `Backspace`
- **`変換` / `無変換` の単押し**: 元のキーのまま（IME の切替に使っていても共存できます）

## 動作要件

- Windows 10 / 11
- JIS 106/109 配列キーボード（`変換`・`無変換` キーを持つもの）
- [AutoHotkey v2.0+](https://www.autohotkey.com/)

## 導入

### 1. AutoHotkey v2 をインストールする

[公式サイト](https://www.autohotkey.com/)から v2 のインストーラを入手し、既定の設定（全ユーザー向け・`C:\Program Files\AutoHotkey`）でインストールします。手順 3 の UI Access 版は、`Program Files` 以下にインストールした場合にだけ作られます。

### 2. スクリプトを配置して起動する

[Releases](https://github.com/Yuraraexe/SuperHenkan/releases) またはこのリポジトリの [`SuperHenkan.ahk`](SuperHenkan.ahk) をダウンロードし、`ドキュメント\AutoHotkey` など移動しない場所に置いてダブルクリックします。

終了するときは、タスクトレイの AutoHotkey アイコンを右クリックして **Exit** を選びます。

### 3. サインイン時に自動起動する（任意）

次の PowerShell を実行すると、スタートアップフォルダにショートカットを作成します。`$script` は配置した場所に合わせて書き換えてください。

```powershell
$script = "$([Environment]::GetFolderPath('MyDocuments'))\AutoHotkey\SuperHenkan.ahk"
$ahk = "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64_UIA.exe"

$link = Join-Path ([Environment]::GetFolderPath('Startup')) 'SuperHenkan.lnk'
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
$shortcut.TargetPath = $ahk
$shortcut.Arguments = "`"$script`""
$shortcut.Save()
```

`AutoHotkey64_UIA.exe` は [UI Access](https://www.autohotkey.com/docs/v2/Program.htm#Installer_uiAccess) 付きの実行ファイルです。管理者アカウントで使うと、スクリプト自体を管理者として実行しなくても、管理者権限で動くウィンドウ上でキー割り当てが使えます。不要であれば `AutoHotkey64.exe` に置き換えてください。

自動起動をやめるときは、`Win + R` で `shell:startup` を開き、`SuperHenkan.lnk` を削除します。

## キーマップ

状態は `(無変換, 変換)` の押下を 2 ビットで表したものです。

| 状態 | 押すキー | 動作 | 送出するキー |
| --- | --- | --- | --- |
| `00` 通常 | `CapsLock` | 前の 1 文字を削除 | `Backspace` |
| | `Ctrl + CapsLock` | 前の単語を削除 | `Ctrl + Backspace` |
| | `変換` / `無変換` の単押し | 元のキーのまま | `変換` / `無変換` |
| `01` `変換` を押しながら | `I` / `J` / `K` / `L` | カーソルを上 / 左 / 下 / 右へ移動 | `↑` / `←` / `↓` / `→` |
| | `U` / `O` | 行頭 / 行末へ移動 | `Home` / `End` |
| | `A` / `D` | 前 / 次のタブへ切替 | `Ctrl + Shift + Tab` / `Ctrl + Tab` |
| | `Shift + A` / `Shift + D` | タブを前 / 後ろへ移動 | `Ctrl + Shift + PgUp` / `Ctrl + Shift + PgDn` |
| `10` `無変換` を押しながら | `CapsLock` | 後ろの 1 文字を削除 | `Delete` |
| | `Ctrl + CapsLock` | 後ろの単語を削除 | `Ctrl + Delete` |
| `11` 両方を押しながら | — | 割り当てなし | — |

カーソル移動は `Shift` や `Ctrl` と組み合わせられます。たとえば `変換 + Shift + L` は 1 文字ずつの選択、`変換 + Ctrl + L` は単語単位の移動になります。

タブ操作は Google Chrome を主に想定しています。同じショートカットを採用するブラウザやエディタでも使えます。

## 状態遷移

```mermaid
stateDiagram-v2
    [*] --> S00
    S00: 00 通常
    S01: 01 移動・タブ
    S10: 10 削除
    S11: 11 割り当てなし

    S00 --> S01: 変換 Down
    S01 --> S00: 変換 Up
    S00 --> S10: 無変換 Down
    S10 --> S00: 無変換 Up
    S01 --> S11: 無変換 Down
    S11 --> S01: 無変換 Up
    S10 --> S11: 変換 Down
    S11 --> S10: 変換 Up
```

## 設計思想

- **既存の修飾キーと衝突しない**: `Alt` / `Ctrl` / `Win` のショートカットを上書きせず、独立した修飾キーを親指に追加します。
- **状態は 2 つに絞る**: 「`変換` は移動・タブ」「`無変換` は削除」とだけ覚えれば使えます。同時押しの `11` には、誤操作とキーボードの同時押し制限を避けるため何も割り当てません。
- **待ち時間を入れない**: 単押しかどうかは、押している間に他のキーを使ったかだけで決めます。長押し判定のタイムアウトはありません。
- **1 ファイルで完結する**: 挙動はすべて [`SuperHenkan.ahk`](SuperHenkan.ahk) にあります。レジストリやシステム設定は変更しません。

割り当ての理由、キーコードの選び方、意図的に含めない機能は [設計仕様](docs/design.md) にまとめています。

## 類似アプローチとの比較

| アプローチ | 仕組み | SuperHenkan との違い |
| --- | --- | --- |
| **SuperHenkan** | `変換` / `無変換` をホールド中だけ修飾キーにする | — |
| レジストリの Scancode Map | キーを別のキーへ 1 対 1 で置き換える | 常駐は不要。ホールド中だけ別の動作にする割り当てや単押しとの両立はできない |
| [PowerToys Keyboard Manager](https://learn.microsoft.com/windows/powertoys/keyboard-manager) | GUI でキーやショートカットを置き換える | 設定が手軽。ショートカットの起点は `Ctrl` / `Shift` / `Alt` / `Win` に限られ、`変換` / `無変換` を独立した修飾キーにはできない |
| [alt-ime-ahk](https://github.com/karakaram/alt-ime-ahk) | 左右 `Alt` の単押しで IME を切り替える | 目的が IME の切替で、カーソル移動や削除は対象外。`変換` / `無変換` のないキーボードでも使える |
| [kanata](https://github.com/jtroo/kanata) | 設定ファイルでレイヤーを自由に定義する | Windows 以外でも使え、自由度が高い。キーマップは自分で設計する |
| SandS | `Space` をホールド中だけ `Shift` にする | US 配列でも使える。`Space` は文章入力で多用するため、単押しとホールドの誤判定に調整が必要 |

## 既知の制限

- **`CapsLock` 本来の機能は使えません。** 起動時に CapsLock をオフにし、以降は `Backspace` / `Delete` として扱います。
- **管理者権限で動くウィンドウでは、通常版の AutoHotkey からの割り当ては効きません。** [導入の手順 3](#3-サインイン時に自動起動する任意) の UI Access 版を使ってください。
- **UAC の確認画面や画面ロックをまたぐと、キーを離した操作を取りこぼすことがあります。** 固着への対策は [#5](https://github.com/Yuraraexe/SuperHenkan/issues/5) で扱っています。
- **同時に押せるキーの組み合わせは、キーボードの仕様に左右されます。** 特にノート PC の内蔵キーボードでは、`Shift` や `Ctrl` を重ねると認識されない組み合わせがありえます。
- **US 配列など、`変換` / `無変換` のないキーボードには対応しません。**

## ライセンス

[MIT](LICENSE)
