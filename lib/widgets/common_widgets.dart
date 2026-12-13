import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';

void showActionSnackBar(
  BuildContext context,
  ActionResult result, {
  String successMessage = 'Copied.',
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final p = AppPalette.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  final snackAction = (actionLabel != null && onAction != null)
      ? SnackBarAction(
          label: actionLabel,
          textColor: Colors.white,
          onPressed: onAction,
        )
      : null;

  switch (result) {
    case ActionSuccess():
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: p.textPrimary,
          duration: const Duration(seconds: 3),
          content: Text(
            successMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: p.cardBg,
            ),
          ),
          action: snackAction,
        ),
      );
    case ActionError(:final message):
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: p.sosRed,
          duration: const Duration(seconds: 3),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          action: snackAction,
        ),
      );
  }
}

class GpsToggleCard extends StatelessWidget {
  final bool includeGps;
  final LocationResult locationResult;
  final ValueChanged<bool> onToggle;
  final VoidCallback onRetry;
  final String? fallbackAddress;

  const GpsToggleCard({
    super.key,
    required this.includeGps,
    required this.locationResult,
    required this.onToggle,
    required this.onRetry,
    this.fallbackAddress,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isLoading = includeGps && locationResult is LocationLoading;
    final isAvailable = includeGps && locationResult is LocationAvailable;
    final isUnavailable = locationResult is LocationUnavailable;

    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.my_location_rounded,
                color: p.primaryDark,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Include GPS Location',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: includeGps,
                onChanged: (val) {
                  HapticFeedback.selectionClick();
                  onToggle(val);
                },
              ),
            ],
          ),
          if (isLoading) ...[
            const SizedBox(height: 6),
            Text(
              'Finding GPS...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: p.textSecondary,
              ),
            ),
          ] else if (isAvailable) ...[
            const SizedBox(height: 6),
            Text(
              (locationResult as LocationAvailable).toPlainText(),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: p.primaryDark,
              ),
            ),
          ] else if (isUnavailable) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    (locationResult as LocationUnavailable).reason,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: p.amberText,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onRetry();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text(
                    'Retry',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text(
              'Turn on to attach live coordinates.',
              style: TextStyle(fontSize: 15, color: p.textSecondary),
            ),
          ],
          if (fallbackAddress != null && fallbackAddress!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Address: $fallbackAddress',
              style: TextStyle(
                fontSize: 15,
                color: p.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NotSentWarningBanner extends StatelessWidget {
  final String description;

  const NotSentWarningBanner({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: p.sosBannerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.sosBannerBorder, width: 2),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: p.sosBannerText,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: p.sosBannerText,
                height: 1.3,
              ),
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
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? p.borderSubtle,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }
}

class SelectableOptionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const SelectableOptionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: selected ? p.primarySoftBg : p.cardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? p.primarySoftBorder : p.borderSubtle,
              width: selected ? 2.5 : 1.5,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 26,
                  color: selected ? p.primaryDark : p.textSecondary,
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: selected ? p.primaryDark : p.textPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 15,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 28,
                color: selected ? p.primaryDark : p.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}