// lib/CommonWidgets/advanced_filter_sheet.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

enum FilterServiceType {
  rent,
  buy,
  both,
}

enum FilterBookCondition {
  newBook,
  likeNew,
  good,
  used,
}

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
      serviceType: FilterServiceType.rent,
      priceRange: RangeValues(0, 2000),
      distance: 12,
      condition: FilterBookCondition.newBook,
      availableNow: true,
      cafePickup: true,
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
        initialValue:
        initialValue ?? AdvancedFilterResult.initial(),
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
  State<AdvancedFilterSheet> createState() =>
      _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState
    extends State<AdvancedFilterSheet> {
  static const Color _primary = AppColors.primary;
  static const Color _primaryContainer = AppColors.primaryLight;
  static const Color _background = AppColors.backgroundLight;
  static const Color _surfaceContainerLow = AppColors.surfaceContainerLow;
  static const Color _surfaceContainer = AppColors.surfaceContainer;
  static const Color _outlineVariant = AppColors.outlineVariant;
  static const Color _onSurface = AppColors.onSurface;
  static const Color _onSurfaceVariant = AppColors.onSurfaceVariant;
  static const Color _outline = AppColors.outline;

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
      distance: widget.initialValue.distance.clamp(
        0,
        widget.maxDistance,
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _filter = AdvancedFilterResult(
        serviceType: FilterServiceType.rent,
        priceRange: RangeValues(
          widget.minPrice,
          widget.maxPrice,
        ),
        distance: widget.maxDistance,
        condition: FilterBookCondition.newBook,
        availableNow: false,
        cafePickup: false,
        homeDelivery: false,
      );
    });
  }

  void _applyFilters() {
    Navigator.of(context).pop(_filter);
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight =
        MediaQuery.sizeOf(context).height;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: screenHeight * 0.92,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(32),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 14,
            sigmaY: 14,
          ),
          child: Material(
            color: _background,
            child: Column(
              children: [
                _buildHandle(),
                _buildHeader(),
                const Divider(
                  height: 1,
                  color: Color(0x33BDC8D1),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      120,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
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
      padding: const EdgeInsets.only(
        top: 12,
        bottom: 10,
      ),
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
      padding: const EdgeInsets.fromLTRB(
        20,
        4,
        12,
        14,
      ),
      child: Row(
        children: [
          const Expanded(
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
              Navigator.of(context).pop();
            },
            icon: const Icon(
              Icons.close_rounded,
              color: _onSurfaceVariant,
            ),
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
            final bool selected =
                _filter.serviceType == type;

            return Expanded(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 2),
                child: Material(
                  color: selected
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  elevation: selected ? 1 : 0,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _filter = _filter.copyWith(
                          serviceType: type,
                        );
                      });
                    },
                    borderRadius:
                    BorderRadius.circular(11),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                      child: Text(
                        _serviceTypeLabel(type),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected
                              ? _primary
                              : _onSurfaceVariant,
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
          const Expanded(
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
            style: const TextStyle(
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
              inactiveTrackColor:
              _outlineVariant.withValues(alpha: 0.35),
              thumbColor: Colors.white,
              overlayColor: _primary.withValues(alpha: 0.12),
              rangeThumbShape:
              const RoundRangeSliderThumbShape(
                enabledThumbRadius: 12,
                elevation: 4,
              ),
              trackHeight: 6,
            ),
            child: RangeSlider(
              values: _filter.priceRange,
              min: widget.minPrice,
              max: widget.maxPrice,
              divisions:
              (widget.maxPrice - widget.minPrice) ~/ 50,
              labels: RangeLabels(
                '₹${_filter.priceRange.start.round()}',
                '₹${_filter.priceRange.end.round()}',
              ),
              onChanged: (value) {
                setState(() {
                  _filter = _filter.copyWith(
                    priceRange: value,
                  );
                });
              },
            ),
          ),
          Row(
            children: [
              Text(
                'Min ₹${widget.minPrice.round()}',
                style: const TextStyle(
                  color: _outline,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Max ₹${widget.maxPrice.round()}+',
                style: const TextStyle(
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
          const Expanded(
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
            style: const TextStyle(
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
              inactiveTrackColor:
              _outlineVariant.withValues(alpha: 0.35),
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
                  _filter = _filter.copyWith(
                    distance: value,
                  );
                });
              },
            ),
          ),
          Row(
            children: [
              const Text(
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
                style: const TextStyle(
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
          final bool selected =
              _filter.condition == condition;

          return ChoiceChip(
            label: Text(_conditionLabel(condition)),
            selected: selected,
            showCheckmark: false,
            selectedColor: _primary.withValues(alpha: 0.1),
            backgroundColor: Colors.transparent,
            side: BorderSide(
              color: selected
                  ? _primary
                  : _outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            labelStyle: TextStyle(
              color:
              selected ? _primary : _onSurfaceVariant,
              fontSize: 14,
              fontWeight: selected
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            onSelected: (_) {
              setState(() {
                _filter = _filter.copyWith(
                  condition: condition,
                );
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
        const Expanded(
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
              SizedBox(height: 3),
              Text(
                'Show only books ready for pickup',
                style: TextStyle(
                  color: _onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: _filter.availableNow,
          activeTrackColor: _primary,
          onChanged: (value) {
            setState(() {
              _filter = _filter.copyWith(
                availableNow: value,
              );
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
            title: 'Café Pickup',
            icon: Icons.local_cafe_outlined,
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(
                  cafePickup: value,
                );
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
                _filter = _filter.copyWith(
                  homeDelivery: value,
                );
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
        filter: ImageFilter.blur(
          sigmaX: 16,
          sigmaY: 16,
        ),
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              14,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.86),
              border: const Border(
                top: BorderSide(
                  color: Color(0x4DBDC8D1),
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
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Clear All',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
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
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _primaryContainer,
                            _primary,
                          ],
                        ),
                        borderRadius:
                        BorderRadius.circular(14),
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
                        borderRadius:
                        BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _applyFilters,
                          borderRadius:
                          BorderRadius.circular(14),
                          child: Center(
                            child: Text(
                              'Show ${widget.resultCount} Results',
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
      case FilterBookCondition.newBook:
        return 'New';
      case FilterBookCondition.likeNew:
        return 'Like New';
      case FilterBookCondition.good:
        return 'Good';
      case FilterBookCondition.used:
        return 'Used';
    }
  }
}

class _FilterSection extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget child;

  const _FilterSection({
    required this.child,
    this.title,
    this.titleWidget,
  });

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
            style: const TextStyle(
              color: Color(0xFF3E4850),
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
    return InkWell(
      onTap: () {
        onChanged(!value);
      },
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 8,
        ),
        child: Row(
          children: [
            Checkbox(
              value: value,
              activeColor: const Color(0xFF00658E),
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
                style: const TextStyle(
                  color: Color(0xFF171C20),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              icon,
              color: const Color(0x663E4850),
            ),
          ],
        ),
      ),
    );
  }
}