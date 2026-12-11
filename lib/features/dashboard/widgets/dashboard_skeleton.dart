import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 180, height: 22, radius: 8),
                    SizedBox(height: 8),
                    ShimmerBox(width: 130, height: 14, radius: 6),
                  ],
                ),
              ),
              ShimmerBox(width: 100, height: 32, radius: 10),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          for (var i = 0; i < 3; i++) ...[
            const Row(
              children: [
                Expanded(child: ShimmerBox(width: double.infinity, height: 96)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(width: double.infinity, height: 96)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          const ShimmerBox(width: double.infinity, height: 96),
          const SizedBox(height: AppSizes.lg),
          const ShimmerBox(width: double.infinity, height: 240),
          const SizedBox(height: AppSizes.md),
          const ShimmerBox(width: double.infinity, height: 180),
        ],
      ),
    );
  }
}
