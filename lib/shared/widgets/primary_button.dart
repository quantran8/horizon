import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// White primary action button (design.md: height 56, radius 20, dark text).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: enabled ? Colors.white : HorizonColors.overlay,
        borderRadius: BorderRadius.circular(HorizonRadii.button),
        child: InkWell(
          borderRadius: BorderRadius.circular(HorizonRadii.button),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: enabled ? const Color(0xFF06111D) : HorizonColors.textDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent secondary action (white 8% fill, thin border).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(HorizonRadii.button),
        child: InkWell(
          borderRadius: BorderRadius.circular(HorizonRadii.button),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(HorizonRadii.button),
              border: Border.all(color: HorizonColors.border),
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
