import '../models/domain_models.dart';

class PlanningResult {
  const PlanningResult({
    required this.slots,
    required this.unallocatedHours,
  });

  final List<TimelineSlot> slots;
  final double unallocatedHours;
}

class PlanningService {
  const PlanningService();

  PlanningResult distributeTask({
    required WorkTask task,
    required DateTime startDate,
    required List<UserAvailability> weeklyAvailability,
    required Set<DateTime> blockedDates,
    required Map<DateTime, double> alreadyPlannedHours,
  }) {
    final slots = <TimelineSlot>[];
    final availabilityByWeekday = {
      for (final entry in weeklyAvailability) entry.weekday: entry,
    };

    var remaining = task.remainingHours;
    var cursor = DateTime(startDate.year, startDate.month, startDate.day);
    var safetyCounter = 0;

    while (remaining > 0 && safetyCounter < 366) {
      final availability = availabilityByWeekday[cursor.weekday];
      final dayKey = DateTime(cursor.year, cursor.month, cursor.day);

      if (!blockedDates.contains(dayKey) &&
          availability != null &&
          !availability.isOff &&
          availability.hours > 0) {
        final consumed = alreadyPlannedHours[dayKey] ?? 0;
        final freeHours = (availability.hours - consumed).clamp(0, availability.hours);

        if (freeHours > 0) {
          final allocated = (remaining < freeHours ? remaining : freeHours).toDouble();
          slots.add(
            TimelineSlot(
              id: '${task.id}-${dayKey.toIso8601String()}',
              taskId: task.id,
              date: dayKey,
              plannedHours: allocated,
              startHour: 9 + consumed,
            ),
          );
          alreadyPlannedHours[dayKey] = consumed + allocated;
          remaining -= allocated;
        }
      }

      cursor = cursor.add(const Duration(days: 1));
      safetyCounter += 1;
    }

    return PlanningResult(
      slots: slots,
      unallocatedHours: double.parse(remaining.toStringAsFixed(2)),
    );
  }

  String pseudocode() {
    return '''
function distributeTask(task, userAvailability, existingSlots):
  remainingHours = task.estimatedHours - task.loggedHours
  currentDay = today()
  allocatedSlots = []

  while remainingHours > 0:
    dayRule = userAvailability[currentDay.weekday]

    if dayRule.isOff == true or currentDay in vacationRanges:
      currentDay = currentDay + 1 day
      continue

    plannedHoursToday = sum(existingSlots on currentDay)
    freeHoursToday = max(dayRule.hours - plannedHoursToday, 0)

    if freeHoursToday > 0:
      hoursForThisSlot = min(freeHoursToday, remainingHours)
      allocatedSlots.append(
        slot(taskId=task.id, date=currentDay, plannedHours=hoursForThisSlot)
      )
      remainingHours = remainingHours - hoursForThisSlot

    currentDay = currentDay + 1 day

  return {
    slots: allocatedSlots,
    unallocatedHours: remainingHours
  }
''';
  }
}
