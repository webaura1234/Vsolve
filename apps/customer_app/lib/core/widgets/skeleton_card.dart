// feature: core | layer: presentation

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Shimmer skeleton card — use instead of CircularProgressIndicator.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    this.height = 120,
    this.width,
    this.borderRadius = AppSpacing.radiusMd,
    super.key,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Grid of skeleton cards for loading states.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.itemHeight = 100,
    super.key,
  });

  final int itemCount;
  final int crossAxisCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSpacing.gridGap,
        mainAxisSpacing: AppSpacing.gridGap,
        childAspectRatio: 1.4,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => SkeletonCard(height: itemHeight),
    );
  }
}

/// Horizontal list skeleton for carousels.
class SkeletonHorizontalList extends StatelessWidget {
  const SkeletonHorizontalList({
    this.itemCount = 4,
    this.itemWidth = 160,
    this.itemHeight = 120,
    super.key,
  });

  final int itemCount;
  final double itemWidth;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: SkeletonCard(
            width: itemWidth,
            height: itemHeight,
          ),
        ),
      ),
    );
  }
}
