# R0 handoff

- Commit: `9cec74a1862f26ac4b5cacafcd0c87627aa2360d`
- Files: theme (`app_color_scheme/colors/spacing/theme`), `app.dart`, auth sign-in/form/banner/button, brand logo, branded splash, lock/setup PIN, `web/index.html`+`manifest.json`, tests `r0_*` + contrast/banner/sign_in/app_loading.
- Ngoại lệ: `test/widget/app_loading_test.dart` expect AppLoader→CircularProgressIndicator (BrandedLoadingScreen = splash).
- Clone verify (HOME trống, Flutter 3.29.2, no HM_SHOTS):
- `flutter analyze`: No issues found! (ran in 14.3s)
- `flutter test`: 00:43 +324 ~7: All tests passed!
- Fail-first: r0_pin pad.left/AppBar; tests: layout iphone/web, banner, A3/A6, lock/setup, splash.
- Ảnh: `/opt/cursor/artifacts/r0/` (handoff-* cạnh sample-*; chrome-dang-nhap-web.png; measured.json).
- Mâu thuẫn số (đã chốt): forgot_row h=36 vs C4/44; tao-pin x=68 vs C3/72; tokens gợi ý text2 vs C6 text3.

## Vòng 2

- SHA: (fill after commit)
- Files: `email_password_sign_in_form.dart`, `empty_home_view.dart`, `app_shell.dart`, `lock_screen.dart` PinPad, `color_contrast_test.dart`, `r0_sign_in_layout_test.dart`, `r0_d3_empty_home_contrast_test.dart`, `r0_pin_layout_test.dart`
- Fail-first: `r0_sign_in_layout_test` CustomPaint border (was 20); D3 contrast widget/unit
- D1 root: R1 đo SizedBox/TextField=48; `isDense` -> `_BorderContainer`~20; constraints phình InputDecorator không phình viền
- `flutter analyze`: (clone)
- `flutter test`: (clone)
- Ảnh: `/opt/cursor/artifacts/r0-r2/` (01–05 + measured.json)
