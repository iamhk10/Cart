import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/product_card.dart';

class SearchArgs {
  const SearchArgs({
    this.query = '',
    this.categoryId,
    this.sort = SortOption.relevance,
  });

  final String query;
  final String? categoryId;
  final SortOption sort;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.args = const SearchArgs()});

  final SearchArgs args;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Duration _debounceDelay = Duration(milliseconds: 350);

  late final TextEditingController _controller =
      TextEditingController(text: widget.args.query);
  late String _query = widget.args.query;
  late SortOption _sort = widget.args.sort;
  late ProductFilter _filter = ProductFilter(
    categories: <String>{?widget.args.categoryId},
  );
  Timer? _debounce;

  /// Results show once there is a query, filter or non-default sort.
  bool get _browsing =>
      _query.trim().isNotEmpty ||
      _filter.activeCount > 0 ||
      _sort != SortOption.relevance;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () => setState(() => _query = value));
    setState(() {}); // Refresh the clear button at once.
  }

  void _run(String value) {
    _debounce?.cancel();
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    context.read<ProductProvider>().addRecentSearch(value);
    FocusScope.of(context).unfocus();
    setState(() => _query = value);
  }

  void _reset() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _filter = const ProductFilter();
      _sort = SortOption.relevance;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProductProvider products = context.watch<ProductProvider>();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          key: const Key('search-field'),
          controller: _controller,
          autofocus: !_browsing,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: _run,
          decoration: InputDecoration(
            hintText: 'Search products and brands',
            suffixIcon: _controller.text.isEmpty
                ? const Icon(Icons.search)
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _debounce?.cancel();
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
        actions: const <Widget>[CartIconButton()],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _toolbar(),
            const Divider(height: 1),
            Expanded(
              child: _browsing ? _results(products) : _discover(products),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CartSummaryBar(safeBottom: true),
    );
  }

  Widget _toolbar() {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextButton.icon(
            onPressed: () async {
              final SortOption? picked = await showSortSheet(context, _sort);
              if (picked != null && mounted) setState(() => _sort = picked);
            },
            icon: const Icon(Icons.swap_vert),
            label: Text(
              _sort == SortOption.relevance ? 'Sort' : _sort.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Expanded(
          child: TextButton.icon(
            onPressed: () async {
              final ProductFilter? picked =
                  await showFilterSheet(context, _filter);
              if (picked != null && mounted) setState(() => _filter = picked);
            },
            icon: const Icon(Icons.tune),
            label: Text(
              _filter.activeCount == 0
                  ? 'Filter'
                  : 'Filter (${_filter.activeCount})',
            ),
          ),
        ),
      ],
    );
  }

  /// Suggestions, recent and trending searches.
  Widget _discover(ProductProvider products) {
    final List<String> suggestions = products.suggestions(_controller.text);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        for (final String s in suggestions)
          ListTile(
            leading: const Icon(Icons.north_west),
            title: Text(s),
            onTap: () => _run(s),
          ),
        if (products.recentSearches.isNotEmpty) ...<Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text('Recent searches',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              TextButton(
                onPressed: products.clearRecentSearches,
                child: const Text('Clear'),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            children: <Widget>[
              for (final String s in products.recentSearches)
                InputChip(
                  avatar: const Icon(Icons.history, size: 16),
                  label: Text(s),
                  onPressed: () => _run(s),
                  onDeleted: () => products.removeRecentSearch(s),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const Text('Trending', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          children: <Widget>[
            for (final String s in AppConstants.trendingSearches)
              ActionChip(
                avatar: const Icon(Icons.trending_up, size: 16),
                label: Text(s),
                onPressed: () => _run(s),
              ),
          ],
        ),
      ],
    );
  }

  Widget _results(ProductProvider products) {
    final List<Product> list =
        products.search(_query, filter: _filter, sort: _sort);
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No results found',
        message: 'Try another word or remove some filters.',
        actionLabel: 'Reset search',
        onAction: _reset,
      );
    }
    return GridView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: kProductGridDelegate,
      itemCount: list.length,
      itemBuilder: (BuildContext context, int i) =>
          ProductCard(list[i], key: ValueKey<String>(list[i].id)),
    );
  }
}
