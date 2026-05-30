import 'package:flutter/material.dart';

class ArticleViewer extends StatelessWidget {
  const ArticleViewer({
    required this.url,
    this.onLoaded,
    this.onError,
    this.reloadToken,
    super.key,
  });

  final String url;
  final VoidCallback? onLoaded;
  final ValueChanged<String>? onError;
  final Object? reloadToken;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Просмотр статьи недоступен на этой платформе: $url',
        textAlign: TextAlign.center,
      ),
    );
  }
}
