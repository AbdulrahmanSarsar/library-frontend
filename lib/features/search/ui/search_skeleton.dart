import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

import '../../../core/widgets/list_cards_skeleton.dart';

class SearchSkeleton extends StatelessWidget {
  const SearchSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonBox(width: 80, height: 18, radius: 8),
        const SizedBox(height: 8),
        const SkeletonCard(
          radius: 22,
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              SkeletonBox(width: 42, height: 42, radius: 12),
              SizedBox(width: 12),
              Expanded(child: SkeletonLines()),
              SkeletonBox(width: 12, height: 16),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonBox(width: 60, height: 18),
            SkeletonBox(width: 65, height: 13),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SkeletonCard(
              radius: 22,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  SkeletonBox(width: 32, height: 44, radius: 5),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonLines()),
                  SizedBox(width: 8),
                  SkeletonBox(width: 54, height: 14),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
