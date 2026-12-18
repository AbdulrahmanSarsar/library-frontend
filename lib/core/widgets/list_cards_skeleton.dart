import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

class ListCardsSkeleton extends StatelessWidget {
  final int itemCount;
  final double cardHeight;

  const ListCardsSkeleton({
    super.key,
    this.itemCount = 3,
    this.cardHeight = 96,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) =>
            SkeletonBox(width: double.infinity, height: cardHeight, radius: 22),
      ),
    );
  }
}
