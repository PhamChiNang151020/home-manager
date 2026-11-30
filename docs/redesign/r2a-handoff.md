# R2a handoff
- SHA: `188fff3` (base `redesign` @ `28d8980`)
- Files: `app_bottom_nav.dart`, `app_toast.dart`, `avatar_button.dart`, `app_theme.dart` (AppBarTheme), `app_shell.dart` (AppBar bg), `app_card.dart`, `skeleton.dart`, `error_view.dart`, `lock_screen.dart`; tests `r2_shell_layout_test.dart`, `r2_pin_semantics_test.dart`. Ngoại lệ: `tool/r2a_web_demo.dart` chỉ build/chụp local, **không commit**.
- Fail-first: `PIN backspace Semantics *`, `appbar avatar nav badge *` (Semantics `S.personal`), `toast 2 lines invite *` (cao 48→68) — đỏ rồi PASS.
- `No issues found! (ran in 13.1s)`
- `00:42 +340 ~7: All tests passed!` (redesign 328+7; +12 R2a)
- Đo web build 393×852 (±4): nav/pill/+/badge, toast 1 (698–746 / 732–780), toast 2 (678–746 / 712–780), avatar 48/36, ErrorView card~234 + retry 48 — `/opt/cursor/artifacts/r2a/measured.json` overall PASS; ảnh `nav-badge-*`, `toast-1-*`, `toast-2-*`, `error-*`.
- Mâu thuẫn ghi nhận (không đoán): ticket 2.1 AppBar iPhone **59–115** vs Flutter Material **0–115** (status+toolbar); card lỗi web measure h **232** vs bảng **234** (trong ±4); Chrome View không có safe-area → demo iPhone pad ngoài 34 dưới nav.
