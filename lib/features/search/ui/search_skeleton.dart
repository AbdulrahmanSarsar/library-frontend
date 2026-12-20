import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

class SearchSkeleton extends StatelessWidget {
  const SearchSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 80, height: 14, radius: 8),
          const SizedBox(height: 10),
          const SkeletonBox(width: double.infinity, height: 64, radius: 20),
          const SizedBox(height: 18),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 60, height: 14, radius: 8),
              SkeletonBox(width: 50, height: 12, radius: 8),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(
            3,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SkeletonBox(
                width: double.infinity,
                height: 68,
                radius: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
