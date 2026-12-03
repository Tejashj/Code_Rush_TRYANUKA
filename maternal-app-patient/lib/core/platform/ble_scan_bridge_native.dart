import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DiscoveredBlePeer {
  final String name;
  final String remoteId;
  final int rssi;

  const DiscoveredBlePeer({
    required this.name,
    required this.remoteId,
    required this.rssi,
  });
}

class BleScanBridge {
  static bool get isSupported => true;

  static Stream<List<DiscoveredBlePeer>> get nearbyPeersStream =>
      FlutterBluePlus.scanResults.map(
        (results) => results
            .where((r) => r.device.platformName.isNotEmpty)
            .map(
              (r) => DiscoveredBlePeer(
                name: r.device.platformName,
                remoteId: r.device.remoteId.str,
                rssi: r.rssi,
              ),
            )
            .toList(),
      );
}
