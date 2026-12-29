# Wayland keyboard removal can leave focus set

Local report for Blood UI v0.0.26, commit `5e39bf1df33b6f948a10ad29dc8060682bf0233d`.
This is a source review and a simulated event gap. The private Sway trial
reported by Marrow delivered keyboard leave and cancelled safely.

## Host sequence to check

1. Focus an attachment chooser and activate its field with Ctrl+K.
2. Remove the keyboard capability without a preceding keyboard leave.
3. Restore the capability and enter the same surface with a new keyboard.

In `pkg/ui/linux/wayland_linux.c`, `seat_caps` (935–945) calls
`release_wl_keyboard` (917–923). It resets repeat, composition and modifiers
but omits the focus reset used by `kbd_leave` (768–773). On re-entry
`kbd_enter` (755–761) calls `set_focus(true)`. In
`pkg/ui/linux/shell_linux.c` (396–400), an unchanged focus value suppresses
the event. No separate keyboard loss event reaches the Blood caller.

Expected behavior is a single blur when a focused seat loses keyboard
capability, even without leave. Re-entry should emit focus. A normal leave
followed by capability loss should not duplicate blur.

## Caller impact

Run `blood test -k 'no keyboard leave signal'` in Fibril. The headless test
delivers only the suffix `afé/Δ` of `café/Δ`, Down and Ctrl+Enter after
activation. Without a gap signal this selects the shorter ID just as an
intentional query would. The test stops before attachment and verifies
unchanged catalogue bytes. It cannot simulate the compositor or establish
whether a real host drops a character. On observed blur the picker suspends
attachment until Ctrl+K and a fresh selection.
