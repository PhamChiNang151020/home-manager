import "dart:typed_data";

import "package:flutter/material.dart";
import "package:home_manager/core/domain/electricity_validation.dart";
import "package:home_manager/core/domain/meter_math.dart";
import "package:home_manager/core/domain/month_clamp.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/domain/water_validation.dart";
import "package:home_manager/core/format/vnd_format.dart";
import "package:home_manager/core/format/vnd_input_formatter.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/electricity_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shared/loading_view.dart";
import "package:home_manager/features/shared/segmented_track.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";
import "package:image_picker/image_picker.dart";
import "package:intl/intl.dart";

enum MvpUtilityKind { electricity, water }

class MvpUtilityPage extends StatefulWidget {
  const MvpUtilityPage({
    super.key,
    required this.kind,
    required this.home,
    required this.services,
    required this.tabIndex,
  });

  final MvpUtilityKind kind;
  final Home home;
  final AppServices services;
  final int tabIndex;

  @override
  State<MvpUtilityPage> createState() => _MvpUtilityPageState();
}

class _PeriodView {
  const _PeriodView({
    required this.id,
    required this.month,
    required this.amountVnd,
    required this.recordedAt,
    this.previous,
    this.next,
    this.consumption,
    this.photoPath,
  });

  final String id;
  final DateTime month;
  final double amountVnd;
  final DateTime recordedAt;
  final double? previous;
  final double? next;
  final double? consumption;
  final String? photoPath;
}

class _MvpUtilityPageState extends State<MvpUtilityPage> {
  final _previous = TextEditingController();
  final _next = TextEditingController();
  final _amount = TextEditingController();
  List<_PeriodView> _history = [];
  _PeriodView? _current;
  _PeriodView? _previousPeriod;
  bool _loading = true;
  bool _saving = false;
  bool _failed = false;
  String? _error;
  Uint8List? _photoBytes;
  String? _signedUrl;
  DateTime? _recordedAt;

  bool get _isMeter => widget.home.trackingMode == TrackingMode.meter;
  bool get _isElec => widget.kind == MvpUtilityKind.electricity;
  DateTime get _month => currentMonth();

  @override
  void initState() {
    super.initState();
    _previous.addListener(_recompute);
    _next.addListener(_recompute);
    _load();
  }

