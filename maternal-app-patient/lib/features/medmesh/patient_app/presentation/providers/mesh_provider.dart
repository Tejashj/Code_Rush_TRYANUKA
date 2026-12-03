import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod state for the mesh network
class MeshState {
  final bool isRunning;
  final int activePeerCount;
  final int totalPeersSeen;
  final int pendingMessageCount;
  final int messagesStored;
  final Map<MedMeshPriority, int> priorityCounts;

  const MeshState({
    this.isRunning = false,
    this.activePeerCount = 0,
    this.totalPeersSeen = 0,
    this.pendingMessageCount = 0,
    this.messagesStored = 0,
    this.priorityCounts = const {},
  });

  int countByPriority(MedMeshPriority p) => priorityCounts[p] ?? 0;

  MeshState copyWith({
    bool? isRunning,
    int? activePeerCount,
    int? totalPeersSeen,
    int? pendingMessageCount,
    int? messagesStored,
    Map<MedMeshPriority, int>? priorityCounts,
  }) {
    return MeshState(
      isRunning: isRunning ?? this.isRunning,
      activePeerCount: activePeerCount ?? this.activePeerCount,
      totalPeersSeen: totalPeersSeen ?? this.totalPeersSeen,
      pendingMessageCount: pendingMessageCount ?? this.pendingMessageCount,
      messagesStored: messagesStored ?? this.messagesStored,
      priorityCounts: priorityCounts ?? this.priorityCounts,
    );
  }
}

/// Notifier managing mesh network state
class MeshStateNotifier extends StateNotifier<MeshState> {
  MeshStateNotifier() : super(const MeshState(isRunning: true));

  void updateFromBackground(Map<String, dynamic> data) {
    state = state.copyWith(
      isRunning: data['isRunning'] as bool? ?? state.isRunning,
      activePeerCount: data['activeConnections'] as int? ?? state.activePeerCount,
      messagesStored: data['messagesStored'] as int? ?? state.messagesStored,
    );
  }
}

final meshStateProvider =
    StateNotifierProvider<MeshStateNotifier, MeshState>((ref) {
  return MeshStateNotifier();
});
