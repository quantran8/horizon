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
      child: Row(
        children: [
          for (int i = 0; i < segments.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: HorizonMotion.fast,
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? const Color(0x1FFFFFFF) : Colors.transparent,
                    borderRadius: BorderRadius.circular(HorizonRadii.chip),
                  ),
                  child: Text(
                    segments[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: i == selectedIndex ? FontWeight.w600 : FontWeight.w500,
                      color: i == selectedIndex ? HorizonColors.textPrimary : HorizonColors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
