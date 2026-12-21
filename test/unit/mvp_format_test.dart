import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/format/vnd_format.dart";

void main() {
  test("parseMeterReading accepts vi grouping and plain digits", () {
    expect(parseMeterReading("1.502"), 1502);
    expect(parseMeterReading("1671"), 1671);
    expect(parseMeterReading("12,5"), 12.5);
    expect(parseMeterReading(""), isNull);
  });

  test("weekdayDayLabel matches mockup day header", () {
    expect(weekdayDayLabel(DateTime(2026, 12, 15)), "Thứ Ba, 15/12");
    expect(weekdayDayLabel(DateTime(2026, 12, 13)), "Chủ nhật, 13/12");
  });

  test("groupByDay keeps newest day first and sums amounts", () {
    final groups = groupByDay<({DateTime day, double amount})>(
      items: [
        (day: DateTime(2026, 12, 14), amount: 65000),
        (day: DateTime(2026, 12, 15), amount: 185000),
        (day: DateTime(2026, 12, 14), amount: 120000),
      ],
      dateOf: (item) => item.day,
      amountOf: (item) => item.amount,
    );
    expect(groups, hasLength(2));
    expect(groups.first.day, DateTime(2026, 12, 15));
    expect(groups.last.total, 185000);
    expect(flattenDayGroups(groups), hasLength(5));
  });

  test("VndFormat.dong has no space before đ", () {
    expect(VndFormat.dong(2810000), "2.810.000đ");
  });
}
