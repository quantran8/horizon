import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/goal.dart';
import '../../../shared/providers/progress_entries_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';

/// Format a measured amount without a trailing ".0" for whole numbers
/// (e.g. 180 → "180", 12.5 → "12.5").
String formatAmount(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(1);
}

/// A goal's measured progress toward its target, with an "Update progress"
/// action. Only meaningful when the goal defined a [Goal.unit] + [Goal.target];
/// lives on the analytical Dashboard tab (spec §5.2), not the Journey tab.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = goal.unit;
    final target = goal.target;
    final fraction = goal.progressFraction;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatAmount(goal.progress),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
              ),
              if (target != null)
                Text(
                  ' / ${formatAmount(target)}',
                  style: const TextStyle(fontSize: 18, color: HorizonColors.textSecondary),
                ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Text(unit, style: const TextStyle(fontSize: 15, color: HorizonColors.textTertiary)),
              ],
              const Spacer(),
              if (fraction != null)
                Text(
                  '${(fraction * 100).round()}%',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: goal.accent),
                ),
            ],
          ),
          if (fraction != null) ...[
            Gap.md,
            ClipRRect(
              borderRadius: BorderRadius.circular(HorizonRadii.chip),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 8,
                backgroundColor: HorizonColors.overlay,
                valueColor: AlwaysStoppedAnimation(goal.accent),
              ),
            ),
          ],
          Gap.lg,
          PrimaryButton(
            label: AppLocalizations.of(context).updateProgress,
            onPressed: () => showUpdateProgressSheet(context, ref, goal),
          ),
        ],
      ),
    );
  }
}

/// Open a small sheet to add an amount to a goal's progress (e.g. +25 pages).
Future<void> showUpdateProgressSheet(BuildContext context, WidgetRef ref, Goal goal) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Present above the tab shell so the floating tab bar doesn't cover it.
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _UpdateProgressSheet(goal: goal, onLog: (amount) {
      ref.read(progressEntriesProvider.notifier).add(goal.id, amount);
    }),
  );
}

class _UpdateProgressSheet extends StatefulWidget {
  const _UpdateProgressSheet({required this.goal, required this.onLog});
  final Goal goal;
  final ValueChanged<double> onLog;

  @override
  State<_UpdateProgressSheet> createState() => _UpdateProgressSheetState();
}

class _UpdateProgressSheetState extends State<_UpdateProgressSheet> {
  final _amount = TextEditingController(text: '1');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double get _value => double.tryParse(_amount.text.trim()) ?? 0;

  void _step(double by) {
    final next = (_value + by).clamp(0, double.infinity);
    setState(() => _amount.text = formatAmount(next.toDouble()));
  }

  void _log() {
    final v = _value;
    if (v > 0) widget.onLog(v);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = widget.goal;
    final unit = goal.unit ?? '';
    final target = goal.target;
    final projected = target != null
        ? (goal.progress + _value).clamp(0, target).toDouble()
        : goal.progress + _value;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: HorizonColors.bgSecondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(HorizonRadii.modal)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: HorizonColors.borderStrong,
                  borderRadius: BorderRadius.circular(HorizonRadii.chip),
                ),
              ),
            ),
            Gap.lg,
            Text(l10n.howMuchAdded,
                style: HorizonType.serif(const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))),
            Gap.lg,
            Row(
              children: [
                _StepButton(icon: Icons.remove, onTap: () => _step(-1)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: _amount,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        suffixText: unit,
                        filled: true,
                        fillColor: HorizonColors.surface,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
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
                          borderSide: BorderSide(color: goal.accent),
                        ),
                      ),
                    ),
                  ),
                ),
                _StepButton(icon: Icons.add, onTap: () => _step(1)),
              ],
            ),
            Gap.md,
            Text(
              target != null
                  ? l10n.newTotalWithTarget(formatAmount(projected), formatAmount(target), unit)
                  : l10n.newTotal(formatAmount(projected), unit),
              style: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary),
            ),
            Gap.xl,
            PrimaryButton(label: l10n.logProgress, onPressed: _value > 0 ? _log : null),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(color: HorizonColors.surface, shape: BoxShape.circle),
        child: Icon(icon, color: HorizonColors.textPrimary),
      ),
    );
  }
}
