#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook True

SendMode("Input")
SetCapsLockState("Off")

; ============================================================================
; SuperHenkan - JIS 親指 2 状態 Super 修飾キー（AutoHotkey v2）
; 設計正本: docs/design.md
; ============================================================================

; 状態 11（変換 + 無変換 同時押し）: 当面割り当てなし（単押し誤爆も抑止）
vk1C & vk1D::return
vk1D & vk1C::return

; 単押しパススルー（他キーと併用せずに離した場合のみ元キーを 1 回送出）
vk1C::Send("{Blind}{vk1C}")
vk1D::Send("{Blind}{vk1D}")

; 状態 00（通常）: CapsLock -> Backspace（Ctrl 併用で単語削除）
*sc03A::Send("{Blind}{Backspace}")

; 状態 01（変換ホールド・無変換非押下）: 基本カーソル移動（Shift / Ctrl 併用対応）
#HotIf !GetKeyState("vk1D", "P")
vk1C & sc017::Send("{Blind}{Up}")     ; I -> Up
vk1C & sc024::Send("{Blind}{Left}")   ; J -> Left
vk1C & sc025::Send("{Blind}{Down}")   ; K -> Down
vk1C & sc026::Send("{Blind}{Right}")  ; L -> Right
vk1C & sc016::Send("{Blind}{Home}")   ; U -> Home
vk1C & sc018::Send("{Blind}{End}")    ; O -> End

; 状態 01: タブ操作（Google Chrome を主想定。Shift 併用でタブの順序移動）
vk1C & sc01E::Send(GetKeyState("Shift", "P") ? "{Blind}^+{PgUp}" : "{Blind}^+{Tab}")  ; A -> 前のタブ / Shift+A -> タブを前へ移動
vk1C & sc020::Send(GetKeyState("Shift", "P") ? "{Blind}^+{PgDn}" : "{Blind}^{Tab}")   ; D -> 次のタブ / Shift+D -> タブを後ろへ移動
#HotIf

; 状態 10（無変換ホールド・変換非押下）: CapsLock -> Delete（Ctrl 併用で後方単語削除）
#HotIf !GetKeyState("vk1C", "P")
vk1D & sc03A::Send("{Blind}{Delete}")
#HotIf
