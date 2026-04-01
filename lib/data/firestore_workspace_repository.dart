import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/domain_models.dart';
import 'sample_data.dart';

class WorkspaceSnapshot {
  const WorkspaceSnapshot({
    required this.companies,
    required this.projects,
    required this.phases,
    required this.tasks,
    required this.availability,
    required this.vacations,
    required this.plannedSlots,
    required this.invoiceDrafts,
  });

  final List<Company> companies;
  final List<Project> projects;
  final List<ProjectPhase> phases;
  final List<WorkTask> tasks;
  final List<UserAvailability> availability;
  final List<VacationPeriod> vacations;
  final List<TimelineSlot> plannedSlots;
  final List<InvoiceDraft> invoiceDrafts;

  bool get isEmpty =>
      companies.isEmpty &&
      projects.isEmpty &&
      phases.isEmpty &&
      tasks.isEmpty &&
      availability.isEmpty &&
      vacations.isEmpty &&
      plannedSlots.isEmpty &&
      invoiceDrafts.isEmpty;

  static const empty = WorkspaceSnapshot(
    companies: [],
    projects: [],
    phases: [],
    tasks: [],
    availability: [],
    vacations: [],
    plannedSlots: [],
    invoiceDrafts: [],
  );

  WorkspaceSnapshot copyWith({
    List<Company>? companies,
    List<Project>? projects,
    List<ProjectPhase>? phases,
    List<WorkTask>? tasks,
    List<UserAvailability>? availability,
    List<VacationPeriod>? vacations,
    List<TimelineSlot>? plannedSlots,
    List<InvoiceDraft>? invoiceDrafts,
  }) {
    return WorkspaceSnapshot(
      companies: companies ?? this.companies,
      projects: projects ?? this.projects,
      phases: phases ?? this.phases,
      tasks: tasks ?? this.tasks,
      availability: availability ?? this.availability,
      vacations: vacations ?? this.vacations,
      plannedSlots: plannedSlots ?? this.plannedSlots,
      invoiceDrafts: invoiceDrafts ?? this.invoiceDrafts,
    );
  }
}

class FirestoreWorkspaceRepository {
  FirestoreWorkspaceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _userCollection(
    String userId,
    String name,
  ) {
    return _firestore.collection('users').doc(userId).collection(name);
  }

  Stream<WorkspaceSnapshot> watchWorkspace(String userId) {
    final controller = StreamController<WorkspaceSnapshot>();

    var companies = <Company>[];
    var projects = <Project>[];
    var phases = <ProjectPhase>[];
    var tasks = <WorkTask>[];
    var availability = <UserAvailability>[];
    var vacations = <VacationPeriod>[];
    var slots = <TimelineSlot>[];
    var invoices = <InvoiceDraft>[];

    void emit() {
      if (controller.isClosed) {
        return;
      }
      controller.add(
        WorkspaceSnapshot(
          companies: [...companies]..sort((a, b) => a.name.compareTo(b.name)),
          projects: [...projects]..sort((a, b) => a.name.compareTo(b.name)),
          phases: [...phases]..sort((a, b) => a.order.compareTo(b.order)),
          tasks: [...tasks]..sort((a, b) => a.deadline.compareTo(b.deadline)),
          availability: [...availability]..sort((a, b) => a.weekday.compareTo(b.weekday)),
          vacations: [...vacations]..sort((a, b) => a.startDate.compareTo(b.startDate)),
          plannedSlots: [...slots]..sort((a, b) => a.date.compareTo(b.date)),
          invoiceDrafts: [...invoices]..sort((a, b) => a.number.compareTo(b.number)),
        ),
      );
    }

    void emitError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }

    emit();

