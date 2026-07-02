import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Where a star-travel transition begins: the tapped star's centre in screen
/// space, the viewport it was measured in, and its accent colour. Passed as the
/// route's `extra` so [starTravelPage] can fly the new screen in from that point.
class StarTravelOrigin {
  const StarTravelOrigin({required this.center, required this.viewport, required this.accent});

  final Offset center; // global logical px
  final Size viewport; // logical px the [center] was measured against
  final Color accent;
}

/// A page whose enter transition feels like flying up to a star: the incoming
/// screen starts as a tiny, bright point anchored at the tapped star and rushes
/// toward the viewer — scaling up from that point while fading in — as a warm
/// flare blooms and clears. Falls back to a plain scale-from-centre when no
/// [origin] is supplied (e.g. deep links).
CustomTransitionPage<T> starTravelPage<T>({
  required LocalKey key,
  required Widget child,
  StarTravelOrigin? origin,
}) {
  return CustomTransitionPage<T>(
    key: key,
    transitionDuration: const Duration(milliseconds: 620),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return _StarTravel(animation: animation, origin: origin, child: child);
    },
  );
}

class _StarTravel extends StatelessWidget {
  const _StarTravel({required this.animation, required this.origin, required this.child});

  final Animation<double> animation;
  final StarTravelOrigin? origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Eased "acceleration then settle" — slow to leave the star, fast approach,
    // gentle arrival.
    final travel = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubicEmphasized);
    // The bright flare that blooms early and clears before we arrive.
    final flare = CurvedAnimation(parent: animation, curve: const Interval(0.0, 0.55, curve: Curves.easeOut));

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        // Anchor for the zoom: the star's position, mapped into this layout's
        // fractional space. Centre-fallback for deep links.
        final o = origin;
        final Offset centerPx = o == null
            ? size.center(Offset.zero)
            : _rescale(o.center, o.viewport, size);
        final Alignment alignment = Alignment(
          (centerPx.dx / size.width) * 2 - 1,
          (centerPx.dy / size.height) * 2 - 1,
        );
        final Color accent = o?.accent ?? const Color(0xFFFFD56B);

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = travel.value;
            // Rush in from a distant point: start tiny at the star, arrive at 1.
            final scale = 0.04 + 0.96 * t;
            final f = flare.value;

            return Stack(
              fit: StackFit.expand,
              children: [
                // The new screen, scaled up from the star's position.
                Opacity(
                  opacity: Curves.easeIn.transform(t.clamp(0.0, 1.0)),
                  child: Transform.scale(
                    scale: scale,
                    alignment: alignment,
                    child: child,
                  ),
                ),
                // A warm flare that blooms at the star and clears as we arrive,
                // selling the "burst past the star's light" feeling.
                if (f > 0)
                  IgnorePointer(
                    child: Align(
                      alignment: alignment,
                      child: Transform.scale(
                        scale: 0.2 + f * 6.0,
                        child: Opacity(
                          opacity: (1 - f) * 0.9,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.9),
                                  accent.withValues(alpha: 0.6),
                                  accent.withValues(alpha: 0.0),
                                ],
                                stops: const [0.0, 0.4, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  /// Rescale a point measured in [from] into [to] (handles rotation-safe
  /// layout differences between the tap frame and the transition frame).
  Offset _rescale(Offset p, Size from, Size to) {
    if (from.width == 0 || from.height == 0) return to.center(Offset.zero);
    return Offset(p.dx / from.width * to.width, p.dy / from.height * to.height);
  }
}
