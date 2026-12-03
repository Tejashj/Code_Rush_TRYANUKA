import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/theme/clinical_theme.dart';
import '../../asha_ops/widgets/asha_field_ops_panel.dart';
import '../providers/cohort_providers.dart';

class CohortRegistryView extends ConsumerWidget {
  const CohortRegistryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: ClinicalTheme.bgSurface,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: ClinicalTheme.primaryTeal,
              labelColor: ClinicalTheme.primaryTeal,
              unselectedLabelColor: ClinicalTheme.textSecondary,
              tabs: [
                Tab(
                  icon: Icon(Icons.table_chart_outlined, size: 17),
                  text: 'Mother Cohort Registry',
                ),
                Tab(
                  icon: Icon(Icons.directions_walk_rounded, size: 17),
                  text: 'ASHA Field Ops & Sync Telemetry',
                ),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _MotherCohortTableTab(),
                AshaFieldOpsPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MotherCohortTableTab extends ConsumerWidget {
  const _MotherCohortTableTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cohortAsync = ref.watch(filteredCohortProvider);
    final phcs = ref.watch(availablePhcsProvider);
    final selectedPhc = ref.watch(cohortPhcFilterProvider);
    final selectedSeverity = ref.watch(cohortSeverityFilterProvider);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: const BoxDecoration(
            color: ClinicalTheme.bgSurface,
            border: Border(bottom: BorderSide(color: ClinicalTheme.borderSubtle)),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search mother, ASHA worker, phone, or PHC...',
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                  ),
                  onChanged: (value) =>
                      ref.read(cohortSearchQueryProvider.notifier).state = value,
                ),
              ),
              DropdownButtonHideUnderline(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: ClinicalTheme.bgElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ClinicalTheme.borderSubtle),
                  ),
                  child: DropdownButton<String>(
                    value: phcs.contains(selectedPhc) ? selectedPhc : 'All PHCs',
                    dropdownColor: ClinicalTheme.bgElevated,
                    items: phcs
                        .map((phc) => DropdownMenuItem(value: phc, child: Text(phc)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(cohortPhcFilterProvider.notifier).state = val;
                      }
                    },
                  ),
                ),
              ),
              ...[
                (null, 'All Risks'),
                (RiskSeverity.critical, 'P0 Critical'),
                (RiskSeverity.high, 'P1 High'),
                (RiskSeverity.moderate, 'P2 Moderate'),
                (RiskSeverity.low, 'Low'),
              ].map((entry) {
                final isSelected = selectedSeverity == entry.$1;
                final color = entry.$1 == null
                    ? ClinicalTheme.primaryTeal
                    : ClinicalTheme.severityColor(entry.$1!);
                return ChoiceChip(
                  label: Text(
                    entry.$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.black : color,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: color,
                  backgroundColor: color.withValues(alpha: 0.08),
                  side: BorderSide(color: color.withValues(alpha: 0.35)),
                  onSelected: (_) =>
                      ref.read(cohortSeverityFilterProvider.notifier).state = entry.$1,
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: cohortAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error loading cohort: $err')),
            data: (rows) {
              if (rows.isEmpty) {
                return const Center(
                  child: Text(
                    'No mothers match the selected PHC or search filter.',
                    style: TextStyle(color: ClinicalTheme.textSecondary),
                  ),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ClinicalTheme.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ClinicalTheme.borderSubtle),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 24,
                      headingRowHeight: 46,
                      dataRowMinHeight: 56,
                      dataRowMaxHeight: 64,
                      columns: const [
                        DataColumn(label: Text('MOTHER')),
                        DataColumn(label: Text('PHC CENTER')),
                        DataColumn(label: Text('GESTATION')),
                        DataColumn(label: Text('ASHA WORKER')),
                        DataColumn(label: Text('LAST BP')),
                        DataColumn(label: Text('SpO₂')),
                        DataColumn(label: Text('HEMOGLOBIN')),
                        DataColumn(label: Text('RISK SCORE')),
                        DataColumn(label: Text('INSPECT')),
                      ],
                      rows: rows.map((row) {
                        final sevColor = ClinicalTheme.severityColor(row.riskSeverity);
                        return DataRow(
                          cells: [
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    row.profile.fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: ClinicalTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    row.profile.phoneNumber ?? row.profile.id,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: ClinicalTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(row.phcCenter)),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ClinicalTheme.bgElevated,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'W${row.gestationalWeek}',
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            DataCell(Text(row.ashaWorkerName)),
                            DataCell(
                              Text(
                                row.formattedBp,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: (row.latestVitals?.systolicBp ?? 0) >= 140
                                      ? ClinicalTheme.p0Red
                                      : ClinicalTheme.textPrimary,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                row.formattedSpo2,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: (row.latestVitals?.spO2 ?? 100) < 94
                                      ? ClinicalTheme.p1Amber
                                      : ClinicalTheme.primaryTeal,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                row.formattedHemoglobin,
                                style: TextStyle(
                                  color: (row.latestVitals?.hemoglobin ?? 12) < 10.5
                                      ? ClinicalTheme.p1Amber
                                      : ClinicalTheme.textPrimary,
                                ),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: sevColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: sevColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  '${row.riskSeverity.priorityTier} • ${row.latestRiskScore.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: sevColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  ref.read(selectedPatientIdProvider.notifier).state =
                                      row.profile.id;
                                  ref.read(activeNavigationIndexProvider.notifier).state =
                                      2;
                                },
                                icon: const Icon(Icons.biotech_rounded, size: 16),
                                label: const Text('Deep-Dive'),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
