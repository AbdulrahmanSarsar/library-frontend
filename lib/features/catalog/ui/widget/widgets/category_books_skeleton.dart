import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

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
              itemBuilder: (_, __) => const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SkeletonBox(
                      width: double.infinity,
                      height: double.infinity,
                      radius: 22,
                    ),
                  ),
                  SizedBox(height: 10),
                  SkeletonBox(width: 120, height: 12, radius: 8),
                  SizedBox(height: 6),
                  SkeletonBox(width: 85, height: 10, radius: 8),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 55, height: 10, radius: 8),
                      SkeletonBox(width: 48, height: 10, radius: 8),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
