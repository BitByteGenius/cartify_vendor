import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (reduceMotion) {
      return RepaintBoundary(child: box);
    }
    return RepaintBoundary(
      child: Shimmer.fromColors(
        baseColor: AppColors.surfaceSubtle,
        highlightColor: AppColors.white,
        child: box,
      ),
    );
  }
}
