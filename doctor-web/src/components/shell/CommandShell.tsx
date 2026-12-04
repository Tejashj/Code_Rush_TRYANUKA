'use client';

import React, { useEffect, useState } from 'react';
import {
  Activity,
  AlertTriangle,
  Ambulance,
  BarChart3,
  Bell,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Droplets,
  Radio,
  ShieldAlert,
  Stethoscope,
  Users,
  Volume2,
  VolumeX,
  X,
} from 'lucide-react';
import { NavIndex, useCommandCenter } from '@/context/CommandCenterContext';

const NAV_ITEMS: {
  index: NavIndex;
  label: string;
  icon: React.ElementType;
}[] = [
  { index: 0, label: 'Triage Queue', icon: ShieldAlert },
  { index: 1, label: 'Cohort & ASHA Ops', icon: Users },
  { index: 2, label: 'Patient Inspector', icon: Stethoscope },
  { index: 3, label: 'Anemia Queue', icon: Droplets },
  { index: 4, label: 'Referral & Fleet', icon: Ambulance },
  { index: 5, label: 'RCH Analytics', icon: BarChart3 },
  { index: 6, label: 'MedMesh Gateway', icon: Radio },
];

export function CommandShell({ children }: { children: React.ReactNode }) {
  const {
    activeNav,
    setActiveNav,
    alerts,
    activeP0Alerts,
    anemiaQueue,
    supabaseLive,
    firebaseLive,
    alarmMuted,
    toggleAlarmMute,
    simulateP0Emergency,
    selectPatientAndInspect,
    acknowledgeAlert,
    toastMessage,
    clearToast,
  } = useCommandCenter();

  const [collapsed, setCollapsed] = useState(false);
  const [clock, setClock] = useState<string>('');

  useEffect(() => {
    const update = () =>
      setClock(
        new Date().toLocaleTimeString([], {
          hour: '2-digit',
          minute: '2-digit',
        })
      );
    update();
    const id = setInterval(update, 1000);
    return () => clearInterval(id);
  }, []);

  useEffect(() => {
    if (!toastMessage) return;
    const id = setTimeout(clearToast, 4000);
    return () => clearTimeout(id);
  }, [toastMessage, clearToast]);

  const unackedCount = alerts.filter((a) => !a.acknowledged).length;
  const pendingIronSucrose = anemiaQueue.filter(
    (a) => a.needsIronSucroseReferral && !a.ironSucroseApproved
  ).length;
  const activeTitle = NAV_ITEMS.find((n) => n.index === activeNav)?.label ?? 'Triage Queue';

  return (
    <div className="flex h-screen w-full overflow-hidden bg-[#F7F9FC] text-[#172B4D]">
      {/* Compact Minimal Sidebar */}
      <aside
        className={`flex flex-col border-r border-[#E8EDF3] bg-white transition-all duration-200 ${
          collapsed ? 'w-16' : 'w-60'
        }`}
      >
        <div className="flex h-14 items-center justify-between border-b border-[#E8EDF3] px-3.5">
          {!collapsed && (
            <div className="flex items-center gap-2.5">
              <div className="flex h-7 w-7 items-center justify-center rounded-md bg-[#2563EB] text-white">
                <Activity className="h-4 w-4" />
              </div>
              <span className="text-sm font-semibold tracking-tight text-[#172B4D]">
                Chiguru PHC
              </span>
            </div>
          )}
          <button
            onClick={() => setCollapsed((c) => !c)}
            className="rounded-md p-1 text-[#718096] hover:bg-[#F7F9FC] hover:text-[#172B4D]"
            title={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          >
            {collapsed ? (
              <ChevronRight className="h-4 w-4" />
            ) : (
              <ChevronLeft className="h-4 w-4" />
            )}
          </button>
        </div>

        <nav className="flex-1 space-y-0.5 overflow-y-auto p-2">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = activeNav === item.index;
            const badge =
              item.index === 0 && unackedCount > 0
                ? unackedCount
                : item.index === 3 && pendingIronSucrose > 0
                ? pendingIronSucrose
                : null;

            return (
              <button
                key={item.index}
                onClick={() => setActiveNav(item.index)}
                className={`flex w-full items-center justify-between rounded-md px-2.5 py-2 text-left text-[13px] font-medium transition-colors ${
                  isActive
                    ? 'bg-[#EFF6FF] text-[#2563EB]'
                    : 'text-[#4A5568] hover:bg-[#F7F9FC] hover:text-[#172B4D]'
                }`}
                title={item.label}
              >
                <div className="flex items-center gap-2.5 overflow-hidden">
                  <Icon
                    className={`h-4 w-4 shrink-0 ${
                      isActive ? 'text-[#2563EB]' : 'text-[#718096]'
                    }`}
                  />
                  {!collapsed && <span className="truncate">{item.label}</span>}
                </div>
                {badge !== null && !collapsed && (
                  <span
                    className={`ml-2 rounded px-1.5 py-0.5 text-[11px] font-semibold ${
                      item.index === 0 && activeP0Alerts.length > 0
                        ? 'bg-red-50 text-[#DC2626]'
                        : 'bg-[#F7F9FC] text-[#718096]'
                    }`}
                  >
                    {badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        {!collapsed && (
          <div className="border-t border-[#E8EDF3] px-3.5 py-3 text-xs">
            <div className="font-medium text-[#172B4D]">Dr. Ananya Rao</div>
            <div className="text-[11px] text-[#718096]">Shivamogga District</div>
          </div>
        )}
      </aside>

      {/* Main Content */}
      <div className="flex flex-1 flex-col overflow-hidden">
        {/* Compact Header */}
        <header className="flex h-14 shrink-0 items-center justify-between border-b border-[#E8EDF3] bg-white px-6">
          <h1 className="text-sm font-semibold text-[#172B4D]">{activeTitle}</h1>

          <div className="flex items-center gap-3 text-xs">
            <div className="hidden items-center gap-3 text-[#718096] md:flex">
              <span className="inline-flex items-center gap-1.5">
                <span
                  className={`h-1.5 w-1.5 rounded-full ${
                    supabaseLive ? 'bg-[#16A34A]' : 'bg-[#D97706]'
                  }`}
                />
                {supabaseLive ? 'Supabase Live' : 'Demo Mode'}
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span
                  className={`h-1.5 w-1.5 rounded-full ${
                    firebaseLive ? 'bg-[#16A34A]' : 'bg-[#2563EB]'
                  }`}
                />
                {firebaseLive ? 'RTDB Live' : 'Firebase Ready'}
              </span>
            </div>

            <div className="h-4 w-px bg-[#E8EDF3] hidden md:block" />

            <button
              onClick={simulateP0Emergency}
              className="inline-flex items-center gap-1.5 rounded-md border border-red-200 bg-red-50 px-2.5 py-1.5 text-xs font-medium text-[#DC2626] hover:bg-red-100"
            >
              <Bell className="h-3.5 w-3.5" />
              Simulate P0
            </button>

            <button
              onClick={toggleAlarmMute}
              className="inline-flex items-center gap-1.5 rounded-md border border-[#E8EDF3] bg-white px-2.5 py-1.5 text-xs font-medium text-[#4A5568] hover:bg-[#F7F9FC]"
              title={alarmMuted ? 'Unmute P0 Audio Chime' : 'Mute P0 Audio Chime'}
            >
              {alarmMuted ? (
                <VolumeX className="h-3.5 w-3.5 text-[#718096]" />
              ) : (
                <Volume2 className="h-3.5 w-3.5 text-[#2563EB]" />
              )}
              {alarmMuted ? 'Muted' : 'Chime On'}
            </button>

            <span className="hidden font-mono text-xs text-[#718096] lg:inline">
              {clock}
            </span>
          </div>
        </header>

        {/* Global P0 Emergency Banner */}
        {activeP0Alerts.length > 0 && (
          <div className="flex flex-wrap items-center justify-between gap-3 border-b border-red-200 bg-red-50/90 px-6 py-2 text-xs">
            <div className="flex items-center gap-2.5 text-[#172B4D]">
              <AlertTriangle className="h-4 w-4 shrink-0 text-[#DC2626]" />
              <span>
                <strong className="text-[#DC2626]">
                  P0 CRITICAL ({activeP0Alerts.length}):
                </strong>{' '}
                <strong>{activeP0Alerts[0].patientName}</strong> — {activeP0Alerts[0].alertType}{' '}
                (BP {activeP0Alerts[0].systolicBp}/{activeP0Alerts[0].diastolicBp}, SpO2{' '}
                {activeP0Alerts[0].spo2}%)
              </span>
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={() => selectPatientAndInspect(activeP0Alerts[0].patientId)}
                className="rounded-md bg-[#DC2626] px-2.5 py-1 text-xs font-medium text-white hover:bg-red-700"
              >
                Inspect
              </button>
              <button
                onClick={() => acknowledgeAlert(activeP0Alerts[0].alertId)}
                className="rounded-md border border-red-200 bg-white px-2.5 py-1 text-xs font-medium text-[#DC2626] hover:bg-red-50"
              >
                Acknowledge
              </button>
            </div>
          </div>
        )}

        {/* Toast */}
        {toastMessage && (
          <div className="fixed bottom-5 right-5 z-50 flex items-center gap-2 rounded-lg border border-[#E8EDF3] bg-white px-3.5 py-2.5 text-xs font-medium text-[#172B4D] shadow-sm">
            <CheckCircle2 className="h-4 w-4 text-[#16A34A]" />
            <span>{toastMessage}</span>
            <button onClick={clearToast} className="ml-1 text-[#718096] hover:text-[#172B4D]">
              <X className="h-3.5 w-3.5" />
            </button>
          </div>
        )}

        {/* Main Workspace */}
        <main className="flex-1 overflow-y-auto p-6">{children}</main>
      </div>
    </div>
  );
}
