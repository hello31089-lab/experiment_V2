// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ArticleViewer extends StatefulWidget {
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
  State<ArticleViewer> createState() => _ArticleViewerState();
}

class _ArticleViewerState extends State<ArticleViewer> {
  html.IFrameElement? _iframe;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ArticleViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) {
      final iframe = _iframe;
      if (iframe != null) {
        iframe.src = widget.url;
      }
    }
  }

  void _onElementCreated(Object element) {
    final iframe = element as html.IFrameElement;
    iframe
      ..src = widget.url
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'block'
      ..allow = 'fullscreen';

    iframe.onLoad.listen((_) {
      widget.onLoaded?.call();
    });

    _iframe = iframe;
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'iframe',
      isVisible: true,
      hitTestBehavior: PlatformViewHitTestBehavior.opaque,
      onElementCreated: _onElementCreated,
    );
  }
}
