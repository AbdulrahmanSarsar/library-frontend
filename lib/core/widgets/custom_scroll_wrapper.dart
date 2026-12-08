import 'package:flutter/material.dart';

class CustomScrollWrapper extends StatefulWidget {
  final Widget child;
  final bool showScrollToTopButton; // خيار لإظهار زر العودة للأعلى

  const CustomScrollWrapper({
    super.key,
    required this.child,
    this.showScrollToTopButton = true,
  });

  @override
  State<CustomScrollWrapper> createState() => _CustomScrollWrapperState();
}

class _CustomScrollWrapperState extends State<CustomScrollWrapper> {
  // 1. تعريف المتحكم مرة واحدة هنا فقط
  final ScrollController _scrollController = ScrollController();
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    // مراقبة التمرير لإظهار زر الصعود للأعلى عند النزول لأسفل الصفحة
    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_showButton) {
        setState(() => _showButton = true);
      } else if (_scrollController.offset <= 300 && _showButton) {
        setState(() => _showButton = false);
      }
    });
  }

  // 2. التخلص من المتحكم تلقائياً عند إغلاق أي صفحة
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: widget.child,
          ),
        ),
        // زر عائم للعودة لأعلى الصفحة يظهر تلقائياً في كل الصفحات
        if (widget.showScrollToTopButton && _showButton)
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton.small(
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward),
            ),
          ),
      ],
    );
  }
}
