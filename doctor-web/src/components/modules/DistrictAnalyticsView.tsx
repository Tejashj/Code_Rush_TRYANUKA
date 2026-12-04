'use client';

import React, { useMemo } from 'react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { Download } from 'lucide-react';
import { useCommandCenter } from '@/context/CommandCenterContext';
import { buildNhmLineListCsv } from '@/lib/clinical/thresholds';

export function DistrictAnalyticsView() {
  const { cohort, ashaVisits, showToast } = useCommandCenter();

  const riskChartData = useMemo(() => {
    return [
      { tier: 'Critical (P0)', count: cohort.filter((p) => p.severity === 'critical').length },
      { tier: 'High (P1)', count: cohort.filter((p) => p.severity === 'high').length },
      { tier: 'Moderate (P2)', count: cohort.filter((p) => p.severity === 'moderate').length },
      { tier: 'Low (P3)', count: cohort.filter((p) => p.severity === 'low').length },
    ];
  }, [cohort]);

  const phcBreakdown = useMemo(() => {
    const map = new Map<string, { total: number; highRisk: number }>();
    cohort.forEach((p) => {
      const curr = map.get(p.phcCenter) ?? { total: 0, highRisk: 0 };
      curr.total += 1;
      if (p.severity === 'critical' || p.severity === 'high') curr.highRisk += 1;
      map.set(p.phcCenter, curr);
    });
    return Array.from(map.entries()).map(([phc, v]) => ({ phc, ...v }));
  }, [cohort]);

  const ackedVisits = ashaVisits.filter((v) => v.doctorInstructionAcked).length;
  const ashaAckRate = ashaVisits.length > 0 ? Math.round((ackedVisits / ashaVisits.length) * 100) : 100;

  const exportCsv = () => {
    const csv = buildNhmLineListCsv(cohort);
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `NHM_Monthly_LineList_${new Date().toISOString().slice(0, 10)}.csv`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('NHM Monthly Line-List CSV exported.');
  };

  return (
    <div className="space-y-5">
      <div className="flex items-center justify-between">
        <h2 className="text-sm font-semibold text-[#172B4D]">
          District RCH / NHM Epidemiological Audit
        </h2>
        <button
          onClick={exportCsv}
          className="inline-flex items-center gap-1.5 rounded-md bg-[#2563EB] px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-700"
        >
          <Download className="h-3.5 w-3.5" />
          Export NHM Line-List CSV
        </button>
      </div>

      {/* SLA Metrics */}
      <div className="grid grid-cols-2 divide-y divide-[#E8EDF3] rounded-lg border border-[#E8EDF3] bg-white md:grid-cols-4 md:divide-x md:divide-y-0">
        <div className="p-4">
          <div className="text-xs text-[#718096]">Avg P0 Ack Latency</div>
          <div className="mt-1 text-xl font-semibold text-[#172B4D]">3.4 min</div>
        </div>
        <div className="p-4">
          <div className="text-xs text-[#718096]">ASHA Visit Ack Rate</div>
          <div className="mt-1 text-xl font-semibold text-[#172B4D]">{ashaAckRate}%</div>
        </div>
        <div className="p-4">
          <div className="text-xs text-[#718096]">MedMesh Sync Recovery</div>
          <div className="mt-1 text-xl font-semibold text-[#172B4D]">98.5%</div>
        </div>
        <div className="p-4">
          <div className="text-xs text-[#718096]">High-Risk Mothers</div>
          <div className="mt-1 text-xl font-semibold text-[#DC2626]">
            {cohort.filter((p) => p.severity === 'critical' || p.severity === 'high').length}
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
        <section className="rounded-lg border border-[#E8EDF3] bg-white p-4">
          <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">
            Epidemiological Risk Stratification
          </h3>
          <div className="h-52 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={riskChartData}>
                <CartesianGrid strokeDasharray="3 3" stroke="#E8EDF3" />
                <XAxis dataKey="tier" stroke="#718096" fontSize={11} />
                <YAxis allowDecimals={false} stroke="#718096" fontSize={11} />
                <Tooltip
                  contentStyle={{
                    backgroundColor: '#FFFFFF',
                    borderColor: '#E8EDF3',
                    borderRadius: '6px',
                    color: '#172B4D',
                  }}
                />
                <Bar dataKey="count" fill="#2563EB" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>

        <section className="rounded-lg border border-[#E8EDF3] bg-white p-4">
          <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">PHC Breakdown</h3>
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] uppercase text-[#718096]">
              <tr>
                <th className="px-3 py-2">PHC Center</th>
                <th className="px-3 py-2">Total Mothers</th>
                <th className="px-3 py-2">High/Critical</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E8EDF3]">
              {phcBreakdown.map((row) => (
                <tr key={row.phc}>
                  <td className="px-3 py-2.5 font-medium text-[#172B4D]">{row.phc}</td>
                  <td className="px-3 py-2.5 text-[#4A5568]">{row.total}</td>
                  <td className="px-3 py-2.5 font-semibold text-[#DC2626]">{row.highRisk}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </section>
      </div>
    </div>
  );
}
