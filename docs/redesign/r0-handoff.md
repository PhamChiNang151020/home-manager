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

- SHA: `6fc68898d1c494bb61aad66d43e5f7b97149903b` (docs tip on redesign-r0)
- Files: form email/password, empty_home + app_shell textPrimary, PinPad backspace icon, contrast + r0_sign_in/r0_d3/r0_pin tests
- Fail-first: `r0_sign_in_layout_test` CustomPaint border h=20; D3 contrast tests
- D1 root: R1 đo SizedBox/TextField=48; `isDense` -> viền ~20; constraints chỉ phình InputDecorator
- `flutter analyze`: No issues found! (ran in 13.9s)
- `flutter test`: 00:42 +328 ~7: All tests passed!
- Ảnh: `/opt/cursor/artifacts/r0-r2/` 01–05 + measured.json (email/password border h=48)
