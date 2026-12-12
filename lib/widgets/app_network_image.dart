import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Картинка из сети с кэшем на диске (cached_network_image).
/// После первой загрузки картинка показывается и в режиме полёта.
/// Пока грузится — плейсхолдер, при ошибке — иконка «битой» картинки.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  /// В widget-тестах нет сети и плагинов кэша, поэтому тесты выключают загрузку
  /// и вместо картинки рисуется плейсхолдер.
  static bool loadImages = true;

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget placeholder() => Container(
          width: width,
          height: height,
          color: scheme.surfaceContainerHighest,
        );

    final Widget image = loadImages
        ? CachedNetworkImage(
            imageUrl: url,
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: const Duration(milliseconds: 200),
            placeholder: (context, _) => Container(
              width: width,
              height: height,
              color: scheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (context, _, _) => Container(
              width: width,
              height: height,
              color: scheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
            ),
          )
        : placeholder();

    return Semantics(label: semanticLabel, image: semanticLabel != null, child: image);
  }
}
