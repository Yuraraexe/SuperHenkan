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
