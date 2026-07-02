import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// A calm pill segmented control (Journey | Dashboard, dashboard tabs, etc.).
class HorizonSegmentedControl extends StatelessWidget {
  const HorizonSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: HorizonColors.overlay,
        borderRadius: BorderRadius.circular(HorizonRadii.chip),
        border: Border.all(color: HorizonColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = segments.length;
          final thumbWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              // The sliding thumb — glides between segments like iOS.
              Positioned.fill(
                child: AnimatedAlign(
                  duration: HorizonMotion.normal,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(count == 1 ? 0 : (selectedIndex / (count - 1)) * 2 - 1, 0),
                  child: Container(
                    width: thumbWidth,
                    decoration: BoxDecoration(
                      color: const Color(0x1FFFFFFF),
                      borderRadius: BorderRadius.circular(HorizonRadii.chip),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(i),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: AnimatedDefaultTextStyle(
                            duration: HorizonMotion.fast,
                            curve: Curves.easeOut,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: i == selectedIndex ? FontWeight.w600 : FontWeight.w500,
                              color: i == selectedIndex ? HorizonColors.textPrimary : HorizonColors.textTertiary,
                            ),
                            child: Text(segments[i], textAlign: TextAlign.center),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
