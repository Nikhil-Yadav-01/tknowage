import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/presentation/widgets/signup_steps.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_modal.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

void main() {
  setUpAll(T9AMapConfig.enableOfflineTestTiles);
  tearDownAll(T9AMapConfig.reset);

  group('T9AMapView zoom & pan preservation', () {
    testWidgets(
      'preserves pinch zoom when touch is released and parent rebuilds with updated center',
      (tester) async {
        final controller = MapController();
        addTearDown(controller.dispose);

        double lat = 12.9716;
        double lng = 77.5946;
        double? reportedZoom;
        late StateSetter outerSetState;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  outerSetState = setState;
                  return SizedBox.expand(
                    child: T9AMapView(
                      latitude: lat,
                      longitude: lng,
                      zoom: 15.5,
                      mapController: controller,
                      onCenterChanged: (newLat, newLng) {
                        outerSetState(() {
                          lat = newLat;
                          lng = newLng;
                        });
                      },
                      onZoomChanged: (z) => reportedZoom = z,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.camera.zoom, closeTo(15.5, 0.01));

        // Perform a two-finger pinch-out zoom gesture and release both fingers.
        final center = tester.getCenter(find.byType(FlutterMap));
        final g1 = await tester.startGesture(center - const Offset(30, 0));
        final g2 = await tester.startGesture(center + const Offset(30, 0));
        await tester.pump();

        await g1.moveBy(const Offset(-90, 0));
        await g2.moveBy(const Offset(90, 0));
        await tester.pump();
        await g1.moveBy(const Offset(-30, -15));
        await g2.moveBy(const Offset(30, -15));
        await tester.pump();

        final zoomBeforeRelease = controller.camera.zoom;
        expect(zoomBeforeRelease, greaterThan(16.0));

        await g1.up();
        await g2.up();
        await tester.pumpAndSettle();

        expect(controller.camera.zoom, closeTo(zoomBeforeRelease, 0.05));
        expect(reportedZoom, closeTo(zoomBeforeRelease, 0.05));
      },
    );

    testWidgets(
      'toggling satellite or panning preserves user zoom and center, and external coord updates preserve zoom',
      (tester) async {
        final controller = MapController();
        addTearDown(controller.dispose);

        double lat = 12.9716;
        double lng = 77.5946;
        bool isSatellite = false;
        late StateSetter outerSetState;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  outerSetState = setState;
                  return SizedBox.expand(
                    child: T9AMapView(
                      latitude: lat,
                      longitude: lng,
                      zoom: 14.5,
                      isSatellite: isSatellite,
                      mapController: controller,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Simulate user pan + zoom on the controller camera.
        const userPannedCenter = LatLng(12.9850, 77.6100);
        controller.move(userPannedCenter, 17.2);
        await tester.pump();

        // Unrelated parent rebuild (satellite layer switch) must keep pan & zoom.
        outerSetState(() => isSatellite = true);
        await tester.pump();

        expect(controller.camera.zoom, closeTo(17.2, 0.01));
        expect(controller.camera.center.latitude, closeTo(12.9850, 0.0005));
        expect(controller.camera.center.longitude, closeTo(77.6100, 0.0005));

        // External location update (e.g. search / GPS) moves center while preserving zoom.
        outerSetState(() {
          lat = 28.6139;
          lng = 77.2090;
        });
        await tester.pump();

        expect(controller.camera.center.latitude, closeTo(28.6139, 0.0005));
        expect(controller.camera.center.longitude, closeTo(77.2090, 0.0005));
        expect(controller.camera.zoom, closeTo(17.2, 0.01));
      },
    );

    testWidgets(
      'SignupStep4 zoom buttons step from live pinch zoom instead of snapping back',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final searchCtrl = TextEditingController();
        addTearDown(searchCtrl.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: SignupStep4(
                locationSearchController: searchCtrl,
                onUseCurrentLocation: () {},
                onConfirmLocation: () {},
                latitude: 12.9716,
                longitude: 77.5946,
                city: 'Bengaluru',
                state: 'Karnataka',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Pinch zoom in beyond initial 14.5.
        final center = tester.getCenter(find.byType(FlutterMap));
        final g1 = await tester.startGesture(center - const Offset(25, 0));
        final g2 = await tester.startGesture(center + const Offset(25, 0));
        await tester.pump();
        await g1.moveBy(const Offset(-70, 0));
        await g2.moveBy(const Offset(70, 0));
        await tester.pump();
        await g1.up();
        await g2.up();
        await tester.pumpAndSettle();

        final mapBeforeButton = tester.widget<FlutterMap>(find.byType(FlutterMap));
        final cameraZoomAfterPinch = mapBeforeButton.mapController!.camera.zoom;
        expect(cameraZoomAfterPinch, greaterThan(15.5));

        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();

        final zoomAfterPlus = mapBeforeButton.mapController!.camera.zoom;
        expect(
          zoomAfterPlus,
          closeTo((cameraZoomAfterPinch + 1.0).clamp(3.0, 18.0), 0.1),
        );
      },
    );

    testWidgets(
      'interactive map sheet preserves zoom across satellite toggle and steps from live zoom',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showT9AInteractiveMapSheet(
                      context,
                      title: 'Pickup Map',
                      latitude: 12.9716,
                      longitude: 77.5946,
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final mapWidget = tester.widget<FlutterMap>(find.byType(FlutterMap));
        final ctrl = mapWidget.mapController!;

        final center = tester.getCenter(find.byType(FlutterMap));
        final g1 = await tester.startGesture(center - const Offset(25, 0));
        final g2 = await tester.startGesture(center + const Offset(25, 0));
        await tester.pump();
        await g1.moveBy(const Offset(-70, 0));
        await g2.moveBy(const Offset(70, 0));
        await tester.pump();
        await g1.up();
        await g2.up();
        await tester.pumpAndSettle();

        final pinchZoom = ctrl.camera.zoom;
        expect(pinchZoom, greaterThan(15.5));

        // Toggling satellite view must not reset zoom.
        await tester.tap(find.byTooltip('Satellite view'));
        await tester.pumpAndSettle();
        expect(ctrl.camera.zoom, closeTo(pinchZoom, 0.05));

        // Tapping zoom in steps from live zoom.
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(ctrl.camera.zoom, closeTo((pinchZoom + 1.0).clamp(3.0, 18.0), 0.1));
      },
    );
  });
}
