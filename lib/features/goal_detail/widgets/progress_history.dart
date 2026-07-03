import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/l10n_utils.dart';
import '../../../shared/models/goal.dart';
import '../../../shared/models/progress_entry.dart';
import '../../../shared/providers/progress_entries_provider.dart';
import '../../../shared/widgets/action_sheet.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';
import 'progress_card.dart' show formatAmount;

/// The log of individual progress updates for one measured goal, newest first,
/// each editable and deletable. Only shown for goals with a [Goal.unit].
class ProgressHistory extends ConsumerWidget {
  const ProgressHistory({super.key, required this.goal});
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(progressEntriesForGoalProvider(goal.id));
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(AppLocalizations.of(context).noProgressLogged,
            style: const TextStyle(color: HorizonColors.textTertiary, fontSize: 14)),
      );
    }
    return Column(
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _EntryRow(goal: goal, entry: e),
          ),
      ],
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.goal, required this.entry});
  final Goal goal;
  final ProgressEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = goal.unit ?? '';
    final signed = entry.amount >= 0
        ? '+${formatAmount(entry.amount)}'
        : formatAmount(entry.amount);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$signed ${unit.isEmpty ? '' : unit}'.trim(),
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: goal.accent)),
                const SizedBox(height: 4),
                Text(shortDate(l10n, entry.createdAt),
                    style: const TextStyle(fontSize: 12, color: HorizonColors.textTertiary)),
              ],
            ),
          ),
          Builder(
            builder: (buttonContext) => IconButton(
              icon: const Icon(Icons.more_horiz, color: HorizonColors.textTertiary),
              onPressed: () async {
                final choice = await showHorizonMenu<String>(
                  context: buttonContext,
                  actions: [
                    HorizonAction(value: 'edit', label: l10n.commonEdit, icon: Icons.edit_outlined),
                    HorizonAction(
                      value: 'delete',
                      label: l10n.commonDelete,
                      icon: Icons.delete_outline,
                      isDestructive: true,
                    ),
                  ],
                );
                if (!context.mounted) return;
                if (choice == 'edit') {
                  _showEditSheet(context, ref, goal, entry);
                } else if (choice == 'delete') {
                  _confirmDelete(context, ref, entry);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, ProgressEntry entry) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: HorizonColors.elevated,
      title: Text(l10n.deleteEntryTitle),
      content: Text(l10n.deleteEntryBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonCancel)),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.commonDelete)),
      ],
    ),
  );
  if (ok == true) ref.read(progressEntriesProvider.notifier).remove(entry.id);
}

Future<void> _showEditSheet(BuildContext context, WidgetRef ref, Goal goal, ProgressEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _EditEntrySheet(
      goal: goal,
      entry: entry,
      onSave: (amount) => ref.read(progressEntriesProvider.notifier).edit(entry.id, amount),
    ),
  );
}

/// Edit an existing entry's amount. Mirrors the update-progress sheet but seeds
/// the field with the entry's current value and allows negative corrections.
class _EditEntrySheet extends StatefulWidget {
  const _EditEntrySheet({required this.goal, required this.entry, required this.onSave});
  final Goal goal;
  final ProgressEntry entry;
  final ValueChanged<double> onSave;

  @override
  State<_EditEntrySheet> createState() => _EditEntrySheetState();
}

class _EditEntrySheetState extends State<_EditEntrySheet> {
  late final TextEditingController _amount =
      TextEditingController(text: formatAmount(widget.entry.amount));

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_amount.text.trim());

  void _save() {
    final v = _value;
    if (v != null) widget.onSave(v);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = widget.goal.unit ?? '';
    final v = _value;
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
            Text(l10n.editEntry,
                style: HorizonType.serif(const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))),
            Gap.lg,
            TextField(
              controller: _amount,
              autofocus: true,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))],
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
                  borderSide: BorderSide(color: widget.goal.accent),
                ),
              ),
            ),
            Gap.md,
            Text(l10n.negativeCorrectionHint,
                style: const TextStyle(fontSize: 13, color: HorizonColors.textTertiary)),
            Gap.xl,
            PrimaryButton(label: l10n.commonSave, onPressed: v != null ? _save : null),
          ],
        ),
      ),
    );
  }
}
