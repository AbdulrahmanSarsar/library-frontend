import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';
import 'package:library_app/core/widgets/list_cards_skeleton.dart';

class CategoryBooksSkeleton extends StatelessWidget {
  final bool showFilters;

  const CategoryBooksSkeleton({super.key, this.showFilters = true});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showFilters) ...[
              const Row(
                children: [
                  SkeletonBox(width: 92, height: 36, radius: 30),
                  SizedBox(width: 10),
                  SkeletonBox(width: 78, height: 36, radius: 30),
                  SizedBox(width: 10),
                  SkeletonBox(width: 72, height: 36, radius: 30),
                ],
              ),
              const SizedBox(height: 14),
              const SkeletonBox(width: 115, height: 12, radius: 8),
              const SizedBox(height: 14),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 16,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (_, _) => const BookCardSkeleton(),
            ),
          ],
        ),
      ),
    );
  }
}
