import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/app_colors.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';

class ShadcnDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    bool dismissible = true,
    Color? confirmColor,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          title,
          style: AppTypography.h3,
        ),
        content: content,
        actions: [
          if (cancelText != null)
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              child: Text(
                cancelText,
                style: AppTypography.buttonMedium.copyWith(color: AppColors.textSecondary),
              ),
            ),
          if (confirmText != null)
            ShadcnButton(
              text: confirmText,
              onPressed: onConfirm ?? () => Navigator.pop(context, true),
              variant: ShadcnButtonVariant.primary,
              height: 42,
            ),
        ],
      ),
    );
  }

  static Future<T?> showInput<T>({
    required BuildContext context,
    required String title,
    required List<Widget> fields,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
  }) {
    return show<T>(
      context: context,
      title: title,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: fields,
        ),
      ),
      confirmText: confirmText ?? 'Save',
      cancelText: cancelText ?? 'Cancel',
      onConfirm: onConfirm,
    );
  }
}

class ShadcnSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    double? height,
    bool dismissible = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.overlay,
      builder: (context) => Container(
        height: height,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.xxl),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
