import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/models/accent_palette.dart';
import '../../shared/providers/future_you_provider.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/star_glyph.dart';

/// Open the create-goal flow as a calm modal bottom sheet (spec §5.5).
///
/// Returns the new goal's id once created, or null if dismissed.
Future<String?> showCreateGoalSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Present above the tab shell so the floating tab bar doesn't cover it.
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const _CreateGoalSheet(),
  );
}

/// A gentle, reflective flow to begin a new journey (spec §5.5).
///
/// Everything lives on a single sheet — what → why → how you'll measure it →
/// future-you note → star — so beginning takes a few thoughtful fields rather
/// than a long march of tiny steps. No productivity language.
class _CreateGoalSheet extends ConsumerStatefulWidget {
  const _CreateGoalSheet();

  @override
  ConsumerState<_CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends ConsumerState<_CreateGoalSheet> {
  final _title = TextEditingController();
  final _intention = TextEditingController();
  final _letter = TextEditingController();
  final _target = TextEditingController();
  final _customUnit = TextEditingController();
  final _sheetController = DraggableScrollableController();

  int _accentIndex = 0;

  /// Index into [_unitPresets], or -1 when nothing (yet) chosen. The last
  /// preset is the free-text "Custom…" escape hatch.
  int _unitIndex = -1;

  /// Unit chips, localized. The last entry is the free-text "Custom…" escape
  /// hatch (matched by index, so its label can be translated freely).
  List<String> _unitPresets(AppLocalizations l10n) => [
        l10n.unitPages,
        l10n.unitBooks,
        l10n.unitMoney,
        l10n.unitKm,
        l10n.unitSessions,
        l10n.unitDays,
        l10n.unitTimes,
        l10n.unitCustom,
      ];

  static const _unitCount = 8;

  bool get _isCustomUnit => _unitIndex == _unitCount - 1;

  @override
  void dispose() {
    _title.dispose();
    _intention.dispose();
    _letter.dispose();
    _target.dispose();
    _customUnit.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  /// Resolve the chosen unit into a label, or null when none was picked.
  String? _resolvedUnit(AppLocalizations l10n) {
    if (_unitIndex < 0) return null;
    if (_isCustomUnit) {
      final custom = _customUnit.text.trim();
      return custom.isEmpty ? null : custom;
    }
    return _unitPresets(l10n)[_unitIndex];
  }

  void _create() {
    final accent = AccentPalette.at(_accentIndex);
    final id = ref
        .read(goalsProvider.notifier)
        .create(
          title: _title.text,
          intention: _intention.text,
          accent: accent,
          unit: _resolvedUnit(AppLocalizations.of(context)),
          target: double.tryParse(_target.text.trim()),
        );
    if (_letter.text.trim().isNotEmpty) {
      ref.read(futureYouProvider.notifier).add(id, _letter.text, DateTime.now().add(const Duration(days: 30)));
    }
    // Hand the new id back to the sheet's opener so it can navigate.
    Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unitPresets = _unitPresets(l10n);
    final canCreate = _title.text.trim().isNotEmpty;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      // Sit above the keyboard when a field is focused.
      padding: EdgeInsets.only(bottom: viewInsets),
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 1.0,
        expand: false,
        builder: (context, scrollController) {
          return AnimatedBuilder(
            animation: _sheetController,
            builder: (context, child) {
              // Flatten the rounded top corners as the sheet approaches full
              // screen, so it reads as a full page once swiped all the way up.
              final extent = _sheetController.isAttached ? _sheetController.size : 0.85;
              final t = ((extent - 0.94) / 0.06).clamp(0.0, 1.0);
              final radius = HorizonRadii.modal * (1 - t);
              return Container(
                decoration: BoxDecoration(
                  color: HorizonColors.bgSecondary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
                ),
                child: child,
              );
            },
            child: Column(
              children: [
                // Drag handle.
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: HorizonColors.borderStrong,
                      borderRadius: BorderRadius.circular(HorizonRadii.chip),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.createGoalTitle,
                                style: HorizonType.serif(const TextStyle(
                                    fontSize: 26, fontWeight: FontWeight.w600, height: 1.2)),
                              ),
                            ),
                            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
                          ],
                        ),
                        Gap.lg,

                        _Section(
                          prompt: l10n.createSectionWhat,
                          child: _Field(
                            controller: _title,
                            hint: l10n.createHintName,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),

                        _Section(
                          prompt: l10n.createSectionWhy,
                          child: _Field(controller: _intention, hint: l10n.createHintReason, maxLines: 4),
                        ),

                        _Section(
                          prompt: l10n.createSectionMeasure,
                          subtitle: l10n.createSectionMeasureSub,
                          child: _MeasurementPicker(
                            presets: unitPresets,
                            selected: _unitIndex,
                            onSelected: (i) => setState(() => _unitIndex = i),
                            isCustom: _isCustomUnit,
                            customController: _customUnit,
                            targetController: _target,
                            unitLabel:
                                _isCustomUnit
                                    ? (_customUnit.text.trim().isEmpty ? null : _customUnit.text.trim())
                                    : (_unitIndex >= 0 ? unitPresets[_unitIndex] : null),
                            onChanged: () => setState(() {}),
                          ),
                        ),

                        _Section(
                          prompt: l10n.createSectionLetter,
                          subtitle: l10n.createSectionLetterSub,
                          child: _Field(controller: _letter, hint: l10n.createHintLetter, maxLines: 4),
                        ),

                        _Section(
                          prompt: l10n.createSectionStar,
                          child: _AccentPicker(
                            selected: _accentIndex,
                            onSelected: (i) => setState(() => _accentIndex = i),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: PrimaryButton(label: l10n.createButton, onPressed: canCreate ? _create : null),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.prompt, required this.child, this.subtitle});
  final String prompt;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt, style: HorizonType.serif(const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3))),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary)),
          ],
          Gap.md,
          child,
        ],
      ),
    );
  }
}

