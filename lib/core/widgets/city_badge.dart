import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';

class CityBadge extends StatelessWidget {
  const CityBadge({
    super.key,
    required this.cityName,
    this.stateName = '',
    this.compact = false,
  });

  final String cityName;
  final String stateName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = stateName.isNotEmpty && !compact
        ? '$cityName, $stateName'
        : cityName;

    return Tooltip(
      message: AppStrings.cityLockedTooltip,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Iconsax.location5,
              size: 15,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.darkNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Iconsax.lock_1,
              size: 13,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
