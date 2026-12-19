import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/confirm_location_state.dart';
import 'providers/confirm_location_controller.dart';
import 'providers/saved_addresses_controller.dart';
import 'widgets/address_form_field.dart';
import 'widgets/confirm_location_header.dart';
import 'widgets/confirm_location_loading_skeleton.dart';
import 'widgets/confirm_location_map.dart';
import 'widgets/confirm_location_top_bar.dart';
import 'widgets/location_search_bar.dart';
import 'widgets/map_circle_button.dart';
import 'widgets/save_address_button.dart';

class ConfirmLocationScreen extends ConsumerStatefulWidget {
  final String? initialAddress;
  final double? initialLatitude;
  final double? initialLongitude;
  final bool isPickerMode;

  const ConfirmLocationScreen({
    super.key,
    this.initialAddress,
    this.initialLatitude,
    this.initialLongitude,
    this.isPickerMode = false,
  });

  @override
  ConsumerState<ConfirmLocationScreen> createState() =>
      _ConfirmLocationScreenState();
}

class _ConfirmLocationScreenState extends ConsumerState<ConfirmLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final MapController _mapController = MapController();
  double _zoom = 15.5;
  bool _redirectedGuest = false;
  bool _didSeedInitialCoords = false;
  bool _alsoSaveToAccount = false;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flatController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    _flatController.dispose();
    _floorController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  void _syncCityAndPostalControllers(
    ConfirmLocationState? previous,
    ConfirmLocationState next,
  ) {
    if (previous?.city != next.city) {
      _cityController.text = next.city;
    }
    if (previous?.postalCode != next.postalCode) {
      _postalCodeController.text = next.postalCode;
    }
  }

  void _moveMapTo(double latitude, double longitude) {
    double zoom = _zoom;
    try {
      zoom = _mapController.camera.zoom;
      _mapController.move(LatLng(latitude, longitude), zoom);
    } catch (_) {
      // Map controller may not be attached yet in unit tests.
    }
    ref
        .read(confirmLocationControllerProvider(widget.initialAddress).notifier)
        .updateCoordinates(latitude, longitude);
  }

  Future<void> _saveAddress(ConfirmLocationState data) async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(
      confirmLocationControllerProvider(widget.initialAddress).notifier,
    );

    try {
      final liveCenter = _mapController.camera.center;
      if ((liveCenter.latitude - data.latitude).abs() > 0.00005 ||
          (liveCenter.longitude - data.longitude).abs() > 0.00005) {
        await controller.updateCoordinates(
          liveCenter.latitude,
          liveCenter.longitude,
        );
      }
    } catch (_) {
      // Map controller may not be initialized in synthetic widget tests.
    }

    controller.updateFlat(_flatController.text);
    controller.updateFloor(_floorController.text);
    controller.updateLandmark(_landmarkController.text);
    if (_cityController.text.trim().isNotEmpty) {
      controller.updateCity(_cityController.text.trim());
    }
    if (_postalCodeController.text.trim().isNotEmpty) {
      controller.updatePostalCode(_postalCodeController.text.trim());
    }

    try {
      final result = await controller.submitAddress();
      if (result == null || !mounted) return;
      if (widget.isPickerMode && (_alsoSaveToAccount || data.isDefault)) {
        final savedController =
            ref.read(savedAddressesControllerProvider.notifier);
        final saved = await savedController.addFromMap(result);
        if (!mounted) return;
        if (saved == null) {
          context.showErrorSnackBar(
            savedController.lastErrorMessage ??
                'Could not save address to Saved Addresses.',
          );
          return;
        }
      }
      if (mounted) {
        AppNavigator.pop(context, result);
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Failed to save address: ${e.toString()}');
      }
    }
  }

  Future<void> _handleLiveLocation() async {
    final controller = ref.read(
      confirmLocationControllerProvider(widget.initialAddress).notifier,
    );
    try {
      final detected = await controller.fetchLiveLocation();
      if (mounted) {
        if (detected.isNotEmpty) {
          _searchController.text = detected;
          context.showSuccessSnackBar('Detected current location: $detected');
        } else {
          context.showInfoSnackBar('Live location requires GPS integration');
        }
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Could not fetch live location.');
      }
    }
  }

  void _toggleSatelliteView(bool isSatellite) {
    ref
        .read(confirmLocationControllerProvider(widget.initialAddress).notifier)
        .toggleSatelliteView();
    context.showInfoSnackBar(
      'Map layer preview: ${!isSatellite ? "Satellite" : "Standard"}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest && !_redirectedGuest) {
      _redirectedGuest = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppNavigator.toLogin(context);
      });
    }

    ref.listen<AsyncValue<ConfirmLocationState>>(
      confirmLocationControllerProvider(widget.initialAddress),
      (previous, next) {
        final data = next.valueOrNull;
        if (data == null) return;
        if (!_didSeedInitialCoords &&
            widget.initialLatitude != null &&
            widget.initialLongitude != null &&
            (widget.initialLatitude!.abs() > 0.0001 ||
                widget.initialLongitude!.abs() > 0.0001)) {
          _didSeedInitialCoords = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref
                .read(
                  confirmLocationControllerProvider(widget.initialAddress)
                      .notifier,
                )
                .seedInitialLocation(
                  latitude: widget.initialLatitude!,
                  longitude: widget.initialLongitude!,
                  address: widget.initialAddress,
                );
            try {
              _mapController.move(
                LatLng(widget.initialLatitude!, widget.initialLongitude!),
                _zoom,
              );
            } catch (_) {}
          });
        }
        _syncCityAndPostalControllers(previous?.valueOrNull, data);
      },
    );

    final state =
        ref.watch(confirmLocationControllerProvider(widget.initialAddress));
    final screenHeight = MediaQuery.sizeOf(context).height;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: AsyncStateView<ConfirmLocationState>(
          value: state,
          onRetry: () => ref
              .read(
                confirmLocationControllerProvider(widget.initialAddress)
                    .notifier,
              )
              .refresh(),
          loading: const ConfirmLocationLoadingSkeleton(),
          builder: (data) {
            if (!_didSeedInitialCoords &&
                widget.initialLatitude != null &&
                widget.initialLongitude != null &&
                (widget.initialLatitude!.abs() > 0.0001 ||
                    widget.initialLongitude!.abs() > 0.0001)) {
              _didSeedInitialCoords = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                ref
                    .read(
                      confirmLocationControllerProvider(widget.initialAddress)
                          .notifier,
                    )
                    .seedInitialLocation(
                      latitude: widget.initialLatitude!,
                      longitude: widget.initialLongitude!,
                      address: widget.initialAddress,
                    );
                try {
                  _mapController.move(
                    LatLng(widget.initialLatitude!, widget.initialLongitude!),
                    _zoom,
                  );
                } catch (_) {}
              });
            }
            return Stack(
              children: [
                Positioned.fill(
                  child: ConfirmLocationMap(
                    latitude: data.latitude,
                    longitude: data.longitude,
                    zoom: _zoom,
                    isSatellite: data.isSatelliteView,
                    mapController: _mapController,
                    onZoomChanged: (z) => _zoom = z,
                    onTap: _moveMapTo,
                    onCenterChanged: (lat, lng) {
                      ref
                          .read(
                            confirmLocationControllerProvider(
                              widget.initialAddress,
                            ).notifier,
                          )
                          .updateCoordinates(lat, lng);
                    },
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ConfirmLocationTopBar(
                    onBack: () => AppNavigator.maybePop(context),
                    onAddLocation: () =>
                        context.showInfoSnackBar('Drag the map to position pin'),
                  ),
                ),
                Positioned(
                  top: 68,
                  left: 20,
                  right: 20,
                  child: LocationSearchBar(
                    controller: _searchController,
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        ref
                            .read(
                              confirmLocationControllerProvider(
                                widget.initialAddress,
                              ).notifier,
                            )
                            .searchAddress(value.trim());
                      }
                    },
                  ),
                ),
                Positioned(
                  right: 20,
                  top: screenHeight * 0.30,
                  child: Column(
                    children: [
                      MapCircleButton(
                        icon: Icons.my_location,
                        onTap: _handleLiveLocation,
                        size: 50,
                      ),
                      const SizedBox(height: 14),
                      MapCircleButton(
                        icon: Icons.layers_outlined,
                        onTap: () =>
                            _toggleSatelliteView(data.isSatelliteView),
                        size: 50,
                      ),
                    ],
                  ),
                ),
                DraggableScrollableSheet(
                  initialChildSize: 0.48,
                  minChildSize: 0.14,
                  maxChildSize: 0.83,
                  snap: true,
                  snapSizes: const [0.14, 0.48, 0.83],
                  builder: (context, scrollController) {
                    return Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.3),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 30,
                            offset: Offset(0, -8),
                          ),
                        ],
                      ),
                      child: ListView(
                        controller: scrollController,
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          32 + viewInsetsBottom,
                        ),
                        children: [
                          Center(
                            child: Container(
                              width: 48,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colors.outlineVariant
                                    .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ConfirmLocationHeader(address: data.selectedAddress),
                          const SizedBox(height: 20),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: AddressFormField(
                                        label: 'Flat / Building',
                                        hint: 'e.g. 12A',
                                        controller: _flatController,
                                        requiredField: true,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: AddressFormField(
                                        label: 'Floor (Optional)',
                                        hint: 'e.g. 4th',
                                        controller: _floorController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: AddressFormField(
                                        label: 'City',
                                        hint: 'e.g. Bengaluru',
                                        controller: _cityController,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: AddressFormField(
                                        label: 'Postal Code',
                                        hint: 'e.g. 560001',
                                        controller: _postalCodeController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                AddressFormField(
                                  label: 'Landmark',
                                  hint: 'e.g. Near Central Park West',
                                  controller: _landmarkController,
                                ),
                                const SizedBox(height: 8),
                                Material(
                                  type: MaterialType.transparency,
                                  child: SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      'Set as default address',
                                      style: TextStyle(
                                        color: colors.onSurface,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    value: data.isDefault,
                                    onChanged: (value) {
                                      ref
                                          .read(
                                            confirmLocationControllerProvider(
                                              widget.initialAddress,
                                            ).notifier,
                                          )
                                          .updateIsDefault(value);
                                      if (value && widget.isPickerMode) {
                                        setState(
                                          () => _alsoSaveToAccount = true,
                                        );
                                      }
                                    },
                                  ),
                                ),
                                if (widget.isPickerMode)
                                  Material(
                                    type: MaterialType.transparency,
                                    child: SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(
                                        'Also save to my Saved Addresses',
                                        style: TextStyle(
                                          color: colors.onSurface,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      value: _alsoSaveToAccount,
                                      onChanged: (value) {
                                        setState(
                                          () => _alsoSaveToAccount = value,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SaveAddressButton(
                            label: widget.isPickerMode
                                ? 'Use This Location'
                                : 'Save Address',
                            onTap: () => _saveAddress(data),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