/// Unit chips + a target field. The chosen unit labels the target so the goal
/// carries its own measurement (e.g. "300 pages" vs "500 \$").
class _MeasurementPicker extends StatelessWidget {
  const _MeasurementPicker({
    required this.presets,
    required this.selected,
    required this.onSelected,
    required this.isCustom,
    required this.customController,
    required this.targetController,
    required this.unitLabel,
    required this.onChanged,
  });

  final List<String> presets;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool isCustom;
  final TextEditingController customController;
  final TextEditingController targetController;
  final String? unitLabel;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (int i = 0; i < presets.length; i++)
              _UnitChip(label: presets[i], selected: i == selected, onTap: () => onSelected(i)),
          ],
        ),
        if (isCustom) ...[
          Gap.md,
          _Field(controller: customController, hint: l10n.createHintCustomUnit, onChanged: (_) => onChanged()),
        ],
        if (selected >= 0) ...[
          Gap.md,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: _Field(
                  controller: targetController,
                  hint: l10n.createTargetHint,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  unitLabel == null ? '' : l10n.createInUnit(unitLabel!),
                  style: const TextStyle(fontSize: 16, color: HorizonColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: HorizonMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? HorizonColors.elevated : HorizonColors.surface,
          borderRadius: BorderRadius.circular(HorizonRadii.chip),
          border: Border.all(color: selected ? HorizonColors.warmCore : HorizonColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? HorizonColors.textPrimary : HorizonColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
  });
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(fontSize: 16, color: HorizonColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: HorizonColors.textTertiary),
        filled: true,
        fillColor: HorizonColors.surface,
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HorizonRadii.input),
          borderSide: const BorderSide(color: HorizonColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HorizonRadii.input),
          borderSide: const BorderSide(color: HorizonColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HorizonRadii.input),
          borderSide: const BorderSide(color: HorizonColors.warmCore),
        ),
      ),
    );
  }
}

class _AccentPicker extends StatelessWidget {
  const _AccentPicker({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        for (int i = 0; i < AccentPalette.all.length; i++)
          GestureDetector(
            onTap: () => onSelected(i),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: i == selected ? Colors.white : Colors.transparent, width: 2),
              ),
              child: CustomPaint(painter: _DotPainter(AccentPalette.at(i))),
            ),
          ),
      ],
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    paintStarGlyph(canvas, size.center(Offset.zero), radius: size.width * 0.22, color: color, energy: 1);
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}
