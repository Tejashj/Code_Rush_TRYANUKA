'use client';

import React, { Suspense } from 'react';
import { CommandCenterProvider, useCommandCenter } from '@/context/CommandCenterContext';
import { CommandShell } from '@/components/shell/CommandShell';
import { TriageQueueView } from '@/components/modules/TriageQueueView';
import { CohortRegistryView } from '@/components/modules/CohortRegistryView';
import { PatientInspectorView } from '@/components/modules/PatientInspectorView';
import { AnemiaQueueView } from '@/components/modules/AnemiaQueueView';
import { ReferralDispatchView } from '@/components/modules/ReferralDispatchView';
import { DistrictAnalyticsView } from '@/components/modules/DistrictAnalyticsView';
import { MedMeshGatewayView } from '@/components/modules/MedMeshGatewayView';

function ActiveModuleRenderer() {
  const { activeNav } = useCommandCenter();

  switch (activeNav) {
    case 0:
      return <TriageQueueView />;
    case 1:
      return <CohortRegistryView />;
    case 2:
      return <PatientInspectorView />;
    case 3:
      return <AnemiaQueueView />;
    case 4:
      return <ReferralDispatchView />;
    case 5:
      return <DistrictAnalyticsView />;
    case 6:
      return <MedMeshGatewayView />;
    default:
      return <TriageQueueView />;
  }
}

export default function HomePage() {
  return (
    <Suspense fallback={<div className="flex h-screen items-center justify-center bg-slate-950 text-slate-300">Loading Chiguru Command Center...</div>}>
      <CommandCenterProvider>
        <CommandShell>
          <ActiveModuleRenderer />
        </CommandShell>
      </CommandCenterProvider>
    </Suspense>
  );
}
