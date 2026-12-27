import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// زر عريض: أخضر ممتلئ (الافتراضي) أو أبيض بحدود (outlined).
/// لو isLoading يظهر مؤشر دوران بدل النص، والزر يتعطل (ما ينضغط مرتين).
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool outlined;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    const textStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);
    final VoidCallback? action = isLoading ? null : onPressed;

    final Widget content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: outlined ? AppColors.teal : Colors.white,
            ),
          )
        : Text(label, style: textStyle);

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: outlined
          ? OutlinedButton(
              onPressed: action,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.tealDark,
                side: const BorderSide(color: AppColors.cardBorder, width: 1.5),
                shape: shape,
              ),
              child: content,
            )
          : FilledButton(
              onPressed: action,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                disabledBackgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                shape: shape,
              ),
              child: content,
            ),
    );
  }
}
