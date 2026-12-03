import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

class DoctorAppointmentCard extends StatelessWidget {
  final Map<String, dynamic> appointmentData;
  final VoidCallback onTap;

  const DoctorAppointmentCard({
    super.key,
    required this.appointmentData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String name = appointmentData['patientname']?.toString() ?? 'No Name';
    final String initial = name.isNotEmpty && name != 'No Name'
        ? name.substring(0, 1).toUpperCase()
        : '?';
    final String date = appointmentData['date']?.toString() ?? 'No Date';
    final String time = appointmentData['time']?.toString() ?? 'No Time';

    return ChiguruClayCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      radius: 22,
      tint: ChiguruTheme.emeraldPrimary,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: ChiguruClay.insetWellDecoration(
              context,
              radius: 18,
              tint: ChiguruTheme.emeraldPrimary,
            ),
            child: Text(
              initial,
              style: const TextStyle(
                color: ChiguruTheme.emeraldPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ChiguruTheme.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 15,
                      color: ChiguruTheme.inkSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 13,
                        color: ChiguruTheme.inkSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: ChiguruTheme.inkSecondary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        time,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: ChiguruTheme.inkSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: ChiguruTheme.emeraldPrimary,
          ),
        ],
      ),
    );
  }
}
