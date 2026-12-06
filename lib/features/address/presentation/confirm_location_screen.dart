import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/confirm_location_state.dart';
import 'providers/confirm_location_controller.dart';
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

  const ConfirmLocationScreen({super.key, this.initialAddress});

  @override
  ConsumerState<ConfirmLocationScreen> createState() =>
      _ConfirmLocationScreenState();
}

class _ConfirmLocationScreenState extends ConsumerState<ConfirmLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _redirectedGuest = false;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flatController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _flatController.dispose();
    _floorController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress(ConfirmLocationState data) async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(
      confirmLocationControllerProvider(widget.initialAddress).notifier,
    );
    controller.updateFlat(_flatController.text);
    controller.updateFloor(_floorController.text);
    controller.updateLandmark(_landmarkController.text);

    try {
      final result = await controller.submitAddress();
      if (result != null && mounted) {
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

    final state =
        ref.watch(confirmLocationControllerProvider(widget.initialAddress));
    final screenHeight = MediaQuery.sizeOf(context).height;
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
            return Stack(
              children: [
                ConfirmLocationMap(
                  latitude: data.latitude,
                  longitude: data.longitude,
                  isSatellite: data.isSatelliteView,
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
                  top: 80,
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
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SaveAddressButton(onTap: () => _saveAddress(data)),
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
