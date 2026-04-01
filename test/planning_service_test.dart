import 'package:flutter_test/flutter_test.dart';
import 'package:mbworkflow/models/domain_models.dart';
import 'package:mbworkflow/services/planning_service.dart';

void main() {
  group('PlanningService', () {
    test('distributes hours only on available workdays before deadline', () {
      final service = const PlanningService();
      final result = service.distributeTask(
        task: WorkTask(
          id: 't1',
          companyId: 'company-1',
          projectId: 'project-1',
          phaseId: 'phase-1',
          assigneeId: 'user-1',
          name: 'Test task',
          estimatedHours: 8,
          loggedHours: 0,
          deadline: DateTime(2026, 4, 3),
          status: TaskStatus.planned,
          billable: true,
        ),
        startDate: DateTime(2026, 4, 1),
        weeklyAvailability: const [
          UserAvailability(weekday: DateTime.monday, hours: 0, isOff: true),
          UserAvailability(weekday: DateTime.tuesday, hours: 0, isOff: true),
          UserAvailability(weekday: DateTime.wednesday, hours: 4, isOff: false),
          UserAvailability(weekday: DateTime.thursday, hours: 2, isOff: false),
          UserAvailability(weekday: DateTime.friday, hours: 2, isOff: false),
          UserAvailability(weekday: DateTime.saturday, hours: 0, isOff: true),
          UserAvailability(weekday: DateTime.sunday, hours: 0, isOff: true),
        ],
        blockedDates: const {},
        alreadyPlannedHours: {},
      );

      expect(result.unallocatedHours, 0);
      expect(result.slots.length, 3);
      expect(result.slots[0].plannedHours, 4);
      expect(result.slots[1].plannedHours, 2);
      expect(result.slots[2].plannedHours, 2);
    });

    test('continues allocating after deadline when capacity before deadline is insufficient', () {
      final service = const PlanningService();
      final result = service.distributeTask(
        task: WorkTask(
          id: 't2',
          companyId: 'company-1',
          projectId: 'project-1',
          phaseId: 'phase-1',
          assigneeId: 'user-1',
          name: 'Overflow task',
          estimatedHours: 10,
          loggedHours: 0,
          deadline: DateTime(2026, 4, 2),
          status: TaskStatus.planned,
          billable: true,
        ),
        startDate: DateTime(2026, 4, 1),
        weeklyAvailability: const [
          UserAvailability(weekday: DateTime.wednesday, hours: 3, isOff: false),
          UserAvailability(weekday: DateTime.thursday, hours: 2, isOff: false),
        ],
        blockedDates: const {},
        alreadyPlannedHours: {},
      );

      expect(result.slots.length, 4);
      expect(result.unallocatedHours, 0);
      expect(result.slots.last.date.isAfter(DateTime(2026, 4, 2)), true);
    });

    test('skips vacation dates when distributing work', () {
      final service = const PlanningService();
      final result = service.distributeTask(
        task: WorkTask(
          id: 't3',
          companyId: 'company-1',
          projectId: 'project-1',
          phaseId: 'phase-1',
          assigneeId: 'user-1',
          name: 'Vacation skip',
          estimatedHours: 4,
          loggedHours: 0,
          deadline: DateTime(2026, 4, 3),
          status: TaskStatus.planned,
          billable: true,
        ),
        startDate: DateTime(2026, 4, 1),
        weeklyAvailability: const [
          UserAvailability(weekday: DateTime.wednesday, hours: 4, isOff: false),
          UserAvailability(weekday: DateTime.thursday, hours: 4, isOff: false),
        ],
        blockedDates: {DateTime(2026, 4, 1)},
        alreadyPlannedHours: {},
      );

      expect(result.slots.length, 1);
      expect(result.slots.single.date, DateTime(2026, 4, 2));
    });
  });
}
