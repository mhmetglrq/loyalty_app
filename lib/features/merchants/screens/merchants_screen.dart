import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/error/failures.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/shimmer_loader.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';
import 'package:loyalty_app/features/merchants/providers/merchants_notifier.dart';
import 'package:loyalty_app/features/merchants/screens/merchant_detail_screen.dart';
import 'package:loyalty_app/features/merchants/widgets/merchant_list_view.dart';
import 'package:loyalty_app/features/merchants/widgets/merchant_map_view.dart';

class MerchantsScreen extends ConsumerStatefulWidget {
  const MerchantsScreen({super.key});

  @override
  ConsumerState<MerchantsScreen> createState() => _MerchantsScreenState();
}

class _MerchantsScreenState extends ConsumerState<MerchantsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref
        .read(merchantsFilterProvider.notifier)
        .updateQuery(_searchController.text);
  }

  void _openMerchantDetail(BuildContext context, Merchant merchant) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantDetailScreen(merchant: merchant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(merchantsNotifierProvider);
    final filterState = ref.watch(merchantsFilterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        title: Text(
          'Merchants',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.secondary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(merchantsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: asyncState.when(
          loading: () => _buildLoading(context),
          error: (error, stackTrace) {
            return _buildError(
              context,
              error is AppFailure ? error.message : error.toString(),
            );
          },
          data: (state) {
            final visibleMerchants = state.merchantsForFilter(
              query: filterState.query,
              city: filterState.selectedCity,
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final selectedMerchant =
                    state.selectedMerchant ??
                    (visibleMerchants.isNotEmpty
                        ? visibleMerchants.first
                        : state.merchants.firstOrNull);

                if (wide) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                _SearchAndFilters(
                                  controller: _searchController,
                                  cities: state.cities,
                                  selectedCity: filterState.selectedCity,
                                  onCitySelected: (city) => ref
                                      .read(merchantsFilterProvider.notifier)
                                      .selectCity(city),
                                  onClearFilters: () {
                                    ref
                                        .read(merchantsFilterProvider.notifier)
                                        .clear();
                                    _searchController.clear();
                                  },
                                ),
                                Expanded(
                                  child: MerchantListView(
                                    merchants: visibleMerchants,
                                    selectedMerchantId: selectedMerchant?.id,
                                    onMerchantTap: (merchant) {
                                      ref
                                          .read(
                                            merchantsNotifierProvider.notifier,
                                          )
                                          .selectMerchant(merchant.id);
                                    },
                                    onClearFilters: () {
                                      ref
                                          .read(
                                            merchantsFilterProvider.notifier,
                                          )
                                          .clear();
                                      _searchController.clear();
                                    },
                                    onMerchantDetailTap: (merchant) =>
                                        _openMerchantDetail(context, merchant),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: AppColors.outline,
                          ),
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                16,
                              ),
                              child: MerchantMapView(
                                merchants: visibleMerchants,
                                selectedMerchantId: selectedMerchant?.id,
                                onMerchantTap: (merchant) {
                                  ref
                                      .read(merchantsNotifierProvider.notifier)
                                      .selectMerchant(merchant.id);
                                },
                                onClearFilters: () {
                                  ref
                                      .read(merchantsFilterProvider.notifier)
                                      .clear();
                                  _searchController.clear();
                                },
                                onMerchantDetailTap: (merchant) =>
                                    _openMerchantDetail(context, merchant),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      _SearchAndFilters(
                        controller: _searchController,
                        cities: state.cities,
                        selectedCity: filterState.selectedCity,
                        onCitySelected: (city) => ref
                            .read(merchantsFilterProvider.notifier)
                            .selectCity(city),
                        onClearFilters: () {
                          ref.read(merchantsFilterProvider.notifier).clear();
                          _searchController.clear();
                        },
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: TabBar(
                          indicatorColor: AppColors.secondary,
                          labelColor: AppColors.onSurface,
                          unselectedLabelColor: AppColors.onBackground,
                          tabs: [
                            Tab(text: 'List'),
                            Tab(text: 'Map'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: TabBarView(
                          children: [
                            MerchantListView(
                              merchants: visibleMerchants,
                              selectedMerchantId: selectedMerchant?.id,
                              onMerchantTap: (merchant) {
                                ref
                                    .read(merchantsNotifierProvider.notifier)
                                    .selectMerchant(merchant.id);
                              },
                              onClearFilters: () {
                                ref
                                    .read(merchantsFilterProvider.notifier)
                                    .clear();
                                _searchController.clear();
                              },
                              onMerchantDetailTap: (merchant) =>
                                  _openMerchantDetail(context, merchant),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: MerchantMapView(
                                merchants: visibleMerchants,
                                selectedMerchantId: selectedMerchant?.id,
                                onMerchantTap: (merchant) {
                                  ref
                                      .read(merchantsNotifierProvider.notifier)
                                      .selectMerchant(merchant.id);
                                },
                                onClearFilters: () {
                                  ref
                                      .read(merchantsFilterProvider.notifier)
                                      .clear();
                                  _searchController.clear();
                                },
                                onMerchantDetailTap: (merchant) =>
                                    _openMerchantDetail(context, merchant),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        ShimmerCard(height: 72),
        SizedBox(height: 12),
        ShimmerCard(height: 140),
        SizedBox(height: 12),
        ShimmerCard(height: 140),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorBanner(title: 'Merchants failed to load', message: message),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(merchantsNotifierProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters({
    required this.controller,
    required this.cities,
    required this.selectedCity,
    required this.onCitySelected,
    required this.onClearFilters,
  });

  final TextEditingController controller;
  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onCitySelected;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Search merchants',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClearFilters,
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: cities.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                final selected = selectedCity == null;
                return FilterChip(
                  selected: selected,
                  label: const Text('All cities'),
                  onSelected: (_) => onCitySelected(null),
                );
              }

              final city = cities[index - 1];
              final selected = selectedCity == city;
              return FilterChip(
                selected: selected,
                label: Text(city),
                onSelected: (_) => onCitySelected(city),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

extension _FirstOrNullExtension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
