import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/models/accent_palette.dart';
import '../../shared/providers/future_you_provider.dart';
import '../../shared/providers/goals_provider.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/star_glyph.dart';

/// A gentle, reflective flow to begin a new journey (spec §5.5). Steps:
/// what → why → future-you note → create star. No productivity/optimization
/// language.
class CreateGoalScreen extends ConsumerStatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  ConsumerState<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends ConsumerState<CreateGoalScreen> {
  final _pageController = PageController();
  final _title = TextEditingController();
  final _intention = TextEditingController();
  final _letter = TextEditingController();
  int _page = 0;
  int _accentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _title.dispose();
    _intention.dispose();
    _letter.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 3) {
      _pageController.nextPage(duration: HorizonMotion.normal, curve: Curves.easeOut);
    }
  }

  void _create() {
    final accent = AccentPalette.at(_accentIndex);
    final id = ref.read(goalsProvider.notifier).create(
          title: _title.text,
          intention: _intention.text,
          accent: accent,
        );
    if (_letter.text.trim().isNotEmpty) {
      ref.read(futureYouProvider.notifier).add(
            id,
            _letter.text,
            DateTime.now().add(const Duration(days: 30)),
          );
    }
    if (mounted) {
      context.pop();
      context.push('/goal/$id');
    }
  }

  @override
  Widget build(BuildContext context) {
    final canProceed = _title.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: HorizonColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                _Step(
                  prompt: 'What are you beginning?',
                  child: _Field(controller: _title, hint: 'Name this journey', onChanged: (_) => setState(() {})),
                ),
                _Step(
                  prompt: 'Why does this matter?',
                  child: _Field(
                    controller: _intention,
                    hint: 'The reason you carry this',
                    maxLines: 4,
                  ),
                ),
                _Step(
                  prompt: 'What would you like future you to remember?',
                  subtitle: 'Optional — a small letter, sealed for later.',
                  child: _Field(controller: _letter, hint: 'Dear future me…', maxLines: 4),
                ),
                _Step(
                  prompt: 'Choose your star',
                  child: _AccentPicker(
                    selected: _accentIndex,
                    onSelected: (i) => setState(() => _accentIndex = i),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: _page < 3
                ? PrimaryButton(
                    label: 'Continue',
                    onPressed: _page == 0 && !canProceed ? null : _next,
                  )
                : PrimaryButton(label: 'Create star', onPressed: _create),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.prompt, required this.child, this.subtitle});
  final String prompt;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.2)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: const TextStyle(fontSize: 14, color: HorizonColors.textTertiary)),
          ],
          Gap.xl,
          child,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.hint, this.maxLines = 1, this.onChanged});
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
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
                border: Border.all(
                  color: i == selected ? Colors.white : Colors.transparent,
                  width: 2,
                ),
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
