'use client';

import React, { useMemo, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { RefreshCw, Search, Send, X } from 'lucide-react';
import { useCommandCenter } from '@/context/CommandCenterContext';
import {
  PriorityTaskFormSchema,
  PriorityTaskFormValues,
  RiskSeverity,
} from '@/types/chiguru';

export function CohortRegistryView() {
  const {
    cohort,
    ashaVisits,
    selectPatientAndInspect,
    sendPriorityAshaTask,
    refreshAll,
  } = useCommandCenter();

  const [tab, setTab] = useState<'cohort' | 'asha'>('cohort');
  const [search, setSearch] = useState('');
  const [phcFilter, setPhcFilter] = useState('ALL');
  const [riskFilter, setRiskFilter] = useState<'ALL' | RiskSeverity>('ALL');
  const [taskModalOpen, setTaskModalOpen] = useState(false);

  const phcList = useMemo(
    () => ['ALL', ...Array.from(new Set(cohort.map((p) => p.phcCenter)))],
    [cohort]
  );

  const filteredCohort = useMemo(() => {
    return cohort.filter((p) => {
      if (phcFilter !== 'ALL' && p.phcCenter !== phcFilter) return false;
      if (riskFilter !== 'ALL' && p.severity !== riskFilter) return false;
      if (
        search &&
        !p.fullName.toLowerCase().includes(search.toLowerCase()) &&
        !p.village.toLowerCase().includes(search.toLowerCase())
      ) {
        return false;
      }
      return true;
    });
  }, [cohort, phcFilter, riskFilter, search]);

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<PriorityTaskFormValues>({
    resolver: zodResolver(PriorityTaskFormSchema),
    defaultValues: {
      patientId: cohort[0]?.patientId ?? 'pat-lakshmi',
      ashaWorkerName: cohort[0]?.ashaWorkerName ?? 'Kavitha M.',
      urgency: 'P1',
      instruction: '',
    },
  });

  const onSubmitTask = async (values: PriorityTaskFormValues) => {
    await sendPriorityAshaTask(values);
    reset();
    setTaskModalOpen(false);
  };

  return (
    <div className="space-y-5">
      {/* Clean Underline Tabs */}
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E8EDF3]">
        <div className="flex items-center gap-6">
          <button
            onClick={() => setTab('cohort')}
            className={`border-b-2 pb-2.5 text-sm font-medium transition-colors ${
              tab === 'cohort'
                ? 'border-[#2563EB] text-[#2563EB]'
                : 'border-transparent text-[#718096] hover:text-[#172B4D]'
            }`}
          >
            Mother Cohort ({cohort.length})
          </button>
          <button
            onClick={() => setTab('asha')}
            className={`border-b-2 pb-2.5 text-sm font-medium transition-colors ${
              tab === 'asha'
                ? 'border-[#2563EB] text-[#2563EB]'
                : 'border-transparent text-[#718096] hover:text-[#172B4D]'
            }`}
          >
            ASHA Field Ops ({ashaVisits.length})
          </button>
        </div>

        <div className="flex items-center gap-2 pb-2">
          {tab === 'asha' && (
            <button
              onClick={() => setTaskModalOpen(true)}
              className="inline-flex items-center gap-1.5 rounded-md bg-[#2563EB] px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-700"
            >
              <Send className="h-3.5 w-3.5" />
              Send Priority ASHA Task
            </button>
          )}
          <button
            onClick={refreshAll}
            className="inline-flex items-center gap-1.5 rounded-md border border-[#E8EDF3] bg-white px-3 py-1.5 text-xs font-medium text-[#4A5568] hover:bg-[#F7F9FC]"
          >
            <RefreshCw className="h-3.5 w-3.5" />
            Refresh
          </button>
        </div>
      </div>

      {tab === 'cohort' ? (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center gap-3">
            <div className="relative min-w-[220px] flex-1">
              <Search className="absolute left-3 top-2.5 h-3.5 w-3.5 text-[#718096]" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search mother name or village..."
                className="w-full rounded-md border border-[#E8EDF3] bg-white py-1.5 pl-8 pr-3 text-xs text-[#172B4D] placeholder:text-[#718096] focus:border-[#2563EB] focus:outline-none"
              />
            </div>

            <select
              value={phcFilter}
              onChange={(e) => setPhcFilter(e.target.value)}
              className="rounded-md border border-[#E8EDF3] bg-white px-3 py-1.5 text-xs text-[#172B4D] focus:border-[#2563EB] focus:outline-none"
            >
              {phcList.map((phc) => (
                <option key={phc} value={phc}>
                  {phc === 'ALL' ? 'All PHCs' : phc}
                </option>
              ))}
            </select>

            <div className="flex flex-wrap items-center gap-1">
              {(['ALL', 'critical', 'high', 'moderate', 'low'] as const).map((r) => (
                <button
                  key={r}
                  onClick={() => setRiskFilter(r)}
                  className={`rounded-md px-2.5 py-1 text-xs font-medium capitalize ${
                    riskFilter === r
                      ? 'bg-[#172B4D] text-white'
                      : 'border border-[#E8EDF3] bg-white text-[#4A5568] hover:bg-[#F7F9FC]'
                  }`}
                >
                  {r}
                </button>
              ))}
            </div>
          </div>

          <div className="overflow-x-auto rounded-lg border border-[#E8EDF3] bg-white">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
                <tr>
                  <th className="px-4 py-3">Mother</th>
                  <th className="px-4 py-3">GA</th>
                  <th className="px-4 py-3">PHC / Village</th>
                  <th className="px-4 py-3">ASHA</th>
                  <th className="px-4 py-3">BP / SpO2</th>
                  <th className="px-4 py-3">Hb / EPDS</th>
                  <th className="px-4 py-3">Risk</th>
                  <th className="px-4 py-3 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#E8EDF3]">
                {filteredCohort.map((p) => (
                  <tr key={p.patientId} className="hover:bg-[#F7F9FC]">
                    <td className="px-4 py-3 font-semibold text-[#172B4D]">
                      {p.fullName}
                      <div className="text-[11px] font-normal text-[#718096]">Age {p.age}</div>
                    </td>
                    <td className="px-4 py-3 text-[#4A5568]">{p.gestationalWeek}w</td>
                    <td className="px-4 py-3 text-[#172B4D]">
                      {p.phcCenter}
                      <div className="text-[11px] text-[#718096]">{p.village}</div>
                    </td>
                    <td className="px-4 py-3 text-[#4A5568]">{p.ashaWorkerName}</td>
                    <td className="px-4 py-3 text-[#172B4D]">
                      {p.latestSystolicBp}/{p.latestDiastolicBp}
                      <div className="text-[11px] text-[#718096]">SpO2 {p.latestSpo2}%</div>
                    </td>
                    <td className="px-4 py-3 text-[#172B4D]">
                      {p.latestHbGdl.toFixed(1)} g/dL
                      <div className="text-[11px] text-[#718096]">EPDS {p.latestEpdsScore}</div>
                    </td>
                    <td className="px-4 py-3">
                      <span
                        className={`font-semibold uppercase ${
                          p.severity === 'critical'
                            ? 'text-[#DC2626]'
                            : p.severity === 'high'
                            ? 'text-[#D97706]'
                            : p.severity === 'moderate'
                            ? 'text-[#2563EB]'
                            : 'text-[#16A34A]'
                        }`}
                      >
                        {p.severity} ({p.riskScore})
                      </span>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <button
                        onClick={() => selectPatientAndInspect(p.patientId)}
                        className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white hover:bg-blue-700"
                      >
                        Deep-Dive
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      ) : (
        <div className="overflow-x-auto rounded-lg border border-[#E8EDF3] bg-white">
          <table className="w-full text-left text-xs">
            <thead className="border-b border-[#E8EDF3] bg-[#F7F9FC] text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
              <tr>
                <th className="px-4 py-3">Mother & Village</th>
                <th className="px-4 py-3">ASHA Worker</th>
                <th className="px-4 py-3">Screenings & Notes</th>
                <th className="px-4 py-3">Sync</th>
                <th className="px-4 py-3">Ack</th>
                <th className="px-4 py-3 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#E8EDF3]">
              {ashaVisits.map((v) => (
                <tr key={v.id} className="hover:bg-[#F7F9FC]">
                  <td className="px-4 py-3 font-semibold text-[#172B4D]">
                    {v.patientName}
                    <div className="text-[11px] font-normal text-[#718096]">{v.village}</div>
                  </td>
                  <td className="px-4 py-3 text-[#4A5568]">{v.ashaWorkerName}</td>
                  <td className="px-4 py-3 text-[#4A5568]">
                    <div className="font-medium text-[#172B4D]">
                      {v.completedScreenings.join(' • ')}
                    </div>
                    <div className="mt-0.5 text-[11px] text-[#718096]">{v.notes}</div>
                  </td>
                  <td className="px-4 py-3 text-[#2563EB]">{v.syncTransport}</td>
                  <td className="px-4 py-3">
                    <span
                      className={
                        v.doctorInstructionAcked ? 'text-[#16A34A]' : 'text-[#D97706]'
                      }
                    >
                      {v.doctorInstructionAcked ? 'Acked' : 'Pending'}
                    </span>
                  </td>
                  <td className="px-4 py-3 text-right">
                    <button
                      onClick={() => selectPatientAndInspect(v.patientId)}
                      className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white hover:bg-blue-700"
                    >
                      Inspect
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Priority Home-Visit Task Modal */}
      {taskModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/30 p-4">
          <div className="w-full max-w-md rounded-lg border border-[#E8EDF3] bg-white p-5 shadow-lg">
            <div className="mb-4 flex items-center justify-between">
              <h3 className="text-sm font-semibold text-[#172B4D]">
                Send Priority Home-Visit Task to ASHA
              </h3>
              <button
                onClick={() => setTaskModalOpen(false)}
                className="text-[#718096] hover:text-[#172B4D]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <form onSubmit={handleSubmit(onSubmitTask)} className="space-y-3.5 text-xs">
              <div>
                <label className="mb-1 block font-medium text-[#4A5568]">Mother</label>
                <select
                  {...register('patientId')}
                  className="w-full rounded-md border border-[#E8EDF3] bg-white px-3 py-2 text-[#172B4D]"
                >
                  {cohort.map((p) => (
                    <option key={p.patientId} value={p.patientId}>
                      {p.fullName} ({p.village})
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label className="mb-1 block font-medium text-[#4A5568]">
                  ASHA Worker Name
                </label>
                <input
                  {...register('ashaWorkerName')}
                  className="w-full rounded-md border border-[#E8EDF3] bg-white px-3 py-2 text-[#172B4D]"
                />
                {errors.ashaWorkerName && (
                  <p className="mt-1 text-[#DC2626]">{errors.ashaWorkerName.message}</p>
                )}
              </div>

              <div>
                <label className="mb-1 block font-medium text-[#4A5568]">Urgency</label>
                <select
                  {...register('urgency')}
                  className="w-full rounded-md border border-[#E8EDF3] bg-white px-3 py-2 text-[#172B4D]"
                >
                  <option value="P0">P0 — Immediate Emergency Visit</option>
                  <option value="P1">P1 — Priority Same-Day Visit</option>
                  <option value="P2">P2 — Routine 24h Follow-Up</option>
                </select>
              </div>

              <div>
                <label className="mb-1 block font-medium text-[#4A5568]">
                  Clinical Instruction
                </label>
                <textarea
                  rows={3}
                  {...register('instruction')}
                  placeholder="e.g., Repeat BP, check pedal edema & Escort to PHC..."
                  className="w-full rounded-md border border-[#E8EDF3] bg-white px-3 py-2 text-[#172B4D]"
                />
                {errors.instruction && (
                  <p className="mt-1 text-[#DC2626]">{errors.instruction.message}</p>
                )}
              </div>

              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setTaskModalOpen(false)}
                  className="rounded-md border border-[#E8EDF3] px-3 py-1.5 text-[#4A5568]"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="rounded-md bg-[#2563EB] px-3 py-1.5 font-medium text-white hover:bg-blue-700 disabled:opacity-50"
                >
                  Dispatch Task & FCM
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
