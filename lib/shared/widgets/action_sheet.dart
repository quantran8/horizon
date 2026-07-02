import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A single choice inside a Horizon popup menu.
class HorizonAction<T> {
  const HorizonAction({
    required this.value,
    required this.label,
    this.icon,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool isDestructive;
}

/// A calm, premium popup menu anchored to the widget that opened it. It springs
/// open with a scale+fade from the corner nearest the anchor, over a translucent
/// blurred glass card — matching Horizon's "depth through light" language rather
/// than Material's flat dropdown.
///
/// Call this from an [IconButton]'s `onPressed`; it uses the button's own
/// [BuildContext] to locate the anchor. Returns the chosen value, or `null` if
/// dismissed.
Future<T?> showHorizonMenu<T>({
  required BuildContext context,
  required List<HorizonAction<T>> actions,
  double width = 240,
}) {
  final anchor = context.findRenderObject() as RenderBox?;
  final overlay = Overlay.of(context).context.findRenderObject() as RenderBox?;
  if (anchor == null || overlay == null) return Future.value(null);

  final anchorRect = anchor.localToGlobal(Offset.zero, ancestor: overlay) & anchor.size;
  final overlaySize = overlay.size;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 340),
    useRootNavigator: true,
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, _, __) {
      return _AnchoredMenu<T>(
        animation: animation,
        anchorRect: anchorRect,
        overlaySize: overlaySize,
        width: width,
        actions: actions,
      );
    },
  );
}

class _AnchoredMenu<T> extends StatelessWidget {
  const _AnchoredMenu({
    required this.animation,
    required this.anchorRect,
    required this.overlaySize,
    required this.width,
    required this.actions,
  });

  final Animation<double> animation;
  final Rect anchorRect;
  final Size overlaySize;
  final double width;
  final List<HorizonAction<T>> actions;

  @override
  Widget build(BuildContext context) {
    const margin = 8.0;
    const gap = 6.0;

    // Prefer aligning the menu's right edge to the anchor's right edge (menus
    // usually open from a trailing "more" button), clamped on-screen.
    var left = anchorRect.right - width;
    left = left.clamp(margin, overlaySize.width - width - margin);
    final top = anchorRect.bottom + gap;

    // Grow from the corner nearest the anchor so it feels attached to it.
    final anchoredRight = (anchorRect.center.dx > overlaySize.width / 2);
    final origin = Alignment(anchoredRight ? 1.0 : -1.0, -1.0);

    // Fade in early and quickly so the card never appears as a hard-edged box
    // mid-flight; the scale/slide then carry the motion the rest of the way.
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      reverseCurve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );

    // A gentle spring: a touch of overshoot that settles, rather than the sharp
    // snap of easeOutBack. Starts partway open so it never "pops" from nothing.
    final scaleCurve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final scale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: animation,
        curve: const _GentleSpring(),
        reverseCurve: Curves.easeInCubic,
      ),
    );

    // Slide up slightly into place for a soft "settling" feel.
    final slide = Tween<Offset>(begin: const Offset(0, -0.06), end: Offset.zero)
        .animate(scaleCurve);

    return Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          width: width,
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: ScaleTransition(
                scale: scale,
                alignment: origin,
                child: _MenuCard<T>(actions: actions),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A soft, critically-ish damped spring: rises smoothly, overshoots by only a
/// hair, and settles — the tactile feel iOS menus have, without the abrupt snap
/// of [Curves.easeOutBack].
class _GentleSpring extends Curve {
  const _GentleSpring();

  @override
  double transformInternal(double t) {
    const damping = 7.0; // higher = less bounce
    const frequency = 5.5; // radians; controls the single soft overshoot
    final envelope = math.exp(-damping * t);
    return 1 - envelope * math.cos(frequency * t);
  }
}

class _MenuCard<T> extends StatelessWidget {
  const _MenuCard({required this.actions});
  final List<HorizonAction<T>> actions;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HorizonRadii.input),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            decoration: BoxDecoration(
              color: HorizonColors.elevated.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(HorizonRadii.input),
              border: Border.all(color: HorizonColors.borderStrong),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const _Divider(),
                  _ActionTile<T>(action: actions[i]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionTile<T> extends StatelessWidget {
  const _ActionTile({required this.action});
  final HorizonAction<T> action;

  @override
  Widget build(BuildContext context) {
    final color = action.isDestructive ? HorizonColors.danger : HorizonColors.textPrimary;
    return _Pressable(
      onTap: () => Navigator.of(context, rootNavigator: true).pop(action.value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                action.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: action.isDestructive ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            if (action.icon != null) ...[
              const SizedBox(width: 12),
              Icon(action.icon, size: 19, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

/// A tap target that briefly highlights on press, mirroring native iOS rows.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: HorizonMotion.fast,
        color: _down ? HorizonColors.overlay : Colors.transparent,
        child: widget.child,
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: HorizonColors.border);
  }
}
