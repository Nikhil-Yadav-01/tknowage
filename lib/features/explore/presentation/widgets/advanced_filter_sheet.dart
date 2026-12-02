// lib/CommonWidgets/advanced_filter_sheet.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/explore_filter.dart';
import '../../domain/models/search_filter_chip_data.dart';

enum FilterServiceType { rent, buy, both }

enum FilterBookCondition { all, newBook, likeNew, good, old, used }

class AdvancedFilterResult {
  final FilterServiceType serviceType;
  final RangeValues priceRange;
  final double distance;
  final FilterBookCondition condition;
  final bool availableNow;
  final bool cafePickup;
  final bool homeDelivery;

  const AdvancedFilterResult({
    required this.serviceType,
    required this.priceRange,
    required this.distance,
    required this.condition,
    required this.availableNow,
    required this.cafePickup,
    required this.homeDelivery,
  });

  factory AdvancedFilterResult.initial() {
    return const AdvancedFilterResult(
      serviceType: FilterServiceType.both,
      priceRange: RangeValues(0, 2000),
      distance: 20,
      condition: FilterBookCondition.all,
      availableNow: true,
      cafePickup: false,
      homeDelivery: false,
    );
  }

  AdvancedFilterResult copyWith({
    FilterServiceType? serviceType,
    RangeValues? priceRange,
    double? distance,
    FilterBookCondition? condition,
    bool? availableNow,
    bool? cafePickup,
    bool? homeDelivery,
  }) {
    return AdvancedFilterResult(
      serviceType: serviceType ?? this.serviceType,
      priceRange: priceRange ?? this.priceRange,
      distance: distance ?? this.distance,
      condition: condition ?? this.condition,
      availableNow: availableNow ?? this.availableNow,
      cafePickup: cafePickup ?? this.cafePickup,
      homeDelivery: homeDelivery ?? this.homeDelivery,
    );
  }
}

extension AdvancedFilterResultX on AdvancedFilterResult {
  ExploreFilter toExploreFilter() {
    return ExploreFilter(
      serviceType: switch (serviceType) {
        FilterServiceType.rent => ExploreServiceType.rent,
        FilterServiceType.buy => ExploreServiceType.buy,
        FilterServiceType.both => ExploreServiceType.both,
      },
      minPrice: priceRange.start,
      maxPrice: priceRange.end,
      maxDistance: distance,
      condition: switch (condition) {
        FilterBookCondition.all => ExploreBookCondition.all,
        FilterBookCondition.newBook => ExploreBookCondition.newBook,
        FilterBookCondition.likeNew => ExploreBookCondition.likeNew,
        FilterBookCondition.good => ExploreBookCondition.good,
        FilterBookCondition.old => ExploreBookCondition.old,
        FilterBookCondition.used => ExploreBookCondition.used,
      },
      availableNow: availableNow,
      cafePickup: cafePickup,
      homeDelivery: homeDelivery,
    );
  }

  List<SearchFilterChipData> toFilterChips() {
    final chips = <SearchFilterChipData>[];
    if (serviceType != FilterServiceType.both) {
      chips.add(
        SearchFilterChipData(
          id: 'service',
          label: switch (serviceType) {
            FilterServiceType.rent => 'Rent',
            FilterServiceType.buy => 'Buy',
            FilterServiceType.both => 'Rent & Buy',
          },
        ),
      );
    }
    if (priceRange.start > 0 || priceRange.end < 2000) {
      if (priceRange.start == 0) {
        chips.add(
          SearchFilterChipData(
            id: 'price',
            label: '< ₹${priceRange.end.round()}',
          ),
        );
      } else {
        chips.add(
          SearchFilterChipData(
            id: 'price',
            label: '₹${priceRange.start.round()} - ₹${priceRange.end.round()}',
          ),
        );
      }
    }
    if (distance < 20) {
      chips.add(
        SearchFilterChipData(
          id: 'distance',
          label: 'Within ${distance.round()} km',
        ),
      );
    }
    if (condition != FilterBookCondition.all) {
      chips.add(
        SearchFilterChipData(
          id: 'condition',
          label: switch (condition) {
            FilterBookCondition.all => 'All',
            FilterBookCondition.newBook => 'New',
            FilterBookCondition.likeNew => 'Like New',
            FilterBookCondition.good => 'Good',
            FilterBookCondition.old => 'Old',
            FilterBookCondition.used => 'Used',
          },
        ),
      );
    }
    if (availableNow) {
      chips.add(
        const SearchFilterChipData(
          id: 'available',
          label: 'Available Now',
        ),
      );
    }
    if (cafePickup) {
      chips.add(
        const SearchFilterChipData(
          id: 'pickup',
          label: 'Local Pickup',
        ),
      );
    }
    if (homeDelivery) {
      chips.add(
        const SearchFilterChipData(
          id: 'delivery',
          label: 'Home Delivery',
        ),
      );
    }
    return chips;
  }
}

