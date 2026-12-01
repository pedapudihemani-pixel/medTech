import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/marketplace/marketplace_bloc.dart';
import '../../bloc/marketplace/marketplace_event.dart';
import '../../bloc/marketplace/marketplace_state.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';
import '../requirements/request_quote_sheet.dart';
import 'product_details_sheet.dart';

class MarketplaceScreen extends StatefulWidget {
  final AppState appState;
  final Function(int) onNavigateToTab;

  const MarketplaceScreen({
    super.key,
    required this.appState,
    required this.onNavigateToTab,
  });

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedSubcategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.appState.products.isEmpty || widget.appState.categories.isEmpty) {
        widget.appState.syncWithBackend();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openProductDetails(MedicalProduct product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: ProductDetailsSheet(
          product: product,
          appState: widget.appState,
        ),
      ),
    );
  }

  void _openRequestQuote(MedicalProduct product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestQuoteSheet(
        initialProduct: product,
        appState: widget.appState,
      ),
    );
  }

  void _clearAllFilters(BuildContext context) {
    setState(() {
      _selectedSubcategory = null;
      _searchController.clear();
    });
    context.read<MarketplaceBloc>().add(const FilterByCategoryEvent(null));
    context.read<MarketplaceBloc>().add(const SearchProductsEvent(''));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketplaceBloc, MarketplaceState>(
      builder: (context, marketplaceState) {
        final selectedCatId = marketplaceState.selectedCategoryId;
        ProductCategory? activeCategory;
        if (selectedCatId != null) {
          try {
            activeCategory = marketplaceState.categories.firstWhere((c) => c.id == selectedCatId);
          } catch (_) {
            activeCategory = null;
          }
        }

        // Available subcategories for the active category (or all if none selected)
        List<String> availableSubcategories = [];
        if (activeCategory != null) {
          availableSubcategories = activeCategory.subcategories;
        } else {
          for (final c in marketplaceState.categories) {
            availableSubcategories.addAll(c.subcategories);
          }
        }

        // Apply subcategory filter locally if chosen
        var products = marketplaceState.filteredProducts;
        if (_selectedSubcategory != null && _selectedSubcategory!.isNotEmpty && _selectedSubcategory != 'All subcategories') {
          final subQ = _selectedSubcategory!.toLowerCase();
          // Extract key words from subcategory e.g. "MRI", "CT", "Gloves"
          final keywords = subQ.split(RegExp(r'[\s\(\)/-]+')).where((w) => w.length > 2).toList();
          products = products.where((p) {
            final text = '${p.name} ${p.brand} ${p.description}'.toLowerCase();
            return keywords.any((k) => text.contains(k));
          }).toList();
        }

        final hasActiveFilters = selectedCatId != null ||
            (_selectedSubcategory != null && _selectedSubcategory != 'All subcategories') ||
            marketplaceState.searchQuery.isNotEmpty;

        return PopScope(
          canPop: !hasActiveFilters,
          onPopInvokedWithResult: (bool didPop, dynamic result) {
            if (didPop) return;
            if (hasActiveFilters) {
              _clearAllFilters(context);
            }
          },
          child: Scaffold(
            backgroundColor: AppTheme.lightBg,
          body: Column(
            children: [
              // ── 1. Search Bar Header ──
              _buildSearchBar(context, marketplaceState),

              // ── 2. Horizontal Category Strip (All, Manufacturing/Diagnostic, etc.) ──
              _buildCategoryPillStrip(context, marketplaceState),

              // ── 3. Subcategories & Filter Action Bar (Matching User Reference) ──
              _buildFilterSubcategoriesBar(
                context,
                marketplaceState,
                availableSubcategories,
                hasActiveFilters,
                products.length,
              ),

              // ── 4. 2-Column Square Product Grid ──
              Expanded(
                child: products.isEmpty
                    ? AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching medical supplies found',
                        message: 'Try adjusting your category, subcategory, or search query.',
                        buttonText: 'Clear All Filters',
                        onButtonPressed: () => _clearAllFilters(context),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          int crossAxisCount = 2;
                          double childAspectRatio = 0.73;

                          if (width > 1100) {
                            crossAxisCount = 4;
                            childAspectRatio = 0.82;
                          } else if (width > 750) {
                            crossAxisCount = 3;
                            childAspectRatio = 0.78;
                          } else if (width > 420) {
                            crossAxisCount = 2;
                            childAspectRatio = 0.74;
                          } else {
                            crossAxisCount = 2;
                            childAspectRatio = 0.70;
                          }

                          return GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: childAspectRatio,
                            ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return AppProductCard(
                                product: product,
                                onTap: () => _openProductDetails(product),
                                onRequestQuote: () => _openRequestQuote(product),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 1. SEARCH HEADER
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSearchBar(BuildContext context, MarketplaceState state) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
              onChanged: (val) {
                context.read<MarketplaceBloc>().add(SearchProductsEvent(val));
              },
              decoration: InputDecoration(
                hintText: 'Search CT scanners, monitors, PPE...',
                hintStyle: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate),
                prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.deepTeal),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderGrey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5),
                ),
                suffixIcon: state.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          context.read<MarketplaceBloc>().add(const SearchProductsEvent(''));
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: 'Post a requirement',
            child: InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => RequestQuoteSheet(appState: widget.appState),
              ),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.post_add_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 2. HORIZONTAL CATEGORY PILL STRIP (Exact UI from Reference Screenshot)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCategoryPillStrip(BuildContext context, MarketplaceState state) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 8),
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          _buildPill(
            label: 'All',
            isSelected: state.selectedCategoryId == null,
            onTap: () {
              setState(() => _selectedSubcategory = null);
              context.read<MarketplaceBloc>().add(const FilterByCategoryEvent(null));
            },
          ),
          ...state.categories.map((cat) {
            final isSelected = state.selectedCategoryId == cat.id;
            return _buildPill(
              label: cat.name,
              isSelected: isSelected,
              onTap: () {
                setState(() => _selectedSubcategory = null);
                context.read<MarketplaceBloc>().add(FilterByCategoryEvent(cat.id));
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.deepTeal : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF475569),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 3. SUBCATEGORIES & ACTION BAR (Products Dropdown, Subcategories Dropdown, Clear Filters)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildFilterSubcategoriesBar(
    BuildContext context,
    MarketplaceState state,
    List<String> subcategories,
    bool hasActiveFilters,
    int productCount,
  ) {
    final subcategoryOptions = ['All subcategories', ...subcategories];
    final currentSubValue = subcategoryOptions.contains(_selectedSubcategory)
        ? _selectedSubcategory!
        : 'All subcategories';

    return Container(
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Dropdown 1: Products & Sort Options (Aligned directly under "All" category pill)
            Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: state.sortBy != 'popular' ? AppTheme.deepTeal : const Color(0xFFCBD5E1),
                  width: 1.2,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.sortBy,
                  isDense: true,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.midnightNavy,
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
                  items: const [
                    DropdownMenuItem(value: 'popular', child: Text('Products & Popular')),
                    DropdownMenuItem(value: 'rating', child: Text('Top Rated')),
                    DropdownMenuItem(value: 'price_low', child: Text('Price: Low to High')),
                    DropdownMenuItem(value: 'price_high', child: Text('Price: High to Low')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      context.read<MarketplaceBloc>().add(SortCatalogEvent(val));
                    }
                  },
                ),
              ),
            ),
            // Dropdown 2: Subcategories (Only displayed when a specific category is selected; hidden on 'All')
            if (state.selectedCategoryId != null && subcategories.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: currentSubValue != 'All subcategories' ? AppTheme.deepTeal : const Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentSubValue,
                    isDense: true,
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: currentSubValue != 'All subcategories' ? AppTheme.deepTeal : AppTheme.darkSlate,
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
                    items: subcategoryOptions.map((sub) {
                      return DropdownMenuItem(
                        value: sub,
                        child: Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedSubcategory = val;
                      });
                    },
                  ),
                ),
              ),
            ],
            // Clear filters action
            if (hasActiveFilters) ...[
              const SizedBox(width: 12),
              InkWell(
                onTap: () => _clearAllFilters(context),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.close_rounded, size: 13, color: Color(0xFF0F766E)),
                      const SizedBox(width: 3),
                      Text(
                        'Clear filters',
                        style: GoogleFonts.manrope(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
