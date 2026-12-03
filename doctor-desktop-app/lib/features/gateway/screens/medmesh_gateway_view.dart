import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/services/firebase_desktop_bridge.dart';
import '../../../core/services/supabase_desktop_service.dart';
import '../../../core/theme/clinical_theme.dart';
import '../providers/gateway_providers.dart';

class MedMeshGatewayView extends ConsumerWidget {
  const MedMeshGatewayView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identityAsync = ref.watch(gatewayDeviceIdentityProvider);
    final sinkNodes = ref.watch(gatewaySinkNodesProvider);
    final packetLogs = ref.watch(gatewayPacketLogsProvider);
    final supabaseMode =
        ref.watch(cloudSyncModeProvider).valueOrNull ?? CloudSyncMode.demoFallback;
    final firebaseState =
        ref.watch(firebaseBridgeStateProvider).valueOrNull ?? BridgeConnectionState.simulatedDemo;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 900;
              final identityCard = identityAsync.when(
                loading: () => const _LoadingCard(),
                error: (e, _) => _ErrorCard('Failed to load DeviceIdentity: $e'),
                data: (identity) => Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ClinicalTheme.primaryTeal.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            color: ClinicalTheme.primaryTeal,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Persisted PHC Gateway DeviceIdentity (Ed25519 + X25519)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ClinicalTheme.textPrimary,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => ref
                                .read(gatewayDeviceIdentityProvider.notifier)
                                .rotateKeys(),
                            icon: const Icon(Icons.key_rounded, size: 15),
                            label: const Text('Rotate Keys'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _KvRow('Gateway Device ID', identity.deviceId, mono: true),
                      _KvRow('Station Label', identity.phcLabel),
                      _KvRow('Role', identity.role),
                      _KvRow('Ed25519 Fingerprint', identity.shortFingerprint, mono: true),
                      _KvRow(
                        'X25519 Public Key',
                        '${identity.encryptionPublicKeyBase64.substring(0, 22)}…',
                        mono: true,
                      ),
                      _KvRow(
                        'Created (UTC)',
                        DateFormat('yyyy-MM-dd HH:mm:ss').format(identity.createdAt),
                      ),
                    ],
                  ),
                ),
              );

              final bridgesCard = Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ClinicalTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cloud_sync_rounded, color: ClinicalTheme.accentBlue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Dual Cloud & Desktop SSE Bridges',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ClinicalTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _BridgeStatusTile(
                      title: 'Supabase PostgreSQL + Realtime',
                      status: supabaseMode == CloudSyncMode.liveConnected
                          ? 'Live Connected (profiles, vitals_logs, medmesh_alerts)'
                          : 'Seeded Demo Fallback (Offline / Unprovisioned Schema)',
                      active: supabaseMode == CloudSyncMode.liveConnected,
                      onRetry: () => ref.read(supabaseDesktopServiceProvider).reconnect(),
                    ),
                    const SizedBox(height: 10),
                    _BridgeStatusTile(
                      title: 'FirebaseDesktopBridge (/live_alerts SSE + FCM HTTP v1)',
                      status: switch (firebaseState) {
                        BridgeConnectionState.streaming => 'SSE Streaming /live_alerts.json',
                        BridgeConnectionState.connecting => 'Connecting SSE stream...',
                        BridgeConnectionState.simulatedDemo =>
                          'Desktop-Safe Demo Parity Mode (Configure FIREBASE_RTDB_URL in .env)',
                        BridgeConnectionState.error => 'SSE Retry Backoff Active',
                        BridgeConnectionState.disconnected => 'Disconnected',
                      },
                      active: firebaseState == BridgeConnectionState.streaming,
                      onRetry: () => ref.read(firebaseDesktopBridgeProvider).startListening(),
                    ),
                  ],
                ),
              );

              if (twoCols) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: identityCard),
                    const SizedBox(width: 16),
                    Expanded(child: bridgesCard),
                  ],
                );
              }
              return Column(
                children: [
                  identityCard,
                  const SizedBox(height: 16),
                  bridgesCard,
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Connected Local MedMesh Sink Nodes',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ClinicalTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: sinkNodes.map((node) {
              final color = node.online ? ClinicalTheme.safeGreen : ClinicalTheme.p0Red;
              return Container(
                width: 300,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ClinicalTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            node.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: ClinicalTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      node.transport,
                      style: const TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        Text(
                          '${node.connectedPeers} peers • ${node.rssiDbm} dBm',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        Text(
                          DateFormat('HH:mm:ss').format(node.lastHeartbeat.toLocal()),
                          style: const TextStyle(
                            fontSize: 11,
                            color: ClinicalTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          const Text(
            'Synced Delay-Tolerant Packets (DTN Audit Log)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ClinicalTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: ClinicalTheme.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ClinicalTheme.borderSubtle),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 22,
                columns: const [
                  DataColumn(label: Text('PACKET ID')),
                  DataColumn(label: Text('SOURCE NODE')),
                  DataColumn(label: Text('MOTHER')),
                  DataColumn(label: Text('TIER')),
                  DataColumn(label: Text('ROUTING')),
                  DataColumn(label: Text('HOPS / TTL')),
                  DataColumn(label: Text('SYNC STATUS')),
                  DataColumn(label: Text('RECEIVED')),
                ],
                rows: packetLogs.map((log) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          log.packetId,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                      DataCell(
                        Text(
                          log.sourceDeviceId,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                      DataCell(Text(log.patientName)),
                      DataCell(
                        Text(
                          log.priorityTier,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      DataCell(Text(log.routingProtocol)),
                      DataCell(Text('${log.hopCount} hops • ${log.ttlHours}h')),
                      DataCell(
                        Text(
                          log.syncStatus,
                          style: const TextStyle(color: ClinicalTheme.primaryTeal),
                        ),
                      ),
                      DataCell(
                        Text(DateFormat('MMM d, HH:mm').format(log.receivedAt.toLocal())),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _KvRow(this.label, this.value, {this.mono = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: ClinicalTheme.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                fontFamily: mono ? 'monospace' : null,
                color: ClinicalTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BridgeStatusTile extends StatelessWidget {
  final String title;
  final String status;
  final bool active;
  final VoidCallback onRetry;

  const _BridgeStatusTile({
    required this.title,
    required this.status,
    required this.active,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? ClinicalTheme.safeGreen : ClinicalTheme.p1Amber;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ClinicalTheme.bgElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.cloud_done_rounded : Icons.offline_bolt_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ClinicalTheme.textPrimary,
                  ),
                ),
                Text(
                  status,
                  style: const TextStyle(fontSize: 11.5, color: ClinicalTheme.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Reconnect')),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();
  @override
  Widget build(BuildContext context) => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard(this.message);
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, style: const TextStyle(color: ClinicalTheme.p0Red)),
        ),
      );
}