Future<AdvancedFilterResult?> showAdvancedFilterSheet({
  required BuildContext context,
  AdvancedFilterResult? initialValue,
  int resultCount = 124,
  double minPrice = 0,
  double maxPrice = 2000,
  double maxDistance = 20,
}) {
  return showModalBottomSheet<AdvancedFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x55171C20),
    builder: (context) {
      return AdvancedFilterSheet(
        initialValue: initialValue ?? AdvancedFilterResult.initial(),
        resultCount: resultCount,
        minPrice: minPrice,
        maxPrice: maxPrice,
        maxDistance: maxDistance,
      );
    },
  );
}

class AdvancedFilterSheet extends StatefulWidget {
  final AdvancedFilterResult initialValue;
  final int resultCount;
  final double minPrice;
  final double maxPrice;
  final double maxDistance;

  const AdvancedFilterSheet({
    required this.initialValue,
    required this.resultCount,
    required this.minPrice,
    required this.maxPrice,
    required this.maxDistance,
    super.key,
  });

  @override
  State<AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<AdvancedFilterSheet> {
  Color get _primary => context.colors.primary;
  Color get _primaryContainer => context.colors.primaryContainer;
  Color get _background => context.theme.scaffoldBackgroundColor;
  Color get _surfaceContainerLow => context.colors.surfaceContainerLow;
  Color get _outlineVariant => context.colors.outlineVariant;
  Color get _onSurface => context.colors.onSurface;
  Color get _onSurfaceVariant => context.colors.onSurfaceVariant;
  Color get _outline => context.colors.outline;

  late AdvancedFilterResult _filter;

  @override
  void initState() {
    super.initState();

    _filter = widget.initialValue.copyWith(
      priceRange: RangeValues(
        widget.initialValue.priceRange.start.clamp(
          widget.minPrice,
          widget.maxPrice,
        ),
        widget.initialValue.priceRange.end.clamp(
          widget.minPrice,
          widget.maxPrice,
        ),
      ),
      distance: widget.initialValue.distance.clamp(0, widget.maxDistance),
    );
  }

  void _clearAll() {
    setState(() {
      _filter = AdvancedFilterResult(
        serviceType: FilterServiceType.both,
        priceRange: RangeValues(widget.minPrice, widget.maxPrice),
        distance: widget.maxDistance,
        condition: FilterBookCondition.all,
        availableNow: false,
        cafePickup: false,
        homeDelivery: false,
      );
    });
  }

  void _applyFilters() {
    AppNavigator.pop(context, _filter);
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.92),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Material(
            color: _background,
            child: Column(
              children: [
                _buildHandle(),
                _buildHeader(),
                const Divider(height: 1, color: Color(0x33BDC8D1)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildServiceType(),
                        const SizedBox(height: 30),
                        _buildPriceRange(),
                        const SizedBox(height: 30),
                        _buildDistance(),
                        const SizedBox(height: 30),
                        _buildCondition(),
                        const SizedBox(height: 30),
                        _buildAvailability(),
                        const SizedBox(height: 30),
                        _buildDeliveryOptions(),
                      ],
                    ),
                  ),
                ),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Container(
        width: 42,
        height: 5,
        decoration: BoxDecoration(
          color: _outlineVariant.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Filters',
              style: TextStyle(
                color: _onSurface,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              AppNavigator.pop(context);
            },
            icon: Icon(Icons.close_rounded, color: _onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceType() {
    return _FilterSection(
      title: 'Service Type',
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: FilterServiceType.values.map((type) {
            final bool selected = _filter.serviceType == type;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: selected ? context.colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  elevation: selected ? 1 : 0,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _filter = _filter.copyWith(serviceType: type);
                      });
                    },
                    borderRadius: BorderRadius.circular(11),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _serviceTypeLabel(type),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected ? _primary : _onSurfaceVariant,
                          fontSize: 14,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPriceRange() {
    return _FilterSection(
      titleWidget: Row(
        children: [
          Expanded(
            child: Text(
              'Price Range',
              style: TextStyle(
                color: _onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '₹${_filter.priceRange.start.round()}'
            ' - '
            '₹${_filter.priceRange.end.round()}',
            style: TextStyle(
              color: _primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primary,
              inactiveTrackColor: _outlineVariant.withValues(alpha: 0.35),
              thumbColor: Colors.white,
              overlayColor: _primary.withValues(alpha: 0.12),
              rangeThumbShape: const RoundRangeSliderThumbShape(
                enabledThumbRadius: 12,
                elevation: 4,
              ),
              trackHeight: 6,
            ),
            child: RangeSlider(
              values: _filter.priceRange,
              min: widget.minPrice,
              max: widget.maxPrice,
              divisions: (widget.maxPrice - widget.minPrice) ~/ 50,
              labels: RangeLabels(
                '₹${_filter.priceRange.start.round()}',
                '₹${_filter.priceRange.end.round()}',
              ),
              onChanged: (value) {
                setState(() {
                  _filter = _filter.copyWith(priceRange: value);
                });
              },
            ),
          ),
          Row(
            children: [
              Text(
                'Min ₹${widget.minPrice.round()}',
                style: TextStyle(
                  color: _outline,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Max ₹${widget.maxPrice.round()}+',
                style: TextStyle(
                  color: _outline,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDistance() {
    return _FilterSection(
      titleWidget: Row(
        children: [
          Expanded(
            child: Text(
              'Distance',
              style: TextStyle(
                color: _onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${_filter.distance.round()} km',
            style: TextStyle(
              color: _primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _primary,
              inactiveTrackColor: _outlineVariant.withValues(alpha: 0.35),
              thumbColor: Colors.white,
              overlayColor: _primary.withValues(alpha: 0.12),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 12,
                elevation: 4,
              ),
              trackHeight: 6,
            ),
            child: Slider(
              value: _filter.distance,
              min: 0,
              max: widget.maxDistance,
              divisions: widget.maxDistance.round(),
              label: '${_filter.distance.round()} km',
              onChanged: (value) {
                setState(() {
                  _filter = _filter.copyWith(distance: value);
                });
              },
            ),
          ),
          Row(
            children: [
              Text(
                '0 km',
                style: TextStyle(
                  color: _outline,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.maxDistance.round()} km',
                style: TextStyle(
                  color: _outline,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCondition() {
    return _FilterSection(
      title: 'Condition',
      child: Wrap(
        spacing: 9,
        runSpacing: 9,
        children: FilterBookCondition.values.map((condition) {
          final bool selected = _filter.condition == condition;

          return ChoiceChip(
            label: Text(_conditionLabel(condition)),
            selected: selected,
            showCheckmark: false,
            selectedColor: _primary.withValues(alpha: 0.1),
            backgroundColor: Colors.transparent,
            side: BorderSide(color: selected ? _primary : _outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            labelStyle: TextStyle(
              color: selected ? _primary : _onSurfaceVariant,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            onSelected: (_) {
              setState(() {
                _filter = _filter.copyWith(condition: condition);
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAvailability() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available Now',
                style: TextStyle(
                  color: _onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Show only books ready for pickup',
                style: TextStyle(color: _onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: _filter.availableNow,
          activeTrackColor: _primary,
          onChanged: (value) {
            setState(() {
              _filter = _filter.copyWith(availableNow: value);
            });
          },
        ),
      ],
    );
  }

  Widget _buildDeliveryOptions() {
    return _FilterSection(
      title: 'Delivery Options',
      child: Column(
        children: [
          _DeliveryOptionTile(
            value: _filter.cafePickup,
            title: 'Local Pickup',
            icon: Icons.storefront_outlined,
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(cafePickup: value);
              });
            },
          ),
          const SizedBox(height: 10),
          _DeliveryOptionTile(
            value: _filter.homeDelivery,
            title: 'Home Delivery',
            icon: Icons.local_shipping_outlined,
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(homeDelivery: value);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: context.appThemeColors.glassSurface,
              border: Border(
                top: BorderSide(
                  color: context.colors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: TextButton(
                      onPressed: _clearAll,
                      style: TextButton.styleFrom(
                        foregroundColor: _onSurfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Clear All',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_primaryContainer, _primary],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3335B6F6),
                            blurRadius: 16,
                            offset: Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _applyFilters,
                          borderRadius: BorderRadius.circular(14),
                          child: Center(
                            child: Text(
                              widget.resultCount > 0
                                  ? 'Show ${widget.resultCount} Results'
                                  : 'Apply Filters',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _serviceTypeLabel(FilterServiceType type) {
    switch (type) {
      case FilterServiceType.rent:
        return 'Rent';
      case FilterServiceType.buy:
        return 'Buy';
      case FilterServiceType.both:
        return 'Both';
    }
  }

  String _conditionLabel(FilterBookCondition condition) {
    switch (condition) {
      case FilterBookCondition.all:
        return 'Any';
      case FilterBookCondition.newBook:
        return 'New';
      case FilterBookCondition.likeNew:
        return 'Like New';
      case FilterBookCondition.good:
        return 'Good';
      case FilterBookCondition.old:
        return 'Old';
      case FilterBookCondition.used:
        return 'Used';
    }
  }
}

class _FilterSection extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget child;

  const _FilterSection({required this.child, this.title, this.titleWidget});

  @override
  Widget build(BuildContext context) {
    assert(title != null || titleWidget != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleWidget != null)
          titleWidget!
        else
          Text(
            title!,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _DeliveryOptionTile extends StatelessWidget {
  final bool value;
  final String title;
  final IconData icon;
  final ValueChanged<bool> onChanged;

  const _DeliveryOptionTile({
    required this.value,
    required this.title,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: () {
        onChanged(!value);
      },
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        child: Row(
          children: [
            Checkbox(
              value: value,
              activeColor: colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              onChanged: (newValue) {
                onChanged(newValue ?? false);
              },
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(icon, color: colors.onSurfaceVariant.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }
}
