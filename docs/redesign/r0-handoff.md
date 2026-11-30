# R0 handoff

- Commit: (see PR HEAD on `redesign-r0`)
- Files: theme (`app_color_scheme/colors/spacing/theme`), `app.dart`, auth sign-in/form/banner/button, brand logo, branded splash, lock/setup PIN, `web/index.html`+`manifest.json`, tests `r0_*` + contrast/banner/sign_in/app_loading.
- Ngoại lệ: `test/widget/app_loading_test.dart` expect AppLoader→CircularProgressIndicator (BrandedLoadingScreen = splash).
- `flutter analyze`: No issues found! (ran in 1.6s)
- `flutter test`: 00:36 +324 ~7: All tests passed!
- Fail-first: `r0_pin_layout_test` pad.left/AppBar (logs `/tmp/r0-fail-first/fail-first-r0.log`); tests: layout iphone/web, banner, A3/A6, lock/setup pin, splash.
- Ảnh: `/opt/cursor/artifacts/r0/` (handoff-* cạnh sample-*; chrome-dang-nhap-web.png; measured.json).
- Mâu thuẫn số (đã chốt phiếu, không đoán): measure forgot_row h=36 vs C4/bảng 44; tao-pin title x=68 vs C3 x=72; tokens mục2 gợi ý text2 vs C6 text3.
