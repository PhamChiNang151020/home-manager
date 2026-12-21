import "package:intl/intl.dart";

const mvpListLimit = 80;

const _weekdaysVi = <String>[
  "Thứ Hai",
  "Thứ Ba",
  "Thứ Tư",
  "Thứ Năm",
  "Thứ Sáu",
  "Thứ Bảy",
  "Chủ nhật",
];

/// Parse kWh / m³ typed with vi_VN grouping (`1.502`) or a comma decimal.
double? parseMeterReading(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  var cleaned = trimmed.replaceAll(" ", "");
  if (cleaned.contains(",")) {
    cleaned = cleaned.replaceAll(".", "").replaceAll(",", ".");
  } else if (RegExp(r"^\d{1,3}(\.\d{3})+$").hasMatch(cleaned)) {
    cleaned = cleaned.replaceAll(".", "");
  }
  return double.tryParse(cleaned);
}

String weekdayDayLabel(DateTime date) {
  final weekday = _weekdaysVi[date.weekday - 1];
  final dd = date.day.toString().padLeft(2, "0");
  final mm = date.month.toString().padLeft(2, "0");
  return "$weekday, $dd/$mm";
}

String monthYearLabel(DateTime month) =>
    DateFormat("MM/yyyy").format(DateTime(month.year, month.month));

class DayGroup<T> {
  const DayGroup({required this.day, required this.items, required this.total});

  final DateTime day;
  final List<T> items;
  final double total;
}

/// Newest day first. [dateOf] is truncated to local calendar day.
List<DayGroup<T>> groupByDay<T>({
  required List<T> items,
  required DateTime Function(T item) dateOf,
  required double Function(T item) amountOf,
}) {
  final buckets = <DateTime, List<T>>{};
  for (final item in items) {
    final raw = dateOf(item);
    final day = DateTime(raw.year, raw.month, raw.day);
    buckets.putIfAbsent(day, () => []).add(item);
  }
  final days = buckets.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final day in days)
      DayGroup<T>(
        day: day,
        items: buckets[day]!,
        total: buckets[day]!.fold<double>(
          0,
          (sum, item) => sum + amountOf(item),
        ),
      ),
  ];
}

sealed class GroupedListEntry<T> {}

class GroupedHeaderEntry<T> extends GroupedListEntry<T> {
  GroupedHeaderEntry(this.group);
  final DayGroup<T> group;
}

class GroupedRowEntry<T> extends GroupedListEntry<T> {
  GroupedRowEntry(this.item, {required this.isLastInGroup});
  final T item;
  final bool isLastInGroup;
}

List<GroupedListEntry<T>> flattenDayGroups<T>(List<DayGroup<T>> groups) {
  final entries = <GroupedListEntry<T>>[];
  for (final group in groups) {
    entries.add(GroupedHeaderEntry<T>(group));
    for (var i = 0; i < group.items.length; i++) {
      entries.add(
        GroupedRowEntry<T>(
          group.items[i],
          isLastInGroup: i == group.items.length - 1,
        ),
      );
    }
  }
  return entries;
}

String firstName(String? displayName, {String fallback = "?"}) {
  final raw = displayName?.trim() ?? "";
  if (raw.isEmpty) return fallback;
  return raw.split(RegExp(r"\s+")).first;
}
