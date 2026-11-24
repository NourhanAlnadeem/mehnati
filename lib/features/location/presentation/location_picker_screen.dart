import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/arabic_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection_tile.dart';
import '../data/gaza_locations.dart';

/// The location the user picked.
class PickedLocation {
  const PickedLocation({
    required this.governorateId,
    required this.areaId,
    this.neighborhood,
    this.landmark,
  });

  final String governorateId;
  final String areaId;
  final String? neighborhood;
  final String? landmark;

  /// e.g. "شارع عمر المختار · الرمال، غزة"
  String get label {
    final g = GazaLocations.governorateById(governorateId)?.name ?? '';
    final a = GazaLocations.areaById(governorateId, areaId)?.name ?? '';
    final n = (neighborhood ?? '').isEmpty ? '' : '$neighborhood · ';
    return '$n$a، $g';
  }
}

/// Location picker in 3 steps (Figma Location 73–75):
/// 1. governorate  2. area (with search)  3. neighborhood + landmark (optional).
///
/// Opened with Navigator.push; returns a [PickedLocation] with
/// Navigator.pop when the user confirms.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  final PickedLocation? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late int _step = widget.initial == null ? 0 : 2;
  late String? _governorateId = widget.initial?.governorateId;
  late String? _areaId = widget.initial?.areaId;
  final _search = TextEditingController();
  late final _neighborhood = TextEditingController(
    text: widget.initial?.neighborhood,
  );
  late final _landmark = TextEditingController(text: widget.initial?.landmark);

  @override
  void dispose() {
    _search.dispose();
    _neighborhood.dispose();
    _landmark.dispose();
    super.dispose();
  }

  void _confirm() {
    Navigator.of(context).pop(
      PickedLocation(
        governorateId: _governorateId!,
        areaId: _areaId!,
        neighborhood: _neighborhood.text.trim(),
        landmark: _landmark.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final governorate = GazaLocations.governorateById(_governorateId);
    final area = GazaLocations.areaById(_governorateId, _areaId);

    return PopScope(
      // Android back goes to the previous step first.
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.pickLocationTitle)),
        body: Column(
          children: [
            // Step indicator: tap a finished step to go back to it.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                0,
              ),
              child: Row(
                children: [
                  _StepChip(
                    number: 1,
                    title: AppStrings.stepGovernorate,
                    value: governorate?.name,
                    state: _stateOf(0),
                    onTap: () => setState(() => _step = 0),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StepChip(
                    number: 2,
                    title: AppStrings.stepArea,
                    value: area?.name,
                    state: _stateOf(1),
                    onTap: _governorateId == null
                        ? null
                        : () => setState(() => _step = 1),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StepChip(
                    number: 3,
                    title: AppStrings.stepNeighborhood,
                    value: null,
                    state: _stateOf(2),
                    onTap: _areaId == null
                        ? null
                        : () => setState(() => _step = 2),
                  ),
                ],
              ),
            ),
            Expanded(
              child: [_governorateStep, _areaStep, _neighborhoodStep][_step](),
            ),
          ],
        ),
      ),
    );
  }

  _ChipState _stateOf(int step) => step == _step
      ? _ChipState.current
      : step < _step
      ? _ChipState.done
      : _ChipState.next;

  /// A step page: scrolling content and a bottom "Next" button (Figma).
  Widget _withNext(
    List<Widget> children,
    String nextLabel,
    VoidCallback? onNext,
  ) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: children,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: AppButton(label: nextLabel, onPressed: onNext),
        ),
      ],
    );
  }

  Widget _governorateStep() {
    return _withNext(
      [
        Text(AppStrings.governorateQuestion, style: AppTextStyles.headline),
        Text(AppStrings.governorateHelp, style: AppTextStyles.secondary),
        const SizedBox(height: AppSpacing.lg),
        for (final g in GazaLocations.governorates) ...[
          SelectionTile(
            title: g.name,
            selected: _governorateId == g.id,
            // Figma: choosing selects; the user confirms with "Next".
            onTap: () => setState(() {
              if (_governorateId != g.id) _areaId = null;
              _governorateId = g.id;
              _search.clear();
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
      AppStrings.nextArea,
      _governorateId == null ? null : () => setState(() => _step = 1),
    );
  }

  Widget _areaStep() {
    final governorate = GazaLocations.governorateById(_governorateId)!;
    final areas = governorate.areas
        .where((a) => arabicContains(a.name, _search.text))
        .toList();

    return _withNext(
      [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: '${AppStrings.areaSearchHint} ${governorate.name}...',
            prefixIcon: const Icon(Icons.search, color: AppColors.primary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              borderSide: const BorderSide(color: AppColors.inputBorder),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${AppStrings.areasOf} ${governorate.name}',
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final a in areas) ...[
          SelectionTile(
            title: a.name,
            selected: _areaId == a.id,
            onTap: () => setState(() => _areaId = a.id),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(AppStrings.areaNotFound, style: AppTextStyles.caption),
      ],
      AppStrings.nextNeighborhood,
      _areaId == null ? null : () => setState(() => _step = 2),
    );
  }

  Widget _neighborhoodStep() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Text(
                AppStrings.neighborhoodQuestion,
                style: AppTextStyles.headline,
              ),
              Text(AppStrings.neighborhoodHelp, style: AppTextStyles.secondary),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: AppStrings.neighborhoodLabel,
                controller: _neighborhood,
                hint: AppStrings.neighborhoodHint,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: AppStrings.landmarkLabel,
                controller: _landmark,
                hint: AppStrings.landmarkHint,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: AppButton(
            label: AppStrings.confirmLocation,
            onPressed: _confirm,
          ),
        ),
      ],
    );
  }
}

enum _ChipState { done, current, next }

/// One step in the indicator: "1 · المحافظة" and below it the chosen
/// value, "الآن" (now) or "—".
class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.number,
    required this.title,
    required this.value,
    required this.state,
    required this.onTap,
  });

  final int number;
  final String title;
  final String? value;
  final _ChipState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final current = state == _ChipState.current;
    final done = state == _ChipState.done;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: done ? AppColors.surfaceMuted : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: current ? AppColors.primary : AppColors.divider,
              width: current ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$number · $title',
                style: AppTextStyles.caption.copyWith(
                  color: state == _ChipState.next
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                current ? AppStrings.stepNow : (done ? (value ?? '') : '—'),
                style: AppTextStyles.caption.copyWith(
                  color: done ? AppColors.primary : AppColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
