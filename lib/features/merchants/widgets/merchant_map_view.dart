import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/merchants/models/merchant.dart';

class MerchantMapView extends StatelessWidget {
  const MerchantMapView({
    super.key,
    required this.merchants,
    required this.selectedMerchantId,
    required this.onMerchantTap,
    required this.onClearFilters,
    this.onMerchantDetailTap,
    this.showSelectedMerchantCard = true,
    this.height,
  });

  final List<Merchant> merchants;
  final String? selectedMerchantId;
  final ValueChanged<Merchant> onMerchantTap;
  final VoidCallback onClearFilters;
  final ValueChanged<Merchant>? onMerchantDetailTap;
  final bool showSelectedMerchantCard;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final selectedMerchant = _selectedMerchant;
    final content = merchants.isEmpty
        ? _EmptyMapState(onClearFilters: onClearFilters)
        : Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: _initialCenter,
                  initialZoom: merchants.length > 1 ? 10 : 12,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'loyalty_app',
                  ),
                  MarkerClusterLayerWidget(
                    options: MarkerClusterLayerOptions(
                      maxClusterRadius: 48,
                      size: const Size(44, 44),
                      markers: merchants.map(_markerForMerchant).toList(),
                      builder: (context, markers) {
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.secondary,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            markers.length.toString(),
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        );
                      },
                    ),
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 16,
                top: 16,
                child: _MapBadge(count: merchants.length),
              ),
              if (showSelectedMerchantCard && selectedMerchant != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: _SelectedMerchantCard(
                    merchant: selectedMerchant,
                    onTap: () => onMerchantTap(selectedMerchant),
                    onDetailsTap: onMerchantDetailTap == null
                        ? null
                        : () => onMerchantDetailTap!(selectedMerchant),
                  ),
                ),
            ],
          );

    if (height != null) {
      return SizedBox(height: height, child: content);
    }

    return content;
  }

  Merchant? get _selectedMerchant {
    if (merchants.isEmpty) {
      return null;
    }

    if (selectedMerchantId == null) {
      return merchants.first;
    }

    for (final merchant in merchants) {
      if (merchant.id == selectedMerchantId) {
        return merchant;
      }
    }

    return merchants.first;
  }

  LatLng get _initialCenter {
    if (merchants.isEmpty) {
      return const LatLng(41.0082, 28.9784);
    }

    final latitudes = merchants.map((merchant) => merchant.latitude).toList();
    final longitudes = merchants.map((merchant) => merchant.longitude).toList();
    final centerLat = latitudes.reduce((a, b) => a + b) / latitudes.length;
    final centerLng = longitudes.reduce((a, b) => a + b) / longitudes.length;
    return LatLng(centerLat, centerLng);
  }

  Marker _markerForMerchant(Merchant merchant) {
    final isSelected = merchant.id == selectedMerchantId;
    return Marker(
      point: LatLng(merchant.latitude, merchant.longitude),
      width: 56,
      height: 56,
      child: GestureDetector(
        onTap: () => onMerchantTap(merchant),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.secondary
                : AppColors.primaryContainer,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.onSurface : AppColors.outline,
              width: 1,
            ),
          ),
          child: Icon(
            Icons.place_rounded,
            color: isSelected ? AppColors.onSecondary : AppColors.onSurface,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: Text(
        '$count merchants',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.onBackground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SelectedMerchantCard extends StatelessWidget {
  const _SelectedMerchantCard({
    required this.merchant,
    required this.onTap,
    required this.onDetailsTap,
  });

  final Merchant merchant;
  final VoidCallback onTap;
  final VoidCallback? onDetailsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Hero(
                tag: merchant.heroTag,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.secondary, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    merchant.initials,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      merchant.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      merchant.locationLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      merchant.earnRateLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDetailsTap != null)
                TextButton(
                  onPressed: onDetailsTap,
                  child: const Text('Details'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMapState extends StatelessWidget {
  const _EmptyMapState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.map_outlined,
            size: 56,
            color: AppColors.outline.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 16),
          Text(
            'No merchants to display',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Adjust your search to reveal partner locations.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onBackground),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onClearFilters,
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}
