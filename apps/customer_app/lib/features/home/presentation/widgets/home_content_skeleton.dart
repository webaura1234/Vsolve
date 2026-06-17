// feature: home | layer: presentation

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton_card.dart';

/// Full home screen skeleton while data loads.
class HomeContentSkeleton extends StatelessWidget {
  const HomeContentSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: AppSpacing.md),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SkeletonCard(height: 150),
          ),
          SizedBox(height: AppSpacing.lg),
          SkeletonGrid(itemCount: 10, crossAxisCount: 5, itemHeight: 60),
          SizedBox(height: AppSpacing.lg),
          SkeletonHorizontalList(itemHeight: 130),
          SizedBox(height: AppSpacing.lg),
          SkeletonHorizontalList(itemHeight: 110),
        ],
      ),
    );
  }
}
