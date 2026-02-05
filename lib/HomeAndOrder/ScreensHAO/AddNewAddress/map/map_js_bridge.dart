import 'dart:convert';
import 'package:webview_flutter/webview_flutter.dart';

Future<void> registerMapJsBridge(
  WebViewController controller, {
  required void Function(int index) onShopSelected,
  required void Function(double lat, double lng) onMapTap,
  required void Function(double lat, double lng) onCoords,
}) async {
  await controller.addJavaScriptChannel(
    'flutter_inject',
    onMessageReceived: (msg) async {
      final data = jsonDecode(msg.message);

      if (data['type'] == 'shop_selected') {
        final index = data['index'] as int;
        onShopSelected(index);
        return;
      }

      if (data['type'] == 'map_tap') {
        final lat = double.parse(data['lat'].toString());
        final lng = double.parse(data['lng'].toString());
        onMapTap(lat, lng);
        return;
      }

      final lat = double.parse(data['lat'].toString());
      final lng = double.parse(data['lng'].toString());
      onCoords(lat, lng);
    },
  );
}
