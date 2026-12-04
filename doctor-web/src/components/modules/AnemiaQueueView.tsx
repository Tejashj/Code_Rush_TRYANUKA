'use client';

import React, { useMemo, useState } from 'react';
import { useCommandCenter } from '@/context/CommandCenterContext';
import { AnemiaTier } from '@/types/chiguru';

export function AnemiaQueueView() {
  const {
    anemiaQueue,
    selectPatientAndInspect,
    dispatchFcmNotification,
    approveIronSucrose,
  } = useCommandCenter();

  const [tierFilter, setTierFilter] = useState<'ALL' | AnemiaTier>('ALL');
  const [ironSucroseOnly, setIronSucroseOnly] = useState(false);

  const sortedAndFiltered = useMemo(() => {
    return [...anemiaQueue]
      .filter((a) => {
        if (tierFilter !== 'ALL' && a.anemiaTier !== tierFilter) return false;
        if (ironSucroseOnly && !a.needsIronSucroseReferral) return false;
        return true;
      })
      .sort((a, b) => a.estimatedHbGdl - b.estimatedHbGdl);
  }, [anemiaQueue, tierFilter, ironSucroseOnly]);

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-1.5">
          {(['ALL', 'Severe', 'Moderate', 'Mild', 'Normal'] as const).map((t) => (
            <button
              key={t}
              onClick={() => setTierFilter(t)}
              className={`rounded-md px-3 py-1.5 text-xs font-medium ${
                tierFilter === t
                  ? 'bg-[#2563EB] text-white'
                  : 'border border-[#E8EDF3] bg-white text-[#4A5568] hover:bg-[#F7F9FC]'
              }`}
            >
              {t === 'ALL' ? 'All Tiers' : t}
            </button>
          ))}
        </div>

        <label className="flex cursor-pointer items-center gap-2 text-xs text-[#718096]">
          <input
            type="checkbox"
            checked={ironSucroseOnly}
            onChange={(e) => setIronSucroseOnly(e.target.checked)}
            className="rounded border-[#E8EDF3] text-[#2563EB]"
          />
          Needs Iron-Sucrose Referral
        </label>
      </div>

      <div className="overflow-x-auto rounded-lg border border-[#E8EDF3] bg-white">
        <table className="w-full text-left text-xs">
          <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
            <tr>
              <th className="px-4 py-3">Mother</th>
              <th className="px-4 py-3">GA / PHC</th>
              <th className="px-4 py-3">Site</th>
              <th className="px-4 py-3">Est. Hb</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#E8EDF3]">
            {sortedAndFiltered.map((item) => (
              <tr key={item.id} className="hover:bg-[#F7F9FC]">
                <td className="px-4 py-3 font-semibold text-[#172B4D]">{item.patientName}</td>
                <td className="px-4 py-3 text-[#4A5568]">
                  {item.gestationalWeek}w • {item.phcCenter}
                </td>
                <td className="px-4 py-3 capitalize text-[#718096]">{item.captureSite}</td>
                <td className="px-4 py-3">
                  <span
                    className={`font-semibold ${
                      item.anemiaTier === 'Severe'
                        ? 'text-[#DC2626]'
                        : item.anemiaTier === 'Moderate'
                        ? 'text-[#D97706]'
                        : 'text-[#16A34A]'
                    }`}
                  >
                    {item.estimatedHbGdl.toFixed(1)} g/dL ({item.anemiaTier})
                  </span>
                </td>
                <td className="px-4 py-3 text-right">
                  <div className="inline-flex items-center gap-1.5">
                    <button
                      onClick={() => selectPatientAndInspect(item.patientId)}
                      className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white hover:bg-blue-700"
                    >
                      Inspect
                    </button>
                    <button
                      onClick={() =>
                        dispatchFcmNotification(
                          item.patientId,
                          item.patientName,
                          'ASHA',
                          `Anemia follow-up: Hb ${item.estimatedHbGdl.toFixed(1)} g/dL (${item.anemiaTier}).`
                        )
                      }
                      className="rounded border border-[#E8EDF3] bg-white px-2.5 py-1 text-[#4A5568] hover:bg-[#F7F9FC]"
                    >
                      ASHA Follow-up
                    </button>
                    {item.needsIronSucroseReferral && (
                      <button
                        onClick={() => approveIronSucrose(item.id)}
                        disabled={item.ironSucroseApproved}
                        className="rounded bg-[#DC2626] px-2.5 py-1 font-medium text-white hover:bg-red-700 disabled:bg-green-50 disabled:text-[#16A34A]"
                      >
                        {item.ironSucroseApproved ? 'Approved' : 'Approve Iron Sucrose'}
                      </button>
                    )}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