    final subscriptions = <StreamSubscription<dynamic>>[
      _userCollection(userId, 'companies').snapshots().listen(
        (snapshot) {
          companies = snapshot.docs
              .map((doc) => Company.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'projects').snapshots().listen(
        (snapshot) {
          projects = snapshot.docs
              .map((doc) => Project.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'phases').snapshots().listen(
        (snapshot) {
          phases = snapshot.docs
              .map((doc) => ProjectPhase.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'tasks').snapshots().listen(
        (snapshot) {
          tasks = snapshot.docs
              .map((doc) => WorkTask.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'availability').snapshots().listen(
        (snapshot) {
          availability = snapshot.docs
              .map((doc) => UserAvailability.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'vacations').snapshots().listen(
        (snapshot) {
          vacations = snapshot.docs
              .map((doc) => VacationPeriod.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'timelineSlots').snapshots().listen(
        (snapshot) {
          slots = snapshot.docs
              .map((doc) => TimelineSlot.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
      _userCollection(userId, 'invoices').snapshots().listen(
        (snapshot) {
          invoices = snapshot.docs
              .map((doc) => InvoiceDraft.fromMap(doc.id, doc.data()))
              .toList();
          emit();
        },
        onError: emitError,
      ),
    ];

    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };

    return controller.stream;
  }

  Future<void> seedWorkspace(String userId) async {
    final existing = await _userCollection(userId, 'companies').limit(1).get();
    if (existing.docs.isNotEmpty) {
      return;
    }

    final workspace = buildDemoWorkspace(userId);
    final batch = _firestore.batch();

    for (final company in workspace.companies) {
      batch.set(_userCollection(userId, 'companies').doc(company.id), company.toMap());
    }
    for (final project in workspace.projects) {
      batch.set(_userCollection(userId, 'projects').doc(project.id), project.toMap());
    }
    for (final phase in workspace.phases) {
      batch.set(_userCollection(userId, 'phases').doc(phase.id), phase.toMap());
    }
    for (final task in workspace.tasks) {
      batch.set(_userCollection(userId, 'tasks').doc(task.id), task.toMap());
    }
    for (final entry in workspace.availability) {
      batch.set(
        _userCollection(userId, 'availability').doc(entry.weekday.toString()),
        entry.toMap(),
      );
    }
    for (final vacation in workspace.vacations) {
      batch.set(_userCollection(userId, 'vacations').doc(vacation.id), vacation.toMap());
    }
    for (final slot in workspace.plannedSlots) {
      batch.set(_userCollection(userId, 'timelineSlots').doc(slot.id), slot.toMap());
    }
    for (final invoice in workspace.invoiceDrafts) {
      batch.set(_userCollection(userId, 'invoices').doc(invoice.id), invoice.toMap());
    }

    await batch.commit();
  }

  Future<void> updateAvailability(String userId, UserAvailability entry) {
    return _userCollection(userId, 'availability')
        .doc(entry.weekday.toString())
        .set(entry.toMap(), SetOptions(merge: true));
  }

  Future<void> createVacation(String userId, VacationPeriod vacation) {
    return _userCollection(userId, 'vacations').doc(vacation.id).set(vacation.toMap());
  }

  Future<void> deleteVacation(String userId, String vacationId) {
    return _userCollection(userId, 'vacations').doc(vacationId).delete();
  }

  Future<void> createCompany(String userId, Company company) {
    return _userCollection(userId, 'companies').doc(company.id).set(company.toMap());
  }

  Future<void> updateCompany(String userId, Company company) {
    return _userCollection(userId, 'companies')
        .doc(company.id)
        .set(company.toMap(), SetOptions(merge: true));
  }

  Future<void> createTask(String userId, WorkTask task) {
    return _userCollection(userId, 'tasks').doc(task.id).set(task.toMap());
  }

  Future<void> updateTask(String userId, WorkTask task) {
    return _userCollection(userId, 'tasks')
        .doc(task.id)
        .set(task.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteTask(String userId, String taskId) {
    return _userCollection(userId, 'tasks').doc(taskId).delete();
  }

  Future<void> updateTimelineSlot(String userId, TimelineSlot slot) {
    return _userCollection(userId, 'timelineSlots')
        .doc(slot.id)
        .set(slot.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteTimelineSlot(String userId, String slotId) {
    return _userCollection(userId, 'timelineSlots').doc(slotId).delete();
  }

  Future<void> replaceTimelineSlots(
    String userId,
    List<TimelineSlot> slots,
  ) async {
    final existing = await _userCollection(userId, 'timelineSlots').get();
    final batch = _firestore.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final slot in slots) {
      batch.set(_userCollection(userId, 'timelineSlots').doc(slot.id), slot.toMap());
    }
    await batch.commit();
  }

  Future<void> removeTimelineSlotsForTask(String userId, String taskId) async {
    final query = await _userCollection(userId, 'timelineSlots')
        .where('taskId', isEqualTo: taskId)
        .get();
    final batch = _firestore.batch();
    for (final doc in query.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
