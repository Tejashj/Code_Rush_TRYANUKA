import 'package:chiguru_app_interface/core/platform/ble_scan_bridge.dart';
import 'package:chiguru_app_interface/core/services/nfc_mesh_service.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/providers/mesh_provider.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/widgets/alert_history_list.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/widgets/peer_count_badge.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/widgets/sos_button.dart';
import 'package:chiguru_app_interface/features/medmesh/patient_app/presentation/widgets/status_ring.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Main home screen of the MedMesh P2P emergency view.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meshState = ref.watch(meshStateProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, cs),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildStatusSection(context, cs, meshState),
                  const SizedBox(height: 24),
                  _buildPeerCountRow(context, cs, meshState),
                  const SizedBox(height: 24),
                  _buildPriorityStats(context, cs, meshState),
                  const SizedBox(height: 24),
                  _buildNearbyDevicesSection(context, cs),
                  const SizedBox(height: 24),
                  _buildNfcSection(context, cs),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    'Alert History',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const AlertHistoryList(),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: const SosButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, ColorScheme cs) {
    return SliverAppBar(
      backgroundColor: cs.surface,
      pinned: true,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        title: Row(
          children: [
            Icon(Icons.hub_rounded, color: cs.primary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'MedMesh',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.primaryContainer.withValues(alpha: 0.3),
                cs.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection(
      BuildContext context, ColorScheme cs, MeshState meshState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          StatusRing(
            isActive: meshState.isRunning,
            peerCount: meshState.activePeerCount,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meshState.isRunning ? 'Mesh Active' : 'Mesh Inactive',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: meshState.isRunning ? cs.primary : cs.error,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  BleScanBridge.isSupported
                      ? (meshState.isRunning
                          ? 'Scanning for nearby relay devices...'
                          : 'Tap to activate BLE relay')
                      : 'Web cloud relay active (BLE P2P requires Android/iOS)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 400.ms);
  }

  Widget _buildPeerCountRow(
      BuildContext context, ColorScheme cs, MeshState meshState) {
    return Row(
      children: [
        Expanded(
          child: PeerCountBadge(
            label: 'Active Peers',
            count: meshState.activePeerCount,
            icon: Icons.devices_rounded,
            color: cs.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PeerCountBadge(
            label: 'Total Seen',
            count: meshState.totalPeersSeen,
            icon: Icons.history_rounded,
            color: cs.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PeerCountBadge(
            label: 'Stored & Relayed',
            count: meshState.messagesStored,
            icon: Icons.storage_rounded,
            color: cs.tertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityStats(
      BuildContext context, ColorScheme cs, MeshState meshState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Queue Status',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...MedMeshPriority.values.reversed.map(
          (p) => _PriorityRow(priority: p, count: meshState.countByPriority(p)),
        ),
      ],
    );
  }

  Widget _buildNearbyDevicesSection(BuildContext context, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Nearby Devices (Offline Mesh)',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Icon(Icons.bluetooth_searching, color: cs.primary, size: 18),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<DiscoveredBlePeer>>(
          stream: BleScanBridge.nearbyPeersStream,
          initialData: const [],
          builder: (context, snapshot) {
            final namedDevices = snapshot.data ?? [];
            if (namedDevices.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Center(
                  child: Text(
                    BleScanBridge.isSupported
                        ? 'Scanning for offline peers...'
                        : 'BLE scanning is unavailable on Flutter Web.',
                    style: const TextStyle(
                        fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: namedDevices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final peer = namedDevices[index];
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.smartphone_rounded,
                            color: cs.primary, size: 16),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(peer.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text('ID: ${peer.remoteId}',
                                style: TextStyle(
                                    fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${peer.rssi} dBm',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildNfcSection(BuildContext context, ColorScheme cs) {
    return InkWell(
      onTap: () {
        NfcMeshService.instance.startNfcBeam(
          'MEDMESH_SOS: URGENT_VITALS_SPIKE, DEVICE_ID: MESH_NODE_77',
          context,
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.purple.withValues(alpha: 0.15),
              Colors.blue.withValues(alpha: 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.purple.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.nfc_rounded,
                  color: Colors.purple, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NFC Tap-to-Share',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.primary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap devices back-to-back to sync offline medical records securely.',
                    style: TextStyle(
                        fontSize: 12, color: cs.onSurface.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: cs.primary.withValues(alpha: 0.5), size: 16),
          ],
        ),
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  final MedMeshPriority priority;
  final int count;

  const _PriorityRow({required this.priority, required this.count});

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            priority.name.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: color,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          Text(
            '$count',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Color _priorityColor(MedMeshPriority p) => switch (p) {
        MedMeshPriority.sos => const Color(0xFFFF4757),
        MedMeshPriority.critical => const Color(0xFFFF6B35),
        MedMeshPriority.high => const Color(0xFFFFA502),
        MedMeshPriority.medium => const Color(0xFF2ED573),
        MedMeshPriority.normal => const Color(0xFF70A1FF),
        MedMeshPriority.low => const Color(0xFF747D8C),
      };
}
