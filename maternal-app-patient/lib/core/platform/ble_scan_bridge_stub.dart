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
  static bool get isSupported => false;

  static Stream<List<DiscoveredBlePeer>> get nearbyPeersStream =>
      Stream.value(const []);
}
