import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/models/check_in.dart';
import '../../shared/providers/check_ins_provider.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/providers/memories_provider.dart';
import '../../shared/providers/progress_entries_provider.dart';
import '../../shared/widgets/primary_button.dart';

/// Visiting a star, not filling a form (spec §5.6). One-tap visit + optional
/// note + mood. The visit brightens the goal's star and may offer a memory.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key, required this.goalId});
  final String goalId;

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final _note = TextEditingController();
  final _memory = TextEditingController();
  final _progress = TextEditingController();
  Mood? _mood;
  bool _keepMemory = false;

  @override
  void dispose() {
    _note.dispose();
    _memory.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _complete() {
    final notifier = ref.read(goalsProvider.notifier);
    ref.read(checkInsProvider.notifier).add(widget.goalId, note: _note.text, mood: _mood);
    final added = double.tryParse(_progress.text.trim());
    if (added != null && added > 0) {
      // Log through the progress entry log (the source of truth) so this shows
      // up in Progress history and survives later edits/deletes; it also
      // re-derives the goal total and brightens the star.
      ref.read(progressEntriesProvider.notifier).add(widget.goalId, added);
    } else {
      notifier.recordVisitEnergy(widget.goalId); // brightens the star
    }
    if (_keepMemory && _memory.text.trim().isNotEmpty) {
      ref.read(memoriesProvider.notifier).add(widget.goalId, _memory.text);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(goalByIdProvider(widget.goalId));
    if (goal == null) {
      return Scaffold(
        backgroundColor: HorizonColors.bgPrimary,
        body: Center(child: Text(l10n.journeyGone)),
      );
    }

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        title: Text(l10n.checkInVisiting(goal.title), style: const TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(l10n.checkInPrompt,
              style: HorizonType.serif(const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))),
          Gap.lg,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final m in Mood.values)
                _MoodChip(
                  mood: m,
                  selected: _mood == m,
                  accent: goal.accent,
                  onTap: () => setState(() => _mood = _mood == m ? null : m),
                ),
            ],
          ),
          Gap.lg,
          _Note(controller: _note, hint: l10n.checkInNoteHint),
          if (goal.unit != null) ...[
            Gap.lg,
            _ProgressField(controller: _progress, unit: goal.unit!, accent: goal.accent),
          ],
          Gap.lg,
          SwitchListTile(
            value: _keepMemory,
            onChanged: (v) => setState(() => _keepMemory = v),
            activeColor: goal.accent,
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.checkInKeepMemory, style: const TextStyle(fontSize: 15)),
          ),
          if (_keepMemory) ...[
            Gap.sm,
            _Note(controller: _memory, hint: l10n.checkInMemoryHint),
          ],
          Gap.xl,
          PrimaryButton(label: l10n.checkInComplete, onPressed: _complete),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.mood, required this.selected, required this.accent, required this.onTap});
  final Mood mood;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : HorizonColors.overlay,
          borderRadius: BorderRadius.circular(HorizonRadii.chip),
          border: Border.all(color: selected ? accent : HorizonColors.border),
        ),
        child: Text('${mood.glyph}  ${mood.label(AppLocalizations.of(context))}',
            style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

/// Optional "progress this visit" input, shown only for goals that defined a
/// measurement unit. Blank means the visit logs no progress.
class _ProgressField extends StatelessWidget {
  const _ProgressField({required this.controller, required this.unit, required this.accent});
  final TextEditingController controller;
  final String unit;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).checkInProgressLabel,
          style: const TextStyle(fontSize: 14, color: HorizonColors.textSecondary),
        ),
        Gap.sm,
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context).checkInProgressHint,
            hintStyle: const TextStyle(color: HorizonColors.textTertiary),
            prefixText: '+ ',
            prefixStyle: TextStyle(fontSize: 16, color: accent),
            suffixText: unit,
            suffixStyle: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary),
            filled: true,
            fillColor: HorizonColors.surface,
            contentPadding: const EdgeInsets.all(16),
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
              borderSide: BorderSide(color: accent),
            ),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: HorizonColors.textTertiary),
        filled: true,
        fillColor: HorizonColors.surface,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HorizonRadii.input),
          borderSide: const BorderSide(color: HorizonColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HorizonRadii.input),
          borderSide: const BorderSide(color: HorizonColors.border),
        ),
      ),
    );
  }
}
