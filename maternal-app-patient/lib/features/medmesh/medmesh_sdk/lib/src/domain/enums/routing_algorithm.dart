/// Routing algorithms available in the MedMesh routing engine.
enum RoutingAlgorithm {
  /// Flood all messages to all peers — maximum delivery, high overhead
  flood,

  /// Epidemic routing — forward to every encountered peer
  epidemic,

  /// Spray and Wait — forward limited copies, then wait
  sprayAndWait,

  /// PRoPHET — Probabilistic Routing Protocol using History of Encounters
  prophet,

  /// Priority-based routing — route aggressively based on message priority
  priority,

  /// Social-aware — favor peers with high social centrality
  socialAware,

  /// Hybrid: PRoPHET delivery predictions + priority override for SOS/Critical
  hybrid,
}
