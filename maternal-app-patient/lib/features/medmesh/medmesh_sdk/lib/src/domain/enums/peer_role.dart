/// Role of a device in the MedMesh network.
enum PeerRole {
  /// Patient device — originates health alerts
  patient,

  /// Relay device — carries and forwards messages opportunistically
  relay,

  /// Doctor device — final destination, decrypts and displays alerts
  doctor,
}
