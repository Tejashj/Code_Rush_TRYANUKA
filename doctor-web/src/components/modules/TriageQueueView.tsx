'use client';

import React, { useMemo, useState } from 'react';
import { RefreshCw } from 'lucide-react';
import { useCommandCenter } from '@/context/CommandCenterContext';

type TierFilter = 'ALL' | 'P0' | 'P1' | 'P2';

const DOCTORS = [
  { id: 'doc-ananya', name: 'Dr. Ananya Rao' },
  { id: 'doc-vikram', name: 'Dr. Vikram Shenoy' },
  { id: 'doc-meera', name: 'Dr. Meera Kulkarni' },
];

export function TriageQueueView() {
  const {
    alerts,
    fcmHistory,
    acknowledgeAlert,
    assignDoctor,
    dispatchFcmNotification,
    selectPatientAndInspect,
    refreshAll,
  } = useCommandCenter();

  const [tierFilter, setTierFilter] = useState<TierFilter>('ALL');
  const [showAcked, setShowAcked] = useState(false);

  const filteredAlerts = useMemo(() => {
    return alerts.filter((a) => {
      if (!showAcked && a.acknowledged) return false;
      if (tierFilter !== 'ALL' && a.priorityTier !== tierFilter) return false;
      return true;
    });
  }, [alerts, showAcked, tierFilter]);

  const stats = useMemo(() => {
    const active = alerts.filter((a) => !a.acknowledged);
    return {
      p0: active.filter((a) => a.priorityTier === 'P0').length,
      p1: active.filter((a) => a.priorityTier === 'P1').length,
      p2: active.filter((a) => a.priorityTier === 'P2').length,
      unassigned: active.filter((a) => !a.assignedDoctorId).length,
    };
  }, [alerts]);

  return (
    <div className="space-y-5">
      {/* Compact Controls */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-1.5">
          {(['ALL', 'P0', 'P1', 'P2'] as TierFilter[]).map((tier) => (
            <button
              key={tier}
              onClick={() => setTierFilter(tier)}
              className={`rounded-md px-3 py-1.5 text-xs font-medium transition-colors ${
                tierFilter === tier
                  ? 'bg-[#2563EB] text-white'
                  : 'border border-[#E8EDF3] bg-white text-[#4A5568] hover:bg-[#F7F9FC]'
              }`}
            >
              {tier === 'ALL'
                ? 'All'
                : `${tier} ${tier === 'P0' ? 'Critical' : tier === 'P1' ? 'High' : 'Moderate'}`}
            </button>
          ))}

          <label className="ml-2 flex cursor-pointer items-center gap-2 text-xs text-[#718096]">
            <input
              type="checkbox"
              checked={showAcked}
              onChange={(e) => setShowAcked(e.target.checked)}
              className="rounded border-[#E8EDF3] text-[#2563EB]"
            />
            Show acknowledged
          </label>
        </div>

        <button
          onClick={refreshAll}
          className="inline-flex items-center gap-1.5 rounded-md border border-[#E8EDF3] bg-white px-3 py-1.5 text-xs font-medium text-[#4A5568] hover:bg-[#F7F9FC]"
        >
          <RefreshCw className="h-3.5 w-3.5" />
          Refresh
        </button>
      </div>

      {/* Compact Priority Flags Strip */}
      <div className="flex flex-wrap items-center gap-3 rounded-lg border border-[#E8EDF3] bg-white px-4 py-2.5 text-xs">
        <span className="font-semibold text-[#718096]">Active Flags:</span>
        <button
          onClick={() => selectPatientAndInspect('pat-lakshmi')}
          className="text-[#DC2626] hover:underline"
        >
          PPH Shock Index 1.13 (Lakshmi Devi R.)
        </button>
        <span className="text-[#E8EDF3]">|</span>
        <button
          onClick={() => selectPatientAndInspect('pat-lakshmi')}
          className="text-[#D97706] hover:underline"
        >
          Blood Loss 580 mL / 24h
        </button>
        <span className="text-[#E8EDF3]">|</span>
        <button
          onClick={() => selectPatientAndInspect('pat-lakshmi')}
          className="text-[#2563EB] hover:underline"
        >
          Reduced Kicks (4/hr)
        </button>
      </div>

      {/* Main Layout */}
      <div className="grid grid-cols-1 gap-5 xl:grid-cols-4">
        {/* Clean Triage Table */}
        <div className="overflow-x-auto rounded-lg border border-[#E8EDF3] bg-white xl:col-span-3">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
              <tr>
                <th className="px-4 py-3">Priority</th>
                <th className="px-4 py-3">Patient & PHC</th>
                <th className="px-4 py-3">Alert & Vitals</th>
                <th className="px-4 py-3">Doctor</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E8EDF3]">
              {filteredAlerts.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-8 text-center text-[#718096]">
                    No active alerts match the selected filter.
                  </td>
                </tr>
              ) : (
                filteredAlerts.map((alert) => (
                  <tr
                    key={alert.alertId}
                    className={`transition-colors hover:bg-[#F7F9FC] ${
                      alert.acknowledged ? 'opacity-60' : ''
                    }`}
                  >
                    <td className="px-4 py-3 align-top">
                      <span
                        className={`inline-block rounded px-2 py-0.5 text-[11px] font-semibold ${
                          alert.priorityTier === 'P0'
                            ? 'bg-red-50 text-[#DC2626]'
                            : alert.priorityTier === 'P1'
                            ? 'bg-amber-50 text-[#D97706]'
                            : 'bg-blue-50 text-[#2563EB]'
                        }`}
                      >
                        {alert.priorityTier}
                      </span>
                    </td>
                    <td className="px-4 py-3 align-top">
                      <div className="font-semibold text-[#172B4D]">{alert.patientName}</div>
                      <div className="text-[#718096]">
                        {alert.phcCenter} • {alert.village}
                      </div>
                      <div className="mt-0.5 text-[11px] text-[#718096]">
                        {alert.channel} • ASHA: {alert.ashaWorkerName ?? '—'}
                      </div>
                    </td>
                    <td className="px-4 py-3 align-top">
                      <div className="font-medium text-[#172B4D]">{alert.alertType}</div>
                      <div className="mt-0.5 text-[#718096]">
                        BP {alert.systolicBp}/{alert.diastolicBp} • HR {alert.heartRate} • SpO2{' '}
                        {alert.spo2}% • Risk {alert.riskScore}
                      </div>
                    </td>
                    <td className="px-4 py-3 align-top">
                      <select
                        value={alert.assignedDoctorId ?? ''}
                        onChange={(e) => {
                          const doc = DOCTORS.find((d) => d.id === e.target.value);
                          if (doc) assignDoctor(alert.patientId, doc.id, doc.name);
                        }}
                        className="rounded border border-[#E8EDF3] bg-white px-2 py-1 text-xs text-[#172B4D] focus:border-[#2563EB] focus:outline-none"
                      >
                        <option value="">Unassigned</option>
                        {DOCTORS.map((d) => (
                          <option key={d.id} value={d.id}>
                            {d.name}
                          </option>
                        ))}
                      </select>
                    </td>
                    <td className="px-4 py-3 text-right align-top">
                      <div className="inline-flex items-center gap-1.5">
                        <button
                          onClick={() => selectPatientAndInspect(alert.patientId)}
                          className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white hover:bg-blue-700"
                        >
                          Inspect
                        </button>
                        <button
                          onClick={() =>
                            dispatchFcmNotification(
                              alert.patientId,
                              alert.patientName,
                              'ASHA',
                              `Urgent follow-up requested for ${alert.alertType}`
                            )
                          }
                          className="rounded border border-[#E8EDF3] bg-white px-2 py-1 text-[#4A5568] hover:bg-[#F7F9FC]"
                        >
                          Notify
                        </button>
                        {!alert.acknowledged && (
                          <button
                            onClick={() => acknowledgeAlert(alert.alertId)}
                            className="rounded border border-[#E8EDF3] bg-white px-2 py-1 font-medium text-[#172B4D] hover:bg-[#F7F9FC]"
                          >
                            Ack
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        {/* Right Summary Rail */}
        <aside className="space-y-4">
          <div className="rounded-lg border border-[#E8EDF3] bg-white p-4">
            <h3 className="mb-3 text-xs font-semibold uppercase tracking-wider text-[#718096]">
              Active Queue
            </h3>
            <div className="space-y-2 text-xs">
              <div className="flex justify-between">
                <span className="text-[#4A5568]">P0 Critical</span>
                <span className="font-semibold text-[#DC2626]">{stats.p0}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-[#4A5568]">P1 High</span>
                <span className="font-semibold text-[#D97706]">{stats.p1}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-[#4A5568]">P2 Moderate</span>
                <span className="font-semibold text-[#2563EB]">{stats.p2}</span>
              </div>
              <div className="flex justify-between border-t border-[#E8EDF3] pt-2">
                <span className="text-[#4A5568]">Unassigned</span>
                <span className="font-semibold text-[#172B4D]">{stats.unassigned}</span>
              </div>
            </div>
          </div>

          <div className="rounded-lg border border-[#E8EDF3] bg-white p-4">
            <h3 className="mb-3 text-xs font-semibold uppercase tracking-wider text-[#718096]">
              Recent FCM Dispatches
            </h3>
            <div className="space-y-2.5 text-xs">
              {fcmHistory.slice(0, 5).map((item) => (
                <div key={item.id} className="border-b border-[#E8EDF3] pb-2 last:border-none last:pb-0">
                  <div className="flex justify-between font-medium text-[#172B4D]">
                    <span>{item.patientName}</span>
                    <span className="text-[11px] text-[#0D9488]">{item.recipientRole}</span>
                  </div>
                  <p className="mt-0.5 text-[#718096]">{item.message}</p>
                </div>
              ))}
            </div>
          </div>
        </aside>
      </div>
    </div>
  );
}
