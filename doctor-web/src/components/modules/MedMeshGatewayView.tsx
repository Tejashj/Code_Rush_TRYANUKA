'use client';

import React from 'react';
import { RefreshCw } from 'lucide-react';
import { useCommandCenter } from '@/context/CommandCenterContext';

export function MedMeshGatewayView() {
  const {
    deviceIdentity,
    supabaseLive,
    firebaseLive,
    dtnPackets,
    rotateKeys,
    reconnectBridges,
  } = useCommandCenter();

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-1 gap-5 lg:grid-cols-3">
        <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 lg:col-span-2">
          <div className="mb-3 flex items-center justify-between">
            <h3 className="text-sm font-semibold text-[#172B4D]">
              Desktop Device Identity (Web Crypto)
            </h3>
            <button
              onClick={rotateKeys}
              className="inline-flex items-center gap-1.5 rounded-md bg-[#2563EB] px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-700"
            >
              <RefreshCw className="h-3.5 w-3.5" />
              Rotate Keys
            </button>
          </div>
          {deviceIdentity && (
            <div className="space-y-2 text-xs text-[#4A5568]">
              <div>
                Device ID: <span className="font-mono text-[#172B4D]">{deviceIdentity.deviceId}</span>
              </div>
              <div>
                Ed25519 Public:{' '}
                <span className="font-mono text-[#0D9488]">{deviceIdentity.ed25519PublicKey}</span>
              </div>
              <div>
                X25519 Public:{' '}
                <span className="font-mono text-[#2563EB]">{deviceIdentity.x25519PublicKey}</span>
              </div>
              <div className="text-[11px] text-[#718096]">
                Last Rotated: {new Date(deviceIdentity.lastRotatedAt).toLocaleString()}
              </div>
            </div>
          )}
        </section>

        <section className="space-y-3 rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
          <h3 className="text-sm font-semibold text-[#172B4D]">Cloud Bridges</h3>
          <div className="flex items-center justify-between">
            <span className="text-[#4A5568]">Supabase Realtime</span>
            <span className={supabaseLive ? 'font-medium text-[#16A34A]' : 'font-medium text-[#D97706]'}>
              {supabaseLive ? 'Connected' : 'Demo Mode'}
            </span>
          </div>
          <div className="flex items-center justify-between">
            <span className="text-[#4A5568]">Firebase RTDB / FCM</span>
            <span className={firebaseLive ? 'font-medium text-[#16A34A]' : 'font-medium text-[#2563EB]'}>
              {firebaseLive ? 'Connected' : 'Bridge Ready'}
            </span>
          </div>
          <button
            onClick={reconnectBridges}
            className="w-full rounded-md border border-[#E8EDF3] bg-[#F7F9FC] py-1.5 font-medium text-[#172B4D] hover:bg-[#E8EDF3]"
          >
            Reconnect Bridges
          </button>
        </section>
      </div>

      <section className="rounded-lg border border-[#E8EDF3] bg-white">
        <div className="border-b border-[#E8EDF3] px-4 py-3 text-sm font-semibold text-[#172B4D]">
          MedMesh DTN Packet Audit
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] uppercase text-[#718096]">
              <tr>
                <th className="px-4 py-2.5">Packet ID</th>
                <th className="px-4 py-2.5">Patient</th>
                <th className="px-4 py-2.5">Source Node</th>
                <th className="px-4 py-2.5">Hops</th>
                <th className="px-4 py-2.5">Payload</th>
                <th className="px-4 py-2.5">Signature</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E8EDF3]">
              {dtnPackets.map((pkt) => (
                <tr key={pkt.packetId} className="hover:bg-[#F7F9FC]">
                  <td className="px-4 py-3 font-mono font-medium text-[#172B4D]">{pkt.packetId}</td>
                  <td className="px-4 py-3 text-[#4A5568]">{pkt.patientId}</td>
                  <td className="px-4 py-3 text-[#4A5568]">{pkt.sourceNode}</td>
                  <td className="px-4 py-3 text-[#4A5568]">{pkt.hopCount}</td>
                  <td className="px-4 py-3 text-[#2563EB]">{pkt.payloadType}</td>
                  <td className="px-4 py-3 font-medium text-[#16A34A]">
                    {pkt.verifiedSignature ? 'Verified' : 'Unverified'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
