import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../widgets/fade_in_up.dart';
import '../widgets/product_image.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final sections = <Widget>[
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Chip(
            label: Text(prettyCategory(product.category)),
            visualDensity: VisualDensity.compact,
          ),
          if (product.brand != null)
            Chip(
              avatar: const Icon(Icons.verified_outlined, size: 16),
              label: Text(product.brand!),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      Text(
        product.title,
        style: theme.textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      _PriceRow(product: product),
      _RatingStars(rating: product.rating),
      _StockBar(stock: product.stock),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Təsvir',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
          ),
        ],
      ),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            stretch: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: _Gallery(product: product),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < sections.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: FadeInUp(index: i, child: sections[i]),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Şəkillər arasında sürüşdürmə + aşağıda animasiyalı nöqtələr.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images.isEmpty ? [product.thumbnail] : product.images;
    final colors = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (_, index) {
            final image = ProductImage(url: images[index], fit: BoxFit.contain);
            if (index != 0) return image;
            // Birinci şəkil kartdakı şəkillə Hero animasiyası ilə uçur.
            return Hero(
              tag: productHeroTag(product.id),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(url: product.thumbnail, fit: BoxFit.contain),
                  image,
                ],
              ),
            );
          },
        ),
        if (images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? colors.primary
                          : colors.onSurface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDiscount = product.discountPercentage >= 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Qiymət 0-dan real dəyərə qədər sayılır.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: product.price),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) => Text(
            formatPrice(value),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              formatPrice(product.oldPrice),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '-${product.discountPercentage.round()}%',
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.rating});

  final double rating;

  IconData _iconFor(int index) {
    final diff = rating - index;
    if (diff >= 0.75) return Icons.star_rounded;
    if (diff >= 0.25) return Icons.star_half_rounded;
    return Icons.star_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 5; i++)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 500 + i * 120),
            curve: Curves.elasticOut,
            builder: (_, value, child) =>
                Transform.scale(scale: value, child: child),
            child: Icon(_iconFor(i), color: Colors.amber, size: 26),
          ),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StockBar extends StatelessWidget {
  const _StockBar({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = stock == 0
        ? colors.error
        : stock < 10
            ? Colors.orange
            : colors.primary;
    final label = stock == 0
        ? 'Stokda yoxdur'
        : stock < 10
            ? 'Az qalıb: $stock ədəd'
            : 'Stokda: $stock ədəd';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.inventory_2_outlined, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0,
            end: (stock / 100).clamp(0.0, 1.0).toDouble(),
          ),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }
}
