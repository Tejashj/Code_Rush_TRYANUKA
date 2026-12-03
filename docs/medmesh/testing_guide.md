# MedMesh Testing & Simulation Guide

This guide describes how to run the automated tests, integration simulations, and evaluate routing algorithms in MedMesh.

---

## 1. Unit Testing

Unit tests cover the cryptographic engine, Bloom filter deduplication, priority queues, and message models.

### Running SDK Unit Tests
To run all tests inside the SDK:
```bash
cd packages/medmesh_sdk
flutter test
```

### Running Workspace Unit Tests
To run the project unit tests from the workspace root:
```bash
cd packages/medmesh_sdk
flutter test ../../tests/unit/
```

---

## 2. Network Simulations

MedMesh includes a multi-node Delay-Tolerant Network (DTN) simulator to test message replication, delivery ratio, and average hop counts.

### Running the Epidemic Routing Simulation
```bash
cd packages/medmesh_sdk
flutter test ../../tests/simulation/epidemic_network_sim.dart
```

This simulation generates a 10-node mesh network, queues 5 messages of varying priorities, and runs 20 rounds of random encounters to measure:
- **Delivery Ratio**: Percentage of messages successfully reaching the destination doctor node.
- **Average Hop Count**: Efficiency of the opportunistic path.
- **Replication Count**: Network density evaluation.
