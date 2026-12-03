import 'package:get_it/get_it.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/medmesh_sdk.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Generate or load device identity
  final identity = await DeviceIdentity.generate();

  // Security
  final keyRegistry = PublicKeyRegistry();
  final cryptoEngine = CryptoEngine();
  final nonceManager = NonceManager();

  final encryptor = MessageEncryptor(
    crypto: cryptoEngine,
    identity: identity,
    keyRegistry: keyRegistry,
  );

  final decryptor = MessageDecryptor(
    crypto: cryptoEngine,
    identity: identity,
    keyRegistry: keyRegistry,
    nonceManager: nonceManager,
  );

  // Storage
  final messageRepo = MessageRepository();
  final peerRepo = PeerRepository();

  // BLE
  final scanner = BleScanner();
  final scheduler = ConnectionScheduler(
    scanner: scanner,
    localDeviceId: identity.deviceId,
  );

  // Routing
  final routingEngine = RoutingEngine(
    messageStore: messageRepo,
    peerStore: peerRepo,
  );

  // Network Engine
  final engine = RelayNetworkEngine(
    messageStore: messageRepo,
    peerStore: peerRepo,
    routingEngine: routingEngine,
    scanner: scanner,
    scheduler: scheduler,
    localDeviceId: identity.deviceId,
  );

  // Initialize MedMesh API
  await MedMeshApi.instance.initialize(
    identity: identity,
    keyRegistry: keyRegistry,
    encryptor: encryptor,
    decryptor: decryptor,
    messageRepo: messageRepo,
    engine: engine,
  );

  // Set in background service
  MeshBackgroundService.setEngine(engine);

  // Start the engine
  await engine.start();

  // Register in DI container
  getIt
    ..registerSingleton<DeviceIdentity>(identity)
    ..registerSingleton<CryptoEngine>(cryptoEngine)
    ..registerSingleton<MessageRepository>(messageRepo)
    ..registerSingleton<PeerRepository>(peerRepo)
    ..registerSingleton<RelayNetworkEngine>(engine)
    ..registerSingleton<MedMeshApi>(MedMeshApi.instance);
}
