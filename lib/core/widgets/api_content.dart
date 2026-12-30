import 'package:flutter/material.dart';

import 'app_state_view.dart';

String apiLanguage(BuildContext context) =>
    Localizations.localeOf(context).languageCode;
String words(BuildContext context, String ar, String en) =>
    apiLanguage(context) == 'ar' ? ar : en;

class ApiContent<T> extends StatefulWidget {
  const ApiContent({
    super.key,
    required this.load,
    required this.loading,
    required this.builder,
  });
  final Future<T> Function(String) load;
  final Widget loading;
  final Widget Function(BuildContext, T, VoidCallback) builder;

  @override
  State<ApiContent<T>> createState() => _ApiContentState<T>();
}

class _ApiContentState<T> extends State<ApiContent<T>> {
  String? _language;
  late Future<T> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = apiLanguage(context);
    if (_language != language) {
      _language = language;
      _future = widget.load(language);
    }
  }

  void _reload() {
    final future = widget.load(_language!);
    setState(() {
      _future = future;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return widget.loading;
      }
      if (snapshot.hasError) {
        return AppStateView.error(context, onRetry: _reload);
      }
      return widget.builder(context, snapshot.data as T, _reload);
    },
  );
}
