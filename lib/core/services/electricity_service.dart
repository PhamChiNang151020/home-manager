import "dart:typed_data";

import "package:home_manager/core/domain/electricity_period_edit.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/electricity_period.dart";
import "package:intl/intl.dart";
import "package:supabase_flutter/supabase_flutter.dart";

class ElectricityService {
  ElectricityService(this._client);

  final SupabaseClient _client;

  static String monthKey(DateTime month) =>
      ElectricityPeriodEdit.monthKey(month);

  Future<List<ElectricityPeriod>> list(String homeId, {int? limit}) async {
    AppLog.d("list periods for $homeId");
    final query = _client
        .from("electricity_periods")
        .select()
        .eq("home_id", homeId)
        .order("period_month", ascending: false);
    final rows = limit == null ? await query : await query.limit(limit);
    return (rows as List)
        .map(
          (row) =>
              ElectricityPeriod.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<ElectricityPeriod?> latest(String homeId) async {
    final rows = await _client
        .from("electricity_periods")
        .select()
        .eq("home_id", homeId)
        .order("period_month", ascending: false)
        .limit(1);
    final list = rows as List;
    if (list.isEmpty) {
      return null;
    }
    return ElectricityPeriod.fromJson(
      Map<String, dynamic>.from(list.first as Map),
    );
  }

  Future<void> setPaid(String id, {required bool isPaid}) async {
    AppLog.d("setPaid $id -> $isPaid");
    await _client
        .from("electricity_periods")
        .update({"is_paid": isPaid})
        .eq("id", id);
  }

  Future<ElectricityPeriod> upsert({
    required String homeId,
    required DateTime periodMonth,
    required double amountVnd,
    double? previousKwh,
    double? newKwh,
    double? consumptionKwh,
    String? photoPath,
    String? note,
    bool? isPaid,
    String? editingId,
    DateTime? editingOriginalMonth,
    DateTime? recordedAt,
  }) async {
    final payload = <String, dynamic>{
      "home_id": homeId,
      "period_month": monthKey(periodMonth),
      "amount_vnd": amountVnd,
      "previous_kwh": previousKwh,
      "new_kwh": newKwh,
      "consumption_kwh": consumptionKwh,
      "photo_path": photoPath,
      "note": note,
      "recorded_at": (recordedAt ?? DateTime.now()).toUtc().toIso8601String(),
    };
    if (isPaid != null) {
      payload["is_paid"] = isPaid;
    }

    final row =
        await _client
            .from("electricity_periods")
            .upsert(payload, onConflict: "home_id,period_month")
            .select()
            .single();

    final monthChanged = ElectricityPeriodEdit.shouldDeleteOriginalPeriod(
      editingId: editingId,
      editingOriginalMonth: editingOriginalMonth,
      periodMonth: periodMonth,
    );
    if (monthChanged) {
      await delete(editingId!);
    }

    return ElectricityPeriod.fromJson(row);
  }

  Future<void> delete(String id) async {
    AppLog.d("delete period $id");
    await _client.from("electricity_periods").delete().eq("id", id);
  }
}

enum BillPhotoKind { electricity, water, expense }

class BillPhotoService {
  BillPhotoService(this._client);

  final SupabaseClient _client;
  static const bucket = "bill-photos";

  String pathFor({
    required String homeId,
    required DateTime month,
    BillPhotoKind kind = BillPhotoKind.electricity,
    String? expenseId,
  }) {
    final stamp = DateFormat("yyyy-MM").format(month);
    return switch (kind) {
      BillPhotoKind.electricity => "homes/$homeId/$stamp.jpg",
      BillPhotoKind.water => "homes/$homeId/water/$stamp.jpg",
      BillPhotoKind.expense =>
        "homes/$homeId/expenses/${expenseId ?? stamp}.jpg",
    };
  }

  Future<String> upload({
    required String homeId,
    required DateTime month,
    required Uint8List bytes,
    BillPhotoKind kind = BillPhotoKind.electricity,
    String? expenseId,
  }) async {
    final path = pathFor(
      homeId: homeId,
      month: month,
      kind: kind,
      expenseId: expenseId,
    );
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: "image/jpeg",
            upsert: true,
          ),
        );
    return path;
  }

  Future<String?> signedUrl(String? path) async {
    if (path == null || path.isEmpty) {
      return null;
    }
    return _client.storage.from(bucket).createSignedUrl(path, 3600);
  }

  Future<void> remove(String path) async {
    if (path.isEmpty) return;
    await _client.storage.from(bucket).remove([path]);
  }
}
