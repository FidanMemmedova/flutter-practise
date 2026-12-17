import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/fade_in_up.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_grid.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const _pageSize = 20;
  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    mainAxisSpacing: 14,
    crossAxisSpacing: 14,
    childAspectRatio: 0.68,
  );

  final _scrollController = ScrollController();
  final List<Product> _products = [];

  int _total = 0;
  bool _isLoading = true; // ilk səhifə
  bool _isLoadingMore = false; // növbəti səhifələr
  bool _loadMoreFailed = false;
  String? _error;

  bool get _hasMore => _products.length < _total;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage(initial: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.extentAfter < 500) _loadNextPage();
  }

  Future<void> _loadFirstPage({bool initial = false}) async {
    if (!initial) {
      setState(() {
        _isLoading = true;
        _error = null;
        _loadMoreFailed = false;
      });
    }
    try {
      final page = await widget.api.fetchProducts(limit: _pageSize);
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(page.products);
        _total = page.total;
      });
      _fillScreenIfNeeded();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (_products.isEmpty) {
        setState(() => _error = e.message);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || _isLoadingMore || _loadMoreFailed || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final page = await widget.api
          .fetchProducts(skip: _products.length, limit: _pageSize);
      if (!mounted) return;
      setState(() {
        _products.addAll(page.products);
        _total = page.products.isEmpty ? _products.length : page.total;
      });
      _fillScreenIfNeeded();
    } on ApiException {
      if (mounted) setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  /// Böyük ekranda ilk səhifə ekranı doldurmursa, scroll olmur —
  /// ona görə növbəti səhifəni özümüz çağırırıq.
  void _fillScreenIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.position.maxScrollExtent <= 0) _loadNextPage();
    });
  }

  void _retryNextPage() {
    setState(() => _loadMoreFailed = false);
    _loadNextPage();
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => ProductDetailScreen(product: product),
        transitionsBuilder: (_, animation, __, child) {
          final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(opacity: curved, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Məhsullar',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _total == 0
                ? const SizedBox.shrink()
                : Padding(
                    key: ValueKey(_products.length),
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: Text('${_products.length} / $_total'),
                    ),
                  ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _products.isEmpty) {
      return const ShimmerGrid(key: ValueKey('loading'), gridDelegate: _gridDelegate);
    }
    if (_error != null && _products.isEmpty) {
      return _ErrorView(
        key: const ValueKey('error'),
        message: _error!,
        onRetry: _loadFirstPage,
      );
    }

    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: _loadFirstPage,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.builder(
              gridDelegate: _gridDelegate,
              itemCount: _products.length,
              itemBuilder: (_, index) {
                final product = _products[index];
                return FadeInUp(
                  key: ValueKey(product.id),
                  index: index,
                  child: ProductCard(
                    product: product,
                    onTap: () => _openDetail(product),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter()),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final Widget child;
    if (_isLoadingMore) {
      child = const SizedBox.square(
        key: ValueKey('more'),
        dimension: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else if (_loadMoreFailed) {
      child = TextButton.icon(
        key: const ValueKey('failed'),
        onPressed: _retryNextPage,
        icon: const Icon(Icons.refresh),
        label: const Text('Yüklənmədi — yenidən cəhd et'),
      );
    } else if (!_hasMore) {
      child = Text(
        'Bütün məhsullar yükləndi',
        key: const ValueKey('end'),
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    } else {
      child = const SizedBox(key: ValueKey('idle'), height: 28);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: child,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Icon(Icons.wifi_off_rounded,
                  size: 72, color: theme.colorScheme.error),
            ),
            const SizedBox(height: 16),
            Text('Nəsə səhv getdi', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Yenidən cəhd et'),
            ),
          ],
        ),
      ),
    );
  }
}
