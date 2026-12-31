import 'package:flutter/material.dart';
import 'package:library_app/core/widgets/shimmer_skeletons.dart';

import '../theme/app_colors.dart';

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: child,
  );
}

class BookCardSkeleton extends StatelessWidget {
  const BookCardSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const SkeletonCard(
    padding: EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SkeletonBox(
            width: double.infinity,
            height: double.infinity,
            radius: 18,
          ),
        ),
        SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 104, height: 13),
              SizedBox(height: 3),
              SkeletonBox(width: 80, height: 11),
              SizedBox(height: 4),
              SkeletonBox(width: 58, height: 11),
              SizedBox(height: 3),
              SkeletonBox(width: 75, height: 10),
            ],
          ),
        ),
      ],
    ),
  );
}

class SkeletonLines extends StatelessWidget {
  const SkeletonLines({super.key, this.third = false});
  final bool third;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SkeletonBox(height: 14, width: 125, radius: 6),
      const SizedBox(height: 5),
      const SkeletonBox(height: 12, width: 92, radius: 6),
      if (third) ...[
        const SizedBox(height: 5),
        const SkeletonBox(height: 10, width: 68, radius: 6),
      ],
    ],
  );
}

class OrdersCardsSkeleton extends StatelessWidget {
  const OrdersCardsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, _) => const SkeletonCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: SkeletonLines(third: true)),
                SizedBox(width: 8),
                SkeletonBox(width: 68, height: 24, radius: 20),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: AppColors.lightest, thickness: 1.5),
            ),
            Row(
              children: [
                SkeletonBox(width: 24, height: 36, radius: 6),
                SizedBox(width: 5),
                SkeletonBox(width: 24, height: 36, radius: 6),
                Spacer(),
                SkeletonBox(width: 75, height: 15),
                SizedBox(width: 6),
                SkeletonBox(width: 10, height: 14),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const SkeletonBox(width: 72, height: 14),
        const SizedBox(height: 8),
        for (int i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: SkeletonCard(
              radius: 22,
              padding: EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonCircle(size: 40),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonLines(third: true)),
                  SizedBox(width: 8),
                  SkeletonCircle(size: 8),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class BorrowingsSkeleton extends StatelessWidget {
  const BorrowingsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        const _ThreePills(),
        const SizedBox(height: 18),
        for (int i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SkeletonCard(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  SkeletonBox(width: 44, height: 58, radius: 10),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonLines()),
                  SkeletonCircle(size: 48),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 105),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const SkeletonCard(
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              SkeletonCircle(size: 54),
              SizedBox(width: 12),
              Expanded(child: SkeletonLines()),
              SkeletonBox(width: 40, height: 40),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(child: _StatSkeleton()),
            SizedBox(width: 12),
            Expanded(child: _StatSkeleton()),
          ],
        ),
        const SizedBox(height: 14),
        SkeletonCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < 6; i++)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: Row(
                    children: [
                      SkeletonBox(width: 36, height: 36),
                      SizedBox(width: 12),
                      Expanded(child: SkeletonLines()),
                      SkeletonBox(width: 12, height: 14),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SkeletonBox(height: 50, radius: 22),
      ],
    ),
  );
}

class _StatSkeleton extends StatelessWidget {
  const _StatSkeleton();
  @override
  Widget build(BuildContext context) => const SkeletonCard(
    radius: 22,
    padding: EdgeInsets.all(14),
    child: Row(
      children: [
        SkeletonBox(width: 40, height: 40),
        SizedBox(width: 10),
        Expanded(child: SkeletonLines()),
      ],
    ),
  );
}

class _ThreePills extends StatelessWidget {
  const _ThreePills();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: SkeletonBox(height: 38, radius: 25)),
      SizedBox(width: 8),
      Expanded(child: SkeletonBox(height: 38, radius: 25)),
      SizedBox(width: 8),
      Expanded(child: SkeletonBox(height: 38, radius: 25)),
    ],
  );
}

class StatisticsSkeleton extends StatelessWidget {
  const StatisticsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const _ThreePills(),
        const SizedBox(height: 18),
        const SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 100, height: 14),
              SizedBox(height: 6),
              SkeletonBox(width: 54, height: 30),
              SizedBox(height: 18),
              SizedBox(
                height: 135,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SkeletonBox(width: 34, height: 60),
                    SkeletonBox(width: 34, height: 105),
                    SkeletonBox(width: 34, height: 77),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 100, height: 15),
              for (int i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 90, height: 12),
                      SizedBox(height: 6),
                      SkeletonBox(height: 8, width: double.infinity),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _StatSkeleton(),
      ],
    ),
  );
}

class OrderDetailsSkeleton extends StatelessWidget {
  const OrderDetailsSkeleton({super.key});
  @override
  Widget build(BuildContext context) => ShimmerEffect(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const SkeletonCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: SkeletonLines()),
                  SkeletonBox(width: 68, height: 24, radius: 20),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: AppColors.lightest),
              ),
              Row(
                children: [
                  Expanded(child: SkeletonLines()),
                  SkeletonBox(width: 68, height: 24, radius: 20),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 110, height: 15),
              const SizedBox(height: 14),
              for (int i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SkeletonCircle(size: 14),
                      SizedBox(width: 12),
                      Expanded(child: SkeletonLines()),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 90, height: 15),
              SizedBox(height: 12),
              Row(
                children: [
                  SkeletonBox(width: 44, height: 58, radius: 8),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonLines()),
                  SkeletonBox(width: 54, height: 14),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
