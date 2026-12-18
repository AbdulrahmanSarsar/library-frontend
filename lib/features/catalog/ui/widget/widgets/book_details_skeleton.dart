import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

class BookDetailsSkeleton extends StatelessWidget {
  const BookDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerEffect(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // غلاف الكتاب الكبير
            SkeletonBox(width: 240, height: 300, radius: 20),
            SizedBox(height: 16),
            // العنوان والمؤلف
            SkeletonBox(width: 170, height: 20, radius: 10),
            SizedBox(height: 8),
            SkeletonBox(width: 120, height: 14, radius: 8),
            SizedBox(height: 14),
            // كبسولة التصنيف
            SkeletonBox(width: 90, height: 32, radius: 30),
            SizedBox(height: 18),
            // البطاقات الثلاثة
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 72, radius: 22)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 72, radius: 22)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 72, radius: 22)),
              ],
            ),
            SizedBox(height: 20),
            // نبذة عن الكتاب
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SkeletonBox(width: 110, height: 16, radius: 8),
            ),
            SizedBox(height: 10),
            SkeletonBox(width: double.infinity, height: 12, radius: 6),
            SizedBox(height: 6),
            SkeletonBox(width: double.infinity, height: 12, radius: 6),
            SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SkeletonBox(width: 200, height: 12, radius: 6),
            ),
            SizedBox(height: 24),
            // زر الإضافة للسلة
            SkeletonBox(width: double.infinity, height: 54, radius: 28),
          ],
        ),
      ),
    );
  }
}
