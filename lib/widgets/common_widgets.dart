import 'package:flutter/material.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';

void showActionSnackBar(
  BuildContext context,
  ActionResult result, {
  String successMessage = 'Copied to clipboard.',
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  switch (result) {
    case ActionSuccess():
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    case ActionError(:final message):
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.sosRedDark,
        ),
      );
  }
}

class NotSentWarningBanner extends StatelessWidget {
  final String description;

  const NotSentWarningBanner({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sosBannerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.sosBannerBorder, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.sosRedDark, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Not Sent Yet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.sosRedDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? AppColors.borderSubtle,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}