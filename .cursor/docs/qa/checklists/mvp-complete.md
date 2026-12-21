# Feature checklist — MVP remaining screens

## Goal

Replace M1 placeholders with Tổng quan, Chi tiêu, Điện/Nước, Thu nhập, and Lịch nhắc.

## Scope

- In scope: overview month cards + reminder banner, utility form by `tracking_mode`, expenses/income CRUD UI, reminder days in Settings
- Out of scope: ví, bank, nợ, tiết kiệm, PIN, FCM, OCR, schema/RPC changes, seed on real Supabase

## Files (from CODEBASE_MAP)

- `lib/features/shell/mvp_tab_pages.dart`, `mvp_chrome.dart`, `app_shell.dart`
- `lib/features/utilities/mvp_utility_page.dart`
- `lib/features/expenses/mvp_expenses_tab.dart`, `mvp_expense_sheet.dart`
- `lib/features/income/mvp_income_page.dart`
- `lib/features/settings/mvp_schedule_page.dart`
- `lib/core/services/overview_service.dart`, `home_service.dart`

## Functional checklist

- [x] Tổng quan: banner theo 3 cột ngày, 4 ô tháng, Mở nhanh
- [x] Load song song `Future.wait`, lọc tháng hiện tại, list limit
- [x] Điện/Nước theo `tracking_mode`, không toggle, giữ validation + Storage
- [x] Chi tiêu: stepper tháng, gom ngày, sheet Thêm/Sửa/Xoá, danh mục DB, Ai chi
- [x] Thu nhập: stepper, tổng, gom ngày, CRUD
- [x] Lịch nhắc: bật/tắt + ngày trong tháng, không hiện giờ
- [x] Vietnamese copy in `S`
- [x] No Supabase calls from widgets

## Edge cases

- [x] Tháng trống Chi tiêu
- [x] Meter missing readings
- [x] Invoice amount form
- [x] Reminder off = null

## Automated tests

| Type | File | Cases |
|------|------|-------|
| Unit | `test/unit/mvp_format_test.dart` | parse meter, group day, dong |
| Unit | `test/unit/mvp_overview_load_test.dart` | loadMvp parallel + month totals |
| Widget | `test/widget/mvp_overview_tab_test.dart` | cards, banner, no net worth |
| Widget | `test/widget/mvp_expenses_tab_test.dart` | empty, payer subtitle, sheet |
| Widget | `test/widget/mvp_income_page_test.dart` | month total + names |
| Widget | `test/widget/mvp_utility_and_schedule_test.dart` | meter/invoice, no 08:00, mode indicator read-only |

## Manual E2E

Chrome 393×852 with signed-in home:

- [ ] Tổng quan -> Điện/Nước/Thu nhập -> back
- [ ] Chi tiêu thêm/sửa/xoá
- [ ] Cài đặt -> Lịch nhắc đổi ngày

## Done criteria

- [x] `flutter analyze` clean
- [x] `flutter test` pass
- [x] Inventory + test-map updated
