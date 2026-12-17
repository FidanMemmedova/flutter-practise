import 'package:material_ui/material_ui.dart';

/// Şəbəkədən şəkil: yüklənəndə yumşaq fade, xəta olanda ikon.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = Center(
      child: Icon(Icons.image_not_supported_outlined,
          color: colors.onSurfaceVariant),
    );

    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  child: child,
                );
              },
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

String productHeroTag(int id) => 'product-image-$id';

String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

String prettyCategory(String raw) {
  if (raw.isEmpty) return raw;
  final text = raw.replaceAll('-', ' ');
  return text[0].toUpperCase() + text.substring(1);
}
