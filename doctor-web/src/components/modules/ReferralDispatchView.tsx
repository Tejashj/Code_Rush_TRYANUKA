'use client';

import React from 'react';
import { useCommandCenter } from '@/context/CommandCenterContext';

export function ReferralDispatchView() {
  const { facilities, dispatches, dispatchAmbulance } = useCommandCenter();

  return (
    <div className="space-y-6">
      <section className="rounded-lg border border-[#E8EDF3] bg-white">
        <div className="border-b border-[#E8EDF3] px-4 py-3 text-sm font-semibold text-[#172B4D]">
          Facility Readiness & Stock
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
              <tr>
                <th className="px-4 py-2.5">Facility</th>
                <th className="px-4 py-2.5">Taluk</th>
                <th className="px-4 py-2.5">Delivery Beds</th>
                <th className="px-4 py-2.5">NICU Warmers</th>
                <th className="px-4 py-2.5">O-Neg Units</th>
                <th className="px-4 py-2.5">MgSO4 Vials</th>
                <th className="px-4 py-2.5">Blood Bank</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E8EDF3]">
              {facilities.map((f) => (
                <tr key={f.facilityId} className="hover:bg-[#F7F9FC]">
                  <td className="px-4 py-3 font-semibold text-[#172B4D]">{f.facilityName}</td>
                  <td className="px-4 py-3 text-[#718096]">{f.taluk}</td>
                  <td className="px-4 py-3 text-[#172B4D]">{f.availableDeliveryBeds}</td>
                  <td className="px-4 py-3 text-[#172B4D]">{f.availableNicuWarmers}</td>
                  <td className="px-4 py-3 text-[#172B4D]">{f.oNegativeUnits}</td>
                  <td className="px-4 py-3 text-[#172B4D]">{f.mgso4VialsReady}</td>
                  <td className="px-4 py-3">
                    <span className={f.bloodBankActive ? 'font-medium text-[#16A34A]' : 'text-[#718096]'}>
                      {f.bloodBankActive ? 'Active' : 'Inactive'}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section className="rounded-lg border border-[#E8EDF3] bg-white">
        <div className="border-b border-[#E8EDF3] px-4 py-3 text-sm font-semibold text-[#172B4D]">
          Terrain & Monsoon 108 Ambulance Dispatch Queue
        </div>
        <div className="divide-y divide-[#E8EDF3]">
          {dispatches.map((d) => (
            <div key={d.id} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3.5 text-xs">
              <div>
                <div className="flex items-center gap-2">
                  <span className="font-semibold text-[#172B4D]">{d.patientName}</span>
                  <span className="font-medium text-[#D97706]">ETA {d.estimatedEtaMinutes} min</span>
                  <span className="uppercase text-[#718096]">• {d.status}</span>
                </div>
                <p className="mt-0.5 text-[#4A5568]">
                  {d.originVillage} &rarr; <strong>{d.targetFacilityName}</strong> ({d.ambulanceAssigned})
                </p>
                <p className="mt-0.5 text-[#718096]">{d.routeNotes}</p>
              </div>
              <button
                onClick={() => dispatchAmbulance(d)}
                disabled={d.status === 'dispatched'}
                className="rounded-md bg-[#DC2626] px-3 py-1.5 font-medium text-white hover:bg-red-700 disabled:bg-green-50 disabled:text-[#16A34A]"
              >
                {d.status === 'dispatched' ? 'Dispatched & Bed Reserved' : 'Dispatch 108 & Reserve Bed'}
              </button>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
