import 'package:equatable/equatable.dart';

class GatewaySinkNode extends Equatable {
  final String nodeId;
  final String label;
  final String district;
  final String transport;
  final bool online;
  final int connectedPeers;
  final int rssiDbm;
  final DateTime lastHeartbeat;

  const GatewaySinkNode({
    required this.nodeId,
    required this.label,
    required this.district,
    required this.transport,
    required this.online,
    required this.connectedPeers,
    required this.rssiDbm,
    required this.lastHeartbeat,
  });

  @override
  List<Object?> get props => [
        nodeId,
        label,
        district,
        transport,
        online,
        connectedPeers,
        rssiDbm,
        lastHeartbeat,
      ];
}

class DelayTolerantPacketLog extends Equatable {
  final String packetId;
  final String sourceDeviceId;
  final String patientName;
  final String priorityTier;
  final String routingProtocol;
  final int hopCount;
  final int ttlHours;
  final String syncStatus;
  final DateTime receivedAt;

  const DelayTolerantPacketLog({
    required this.packetId,
    required this.sourceDeviceId,
    required this.patientName,
    required this.priorityTier,
    required this.routingProtocol,
    required this.hopCount,
    required this.ttlHours,
    required this.syncStatus,
    required this.receivedAt,
  });

  @override
  List<Object?> get props => [
        packetId,
        sourceDeviceId,
        patientName,
        priorityTier,
        routingProtocol,
        hopCount,
        ttlHours,
        syncStatus,
        receivedAt,
      ];
}
