#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook True
#HotIfTimeout 50

; SendInput は送出中にフックを一時的に外し、その間の親指キーの Up を取りこぼしうるため、SendEvent を遅延なしで使う
SendMode("Event")
SetKeyDelay(-1, -1)
; 既定の 70 回 / 2 秒は最速のキーリピート（約 31 回 / 秒）に近いため引き上げる（暴走検出としては残す）
A_MaxHotkeysPerInterval := 400
SetCapsLockState("Off")
WatchInputLoss()

; ============================================================================
; SuperHenkan - JIS 親指 2 状態 Super 修飾キー（AutoHotkey v2）
; 設計正本: docs/design.md
; ============================================================================

; 状態 11（変換 + 無変換 同時押し）: 当面割り当てなし（単押し誤爆も抑止）
vk1C & vk1D::return
vk1D & vk1C::return

; 単押しパススルー（他キーと併用せずに離した場合のみ元キーを 1 回送出。長押し中のリピートでは発火しない）
vk1C::Send("{Blind}{vk1C}")
vk1D::Send("{Blind}{vk1D}")

; CapsLock: 状態 00 -> Backspace / 状態 10 -> Delete（Ctrl 併用で単語削除） / 状態 11 -> 何もしない
*sc03A::DeleteByThumbState(GetKeyState("vk1D", "P"))
vk1D & sc03A::DeleteByThumbState(true)

; 状態 01（変換ホールド・無変換非押下）: 基本カーソル移動（Shift / Ctrl 併用対応）
vk1C & sc017::SendInState01("{Blind}{Up}")     ; I -> Up
vk1C & sc024::SendInState01("{Blind}{Left}")   ; J -> Left
vk1C & sc025::SendInState01("{Blind}{Down}")   ; K -> Down
vk1C & sc026::SendInState01("{Blind}{Right}")  ; L -> Right
vk1C & sc016::SendInState01("{Blind}{Home}")   ; U -> Home
vk1C & sc018::SendInState01("{Blind}{End}")    ; O -> End

; 状態 01: タブ操作（Google Chrome を主想定。Shift 併用でタブの順序移動）
vk1C & sc01E::SendInState01(GetKeyState("Shift", "P") ? "{Blind}^+{PgUp}" : "{Blind}^+{Tab}")  ; A -> 前のタブ / Shift+A -> タブを前へ移動
vk1C & sc020::SendInState01(GetKeyState("Shift", "P") ? "{Blind}^+{PgDn}" : "{Blind}^{Tab}")   ; D -> 次のタブ / Shift+D -> タブを後ろへ移動

; 操作キーの長押し中に変換を先に離した場合: 移動・タブ操作は止まり、操作キーを離すまで元の文字も入力しない。
; Up 側の定義があると、フックは変換を離した後のリピートも抑止する。条件はキーを離した時点で偽になるため、
; 下の return は実行されず、文字入力の直後に変換を単押しした場合のパススルーも妨げない。
#HotIf GetKeyState(SubStr(ThisHotkey, 8, 5), "P")  ; "vk1C & sc017 up" -> "sc017"
vk1C & sc017 up::
vk1C & sc024 up::
vk1C & sc025 up::
vk1C & sc026 up::
vk1C & sc016 up::
vk1C & sc018 up::
vk1C & sc01E up::
vk1C & sc020 up::return
#HotIf

; 状態 11 では送出しない（文字も入力しない）
SendInState01(keys) {
    if !GetKeyState("vk1D", "P")
        Send(keys)
}

; CapsLock の長押し中に親指キーの状態が変わったら、Delete と Backspace が入れ替わらないよう離すまで何も送らない。
; JIS の CapsLock（英数）は Up が通知されない環境があるため、リピートの間隔で長押しの継続を判定する。
DeleteByThumbState(nonconvert) {
    static heldState := "", lastTick := 0
    state := (nonconvert ? "1" : "0") (GetKeyState("vk1C", "P") ? "1" : "0")
    isRepeat := A_TickCount - lastTick < 120
    lastTick := A_TickCount
    if (isRepeat && state != heldState)
        return
    heldState := state
    if (state != "11")
        Send(state = "10" ? "{Blind}{Delete}" : "{Blind}{Backspace}")
}

; UAC・画面ロック・管理者権限ウィンドウの操作中はフックに入力が届かず、親指キーの Up を取りこぼしうる。
; その境目になる前面ウィンドウとデスクトップの切り替わりを監視し、押下扱いの親指キーを解放する。
WatchInputLoss() {
    static callback := CallbackCreate(ReleaseThumbKeys, , 7)
    for event in [0x0003, 0x0020]  ; EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_DESKTOPSWITCH
        DllCall("SetWinEventHook", "UInt", event, "UInt", event, "Ptr", 0, "Ptr", callback, "UInt", 0, "UInt", 0, "UInt", 0, "Ptr")
}

; フック導入中の GetKeyState(..., "P") はフック自身の記録を返し、取りこぼし後も押下のままになる。
; 実際のキー状態と照合する手段がないため、フックを入れ直して記録ごと初期化する。
ReleaseThumbKeys(*) {
    if GetKeyState("vk1C", "P") || GetKeyState("vk1D", "P")
        InstallKeybdHook(true, true)
}
