import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'star_formation_controller.dart';

/// Glassmorphic control panel for a [StarFormationController].
///
/// Reusable and self-updating: it listens to the controller and rebuilds when
/// the star's energy/stage changes. Title and subtitle are configurable so the
/// panel can be reused in different contexts.
class StarControlPanel extends StatelessWidget {
  const StarControlPanel({
    super.key,
    required this.controller,
    this.title = 'Dust → Blue Star',
    this.eyebrow = 'HORIZON DEMO',
    this.maxWidth = 420,
  });

  final StarFormationController controller;
  final String title;
  final String eyebrow;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final int percent = (controller.energy * 100).round();

        return Container(
          width: math.min(maxWidth, MediaQuery.of(context).size.width - 32),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0x94080E1E),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0x1AFFFFFF)),
                  boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Header(eyebrow: eyebrow, title: title, stage: controller.stage.label),
                    const SizedBox(height: 16),
                    _EnergyRow(
                      percent: percent,
                      targetEnergy: controller.targetEnergy,
                      onChanged: (v) => controller.setEnergy(v / 100),
                    ),
                    const SizedBox(height: 16),
                    _Actions(controller: controller),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.eyebrow, required this.title, required this.stage});

  final String eyebrow;
  final String title;
  final String stage;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 2.6,
                  color: Colors.lightBlue.shade100.withValues(alpha: 0.45),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0x1AFFFFFF),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            stage,
            style: TextStyle(fontSize: 12, color: Colors.lightBlue.shade50.withValues(alpha: 0.75)),
          ),
        ),
      ],
    );
  }
}

class _EnergyRow extends StatelessWidget {
  const _EnergyRow({required this.percent, required this.targetEnergy, required this.onChanged});

  final int percent;
  final double targetEnergy;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Energy', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.45))),
        const SizedBox(width: 12),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFFC9EDFF),
              inactiveTrackColor: const Color(0x33FFFFFF),
              thumbColor: const Color(0xFFC9EDFF),
              overlayColor: const Color(0x33C9EDFF),
              trackHeight: 3,
            ),
            child: Slider(min: 0, max: 100, value: (targetEnergy * 100).clamp(0, 100), onChanged: onChanged),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '$percent%',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.55)),
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.controller});

  final StarFormationController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PanelButton(
            label: 'Form Star',
            onPressed: controller.formStar,
            background: Colors.white,
            foreground: const Color(0xFF06111D),
            bold: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PanelButton(
            label: 'First Light',
            onPressed: controller.firstLight,
            background: const Color(0x1AFFFFFF),
            foreground: Colors.white,
            border: const Color(0x1AFFFFFF),
          ),
        ),
        const SizedBox(width: 12),
        _PanelButton(
          label: 'Reset',
          onPressed: controller.reset,
          background: const Color(0x0DFFFFFF),
          foreground: Colors.white.withValues(alpha: 0.75),
          border: const Color(0x1AFFFFFF),
        ),
      ],
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.border,
    this.bold = false,
  });

  final String label;
  final VoidCallback onPressed;
  final Color background;
  final Color foreground;
  final Color? border;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: border != null ? Border.all(color: border!) : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w600 : FontWeight.w500, color: foreground),
          ),
        ),
      ),
    );
  }
}