  @override
  void didUpdateWidget(covariant MvpUtilityPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.home.id != widget.home.id || oldWidget.kind != widget.kind) {
      _history = [];
      _current = null;
      _previousPeriod = null;
      _photoBytes = null;
      _signedUrl = null;
      _recordedAt = null;
      _previous.clear();
      _next.clear();
      _amount.clear();
      _load();
    }
  }

  @override
  void dispose() {
    _previous.removeListener(_recompute);
    _next.removeListener(_recompute);
    _previous.dispose();
    _next.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _recompute() {
    if (!_isMeter) return;
    final prev = parseMeterReading(_previous.text);
    final next = parseMeterReading(_next.text);
    if (prev == null || next == null || next < prev) {
      if (_amount.text.isNotEmpty) {
        _amount.text = "";
      }
      setState(() {});
      return;
    }
    final used = MeterMath.consumption(previousKwh: prev, newKwh: next);
    final rate = _isElec ? widget.home.kwhRate : widget.home.m3Rate;
    final money = MeterMath.amountVnd(consumptionKwh: used, kwhRate: rate);
    _amount.text = VndFormat.input(money);
    setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
      _error = null;
    });
    try {
      final items = await _loadHistory();
      if (!mounted) return;
      _PeriodView? current;
      _PeriodView? previous;
      for (final item in items) {
        if (sameMonth(item.month, _month)) {
          current = item;
        } else if (item.month.isBefore(_month) &&
            (previous == null || item.month.isAfter(previous.month))) {
          previous = item;
        }
      }
      _history = items;
      _current = current;
      _previousPeriod = previous;
      _photoBytes = null;
      _recordedAt = current?.recordedAt;
      if (current != null) {
        if (_isMeter) {
          _previous.text =
              current.previous == null
                  ? ""
                  : VndFormat.meter(current.previous!);
          _next.text =
              current.next == null ? "" : VndFormat.meter(current.next!);
        }
        _amount.text = VndFormat.input(current.amountVnd);
      } else if (_isMeter) {
        final seed = previous?.next;
        _previous.text = seed == null ? "" : VndFormat.meter(seed);
        _next.text = "";
        _amount.text = "";
      } else {
        _amount.text = "";
      }
      _signedUrl = null;
      final path = current?.photoPath;
      if (path != null && path.isNotEmpty) {
        _signedUrl = await widget.services.photos.signedUrl(path);
      }
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e, st) {
      AppLog.e("utility load failed", error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<List<_PeriodView>> _loadHistory() async {
    switch (widget.kind) {
      case MvpUtilityKind.electricity:
        final rows = await widget.services.electricity.list(
          widget.home.id,
          limit: mvpListLimit,
        );
        return [
          for (final row in rows)
            _PeriodView(
              id: row.id,
              month: row.periodMonth,
              amountVnd: row.amountVnd,
              recordedAt: row.recordedAt,
              previous: row.previousKwh,
              next: row.newKwh,
              consumption: row.consumptionKwh,
              photoPath: row.photoPath,
            ),
        ];
      case MvpUtilityKind.water:
        final rows = await widget.services.water.list(
          widget.home.id,
          limit: mvpListLimit,
        );
        return [
          for (final row in rows)
            _PeriodView(
              id: row.id,
              month: row.periodMonth,
              amountVnd: row.amountVnd,
              recordedAt: row.recordedAt,
              previous: row.previousM3,
              next: row.newM3,
              consumption: row.consumptionM3,
              photoPath: row.photoPath,
            ),
        ];
    }
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1600,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photoBytes = bytes;
      _recordedAt = DateTime.now();
    });
  }

  String? _validate() {
    if (_isMeter) {
      final prev = parseMeterReading(_previous.text);
      final next = parseMeterReading(_next.text);
      if (_isElec) {
        final err = ElectricityValidation.validateMeterReadings(prev, next);
        return switch (err) {
          ElectricitySaveError.missingReadings =>
            _previousPeriod == null ? S.firstPeriodHint : S.invalidReadings,
          ElectricitySaveError.invalidReadings => S.invalidReadings,
          ElectricitySaveError.invalidAmount => S.invalidAmount,
          null => null,
        };
      }
      final err = WaterValidation.validateMeterReadings(prev, next);
      return switch (err) {
        WaterSaveError.missingReadings =>
          _previousPeriod == null ? S.firstWaterPeriodHint : S.invalidReadings,
        WaterSaveError.invalidReadings => S.invalidReadings,
        WaterSaveError.invalidAmount => S.invalidAmount,
        null => null,
      };
    }
    final money = VndFormat.parse(_amount.text);
    if (_isElec) {
      return ElectricityValidation.validateInvoiceAmount(money) == null
          ? null
          : S.invalidAmount;
    }
    return WaterValidation.validateInvoiceAmount(money) == null
        ? null
        : S.invalidAmount;
  }

  Future<void> _save() async {
    final message = _validate();
    if (message != null) {
      setState(() => _error = message);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      String? photoPath = _current?.photoPath;
      if (_photoBytes != null) {
        photoPath = await widget.services.photos.upload(
          homeId: widget.home.id,
          month: _month,
          bytes: _photoBytes!,
          kind: _isElec ? BillPhotoKind.electricity : BillPhotoKind.water,
        );
      }
      final prev = parseMeterReading(_previous.text);
      final next = parseMeterReading(_next.text);
      final used =
          prev != null && next != null
              ? MeterMath.consumption(previousKwh: prev, newKwh: next)
              : null;
      final amount =
          _isMeter
              ? MeterMath.amountVnd(
                consumptionKwh: used ?? 0,
                kwhRate: _isElec ? widget.home.kwhRate : widget.home.m3Rate,
              )
              : (VndFormat.parse(_amount.text) ?? 0);
      switch (widget.kind) {
        case MvpUtilityKind.electricity:
          await widget.services.electricity.upsert(
            homeId: widget.home.id,
            periodMonth: _month,
            amountVnd: amount,
            previousKwh: _isMeter ? prev : null,
            newKwh: _isMeter ? next : null,
            consumptionKwh: _isMeter ? used : null,
            photoPath: photoPath,
            editingId: _current?.id,
            editingOriginalMonth: _current?.month,
          );
        case MvpUtilityKind.water:
          await widget.services.water.upsert(
            homeId: widget.home.id,
            periodMonth: _month,
            amountVnd: amount,
            previousM3: _isMeter ? prev : null,
            newM3: _isMeter ? next : null,
            consumptionM3: _isMeter ? used : null,
            photoPath: photoPath,
            editingId: _current?.id,
            editingOriginalMonth: _current?.month,
          );
      }
      if (!mounted) return;
      showAppToast(
        context,
        _isElec ? S.toastElectricitySaved : S.toastWaterSaved,
      );
      await _load();
    } catch (e, st) {
      AppLog.e("utility save failed", error: e, stackTrace: st);
      if (mounted) setState(() => _error = "$e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MvpPushedScaffold(
      title: _isElec ? S.electricity : S.water,
      subtitle: widget.home.name,
      tabIndex: widget.tabIndex,
      onTabSelected: (_) {},
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView();
    if (_failed) {
      return ErrorView(
        message: S.loadFailedTitle,
        description: S.loadFailedHint,
        onRetry: _load,
      );
    }
    final colors = context.appColors;
    final prev = parseMeterReading(_previous.text);
    final next = parseMeterReading(_next.text);
    final used =
        prev != null && next != null && next >= prev ? next - prev : null;
    final rate = _isElec ? widget.home.kwhRate : widget.home.m3Rate;
    final past = [
      for (final item in _history)
        if (!sameMonth(item.month, _month)) item,
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IgnorePointer(
                child: SegmentedTrack(
                  labels: const [S.byMeter, S.enterAmount],
                  index: _isMeter ? 0 : 1,
                  onChanged: (_) {},
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            S.monthTitle(
                              "${_month.month.toString().padLeft(2, "0")}/${_month.year}",
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              fontFamily: AppFonts.nunito,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accentTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _current == null ? S.unsaved : S.saved,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.accent,
                              fontFamily: AppFonts.nunito,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isMeter) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _MeterField(
                              label: _isElec ? S.oldKwh : S.oldM3,
                              controller: _previous,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MeterField(
                              label: _isElec ? S.newKwhLabel : S.newM3Label,
                              controller: _next,
                              focused: true,
                            ),
                          ),
                        ],
                      ),
                      if (used != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.accentTint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isElec
                                          ? S.consumptionKwh(
                                            VndFormat.meter(used),
                                          )
                                          : S.consumptionM3(
                                            VndFormat.meter(used),
                                          ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: colors.textPrimary,
                                        fontFamily: AppFonts.nunito,
                                      ),
                                    ),
                                    Text(
                                      _isElec
                                          ? S.tempRateKwh(VndFormat.dong(rate))
                                          : S.tempRateM3(VndFormat.dong(rate)),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                        fontFamily: AppFonts.nunito,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                VndFormat.dong(
                                  MeterMath.amountVnd(
                                    consumptionKwh: used,
                                    kwhRate: rate,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: colors.accent,
                                  fontFamily: AppFonts.nunito,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ] else ...[
                      Text(
                        _isElec ? S.amountLabel : S.waterAmount,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _amount,
                        keyboardType: TextInputType.number,
                        inputFormatters: [VndInputFormatter()],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                          fontFamily: AppFonts.nunito,
                        ),
                        decoration: InputDecoration(
                          suffixText: "đ",
                          filled: true,
                          fillColor: colors.bgElevated,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colors.accent),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: colors.accent,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S.invoiceAmountHint,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textMuted,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _PhotoRow(
                      isMeter: _isMeter,
                      bytes: _photoBytes,
                      signedUrl: _signedUrl,
                      recordedAt: _recordedAt,
                      onPick: _pickPhoto,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: TextStyle(color: colors.error)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              MvpPrimaryButton(
                label: _isElec ? S.saveElectricityBill : S.saveWaterBill,
                onPressed: _saving ? null : _save,
              ),
              const SizedBox(height: 20),
              const MvpSectionLabel(S.history),
              const SizedBox(height: 8),
            ],
          ),
        ),
        if (past.isEmpty)
          SliverToBoxAdapter(
            child: Text(
              _isElec ? S.noHistoryMatch : S.noWaterHistoryMatch,
              style: TextStyle(color: colors.textMuted),
            ),
          )
        else
          SliverToBoxAdapter(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: past.length,
                itemBuilder: (context, index) {
                  final item = past[index];
                  return _HistoryTile(
                    item: item,
                    isElec: _isElec,
                    showDivider: index != past.length - 1,
                  );
                },
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _MeterField extends StatelessWidget {
  const _MeterField({
    required this.label,
    required this.controller,
    this.focused = false,
  });

  final String label;
  final TextEditingController controller;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colors.textSecondary,
            fontFamily: AppFonts.nunito,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onEditingComplete: () {
            final value = parseMeterReading(controller.text);
            if (value != null) {
              controller.text = VndFormat.meter(value);
            }
            FocusScope.of(context).nextFocus();
          },
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            fontFamily: AppFonts.nunito,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.bgElevated,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: focused ? colors.accent : colors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.accent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({
    required this.isMeter,
    required this.bytes,
    required this.signedUrl,
    required this.recordedAt,
    required this.onPick,
  });

  final bool isMeter;
  final Uint8List? bytes;
  final String? signedUrl;
  final DateTime? recordedAt;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasPhoto =
        bytes != null || (signedUrl != null && signedUrl!.isNotEmpty);
    Widget thumb;
    if (bytes != null) {
      thumb = Image.memory(
        bytes!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        cacheWidth: 96,
        cacheHeight: 96,
      );
    } else if (signedUrl != null && signedUrl!.isNotEmpty) {
      thumb = Image.network(
        signedUrl!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        cacheWidth: 96,
        cacheHeight: 96,
      );
    } else {
      thumb = Icon(Icons.image_outlined, color: colors.textMuted);
    }
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 48,
            height: 48,
            color: colors.bgElevated,
            alignment: Alignment.center,
            child: thumb,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMeter ? S.meterPhoto : S.invoicePhoto,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFamily: AppFonts.nunito,
                ),
              ),
              Text(
                hasPhoto && recordedAt != null
                    ? S.capturedAt(
                      DateFormat("dd/MM · HH:mm").format(recordedAt!.toLocal()),
                    )
                    : S.photoOptional,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.textMuted,
                  fontFamily: AppFonts.nunito,
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: Icon(Icons.photo_camera_outlined, color: colors.textPrimary),
          label: Text(
            hasPhoto ? S.retakePhoto : S.addPhoto,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFamily: AppFonts.nunito,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            side: BorderSide(color: colors.borderStrong),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.item,
    required this.isElec,
    required this.showDivider,
  });

  final _PeriodView item;
  final bool isElec;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final unit = isElec ? "kWh" : "m³";
    String? detail;
    if (item.previous != null && item.next != null) {
      final used = item.consumption ?? (item.next! - item.previous!);
      detail =
          "${VndFormat.meter(item.previous!)} -> ${VndFormat.meter(item.next!)} $unit · ${VndFormat.meter(used)} $unit";
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.monthTitle(
                        "${item.month.month.toString().padLeft(2, "0")}/${item.month.year}",
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                        fontFamily: AppFonts.nunito,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textMuted,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                VndFormat.dong(item.amountVnd),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  fontFamily: AppFonts.nunito,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: colors.divider),
      ],
    );
  }
}
