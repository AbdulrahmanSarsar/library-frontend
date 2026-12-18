import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. بطاقة موعد الإرجاع القريب
          const SkeletonBox(width: double.infinity, height: 86, radius: 22),
          const SizedBox(height: 18),

          // 2. عنوان التصنيفات + الكبسولات
          const SkeletonBox(width: 90, height: 14, radius: 8),
          const SizedBox(height: 12),
          const Row(
            children: [
              SkeletonBox(width: 68, height: 36, radius: 25),
              SizedBox(width: 8),
              SkeletonBox(width: 74, height: 36, radius: 25),
              SizedBox(width: 8),
              SkeletonBox(width: 68, height: 36, radius: 25),
              SizedBox(width: 8),
              SkeletonBox(width: 72, height: 36, radius: 25),
            ],
          ),
          const SizedBox(height: 20),

          // 3. عنوان "متاح الآن" + "عرض الكل"
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 85, height: 14, radius: 8),
              SkeletonBox(width: 55, height: 12, radius: 8),
            ],
          ),
          const SizedBox(height: 12),

          // 4. صف بطاقات الكتب الأفقية
          SizedBox(
            height: 235,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => const SizedBox(
                width: 145,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 145, height: 155, radius: 20),
                    SizedBox(height: 8),
                    SkeletonBox(width: 110, height: 12, radius: 8),
                    SizedBox(height: 5),
                    SkeletonBox(width: 80, height: 10, radius: 8),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBox(width: 55, height: 10, radius: 8),
                        SkeletonBox(width: 40, height: 10, radius: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
