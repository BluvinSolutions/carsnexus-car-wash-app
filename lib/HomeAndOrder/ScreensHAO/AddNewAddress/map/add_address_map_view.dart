import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'leaflet_html.dart';
import 'map_js_bridge.dart';

class AddAddressMapView extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final int radiusMeters;
  final void Function(WebViewController controller) onControllerCreated;
  final VoidCallback onMapReady;
  final void Function(int index) onShopSelected;
  final void Function(double lat, double lng) onMapTap;
  final void Function(double lat, double lng) onCoords;

  const AddAddressMapView({
    super.key,
    required this.initialLat,
    required this.initialLng,
    required this.radiusMeters,
    required this.onControllerCreated,
    required this.onMapReady,
    required this.onShopSelected,
    required this.onMapTap,
    required this.onCoords,
  });

  @override
  State<AddAddressMapView> createState() => _AddAddressMapViewState();
}

class _AddAddressMapViewState extends State<AddAddressMapView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            // Initialize map JS with provided lat/lng
            await _controller.runJavaScript('if (typeof init === "function") init(${widget.initialLat}, ${widget.initialLng});');

            // Register JS bridge
            await registerMapJsBridge(
              _controller,
              onShopSelected: widget.onShopSelected,
              onMapTap: widget.onMapTap,
              onCoords: widget.onCoords,
            );

            // Notify parent that map is ready
            widget.onControllerCreated(_controller);
            widget.onMapReady();
          },
        ),
      );

    // Load HTML using marker asset base64
    _loadAndLoadHtml();
  }

  Future<void> _loadAndLoadHtml() async {
    final bytes = await rootBundle.load('assets/icons/marker.png');
    final markerBase64 = base64Encode(bytes.buffer.asUint8List());
    final html = leafletHtml(markerBase64, widget.radiusMeters);
    await _controller.loadHtmlString(html);
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
