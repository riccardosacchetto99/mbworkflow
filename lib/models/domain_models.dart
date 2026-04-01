import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskStatus { backlog, planned, inProgress, done }

enum InvoiceStatus { draft, readyForXml, exported }

TaskStatus parseTaskStatus(String? raw) {
  return TaskStatus.values.firstWhere(
    (value) => value.name == raw,
    orElse: () => TaskStatus.backlog,
  );
}

InvoiceStatus parseInvoiceStatus(String? raw) {
  return InvoiceStatus.values.firstWhere(
    (value) => value.name == raw,
    orElse: () => InvoiceStatus.draft,
  );
}

DateTime parseDate(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.now();
}

class Company {
  const Company({
    required this.id,
    required this.name,
    required this.vatNumber,
    required this.taxCode,
    required this.pec,
    required this.sdiCode,
    required this.email,
    required this.phone,
    required this.website,
    required this.addressLine,
    required this.city,
    required this.postalCode,
    required this.country,
    required this.contactPerson,
    required this.notes,
  });

  final String id;
  final String name;
  final String vatNumber;
  final String taxCode;
  final String pec;
  final String sdiCode;
  final String email;
  final String phone;
  final String website;
  final String addressLine;
  final String city;
  final String postalCode;
  final String country;
  final String contactPerson;
  final String notes;

  factory Company.fromMap(String id, Map<String, dynamic> map) {
    return Company(
      id: id,
      name: map['name'] as String? ?? '',
      vatNumber: map['vatNumber'] as String? ?? '',
      taxCode: map['taxCode'] as String? ?? '',
      pec: map['pec'] as String? ?? '',
      sdiCode: map['sdiCode'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      website: map['website'] as String? ?? '',
      addressLine: map['addressLine'] as String? ?? '',
      city: map['city'] as String? ?? '',
      postalCode: map['postalCode'] as String? ?? '',
      country: map['country'] as String? ?? '',
      contactPerson: map['contactPerson'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'vatNumber': vatNumber,
      'taxCode': taxCode,
      'pec': pec,
      'sdiCode': sdiCode,
      'email': email,
      'phone': phone,
      'website': website,
      'addressLine': addressLine,
      'city': city,
      'postalCode': postalCode,
      'country': country,
      'contactPerson': contactPerson,
      'notes': notes,
    };
  }

  Company copyWith({
    String? id,
    String? name,
    String? vatNumber,
    String? taxCode,
    String? pec,
    String? sdiCode,
    String? email,
    String? phone,
    String? website,
    String? addressLine,
    String? city,
    String? postalCode,
    String? country,
    String? contactPerson,
    String? notes,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      vatNumber: vatNumber ?? this.vatNumber,
      taxCode: taxCode ?? this.taxCode,
      pec: pec ?? this.pec,
      sdiCode: sdiCode ?? this.sdiCode,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      contactPerson: contactPerson ?? this.contactPerson,
      notes: notes ?? this.notes,
    );
  }
}

class Project {
  const Project({
    required this.id,
    required this.companyId,
    required this.name,
    required this.code,
    required this.status,
  });

  final String id;
  final String companyId;
  final String name;
  final String code;
  final String status;

  factory Project.fromMap(String id, Map<String, dynamic> map) {
    return Project(
      id: id,
      companyId: map['companyId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      code: map['code'] as String? ?? '',
      status: map['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'name': name,
      'code': code,
      'status': status,
    };
  }
}

class ProjectPhase {
  const ProjectPhase({
    required this.id,
    required this.projectId,
    required this.name,
    required this.order,
  });

  final String id;
  final String projectId;
  final String name;
  final int order;

  factory ProjectPhase.fromMap(String id, Map<String, dynamic> map) {
    return ProjectPhase(
      id: id,
      projectId: map['projectId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      order: map['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'name': name,
      'order': order,
    };
  }
}

class WorkTask {
  const WorkTask({
    required this.id,
    required this.companyId,
    required this.projectId,
    required this.phaseId,
    required this.assigneeId,
    required this.name,
    required this.estimatedHours,
    required this.loggedHours,
    required this.deadline,
    required this.status,
    required this.billable,
  });

  final String id;
  final String companyId;
  final String projectId;
  final String phaseId;
  final String assigneeId;
  final String name;
  final double estimatedHours;
  final double loggedHours;
  final DateTime deadline;
  final TaskStatus status;
  final bool billable;

  double get remainingHours =>
      (estimatedHours - loggedHours).clamp(0, estimatedHours).toDouble();

  factory WorkTask.fromMap(String id, Map<String, dynamic> map) {
    return WorkTask(
      id: id,
      companyId: map['companyId'] as String? ?? '',
      projectId: map['projectId'] as String? ?? '',
      phaseId: map['phaseId'] as String? ?? '',
      assigneeId: map['assigneeId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      estimatedHours: (map['estimatedHours'] as num? ?? 0).toDouble(),
      loggedHours: (map['loggedHours'] as num? ?? 0).toDouble(),
      deadline: parseDate(map['deadline']),
      status: parseTaskStatus(map['status'] as String?),
      billable: map['billable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'projectId': projectId,
      'phaseId': phaseId,
      'assigneeId': assigneeId,
      'name': name,
      'estimatedHours': estimatedHours,
      'loggedHours': loggedHours,
      'deadline': Timestamp.fromDate(deadline),
      'status': status.name,
      'billable': billable,
    };
  }

  WorkTask copyWith({
    String? id,
    String? companyId,
    String? projectId,
    String? phaseId,
    String? assigneeId,
    String? name,
    double? estimatedHours,
    double? loggedHours,
    DateTime? deadline,
    TaskStatus? status,
    bool? billable,
  }) {
    return WorkTask(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      projectId: projectId ?? this.projectId,
      phaseId: phaseId ?? this.phaseId,
      assigneeId: assigneeId ?? this.assigneeId,
      name: name ?? this.name,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      loggedHours: loggedHours ?? this.loggedHours,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      billable: billable ?? this.billable,
    );
  }
}

class UserAvailability {
  const UserAvailability({
    required this.weekday,
    required this.hours,
    required this.isOff,
  });

  final int weekday;
  final double hours;
  final bool isOff;

  factory UserAvailability.fromMap(String id, Map<String, dynamic> map) {
    return UserAvailability(
      weekday: map['weekday'] as int? ?? int.tryParse(id) ?? DateTime.monday,
      hours: (map['hours'] as num? ?? 0).toDouble(),
      isOff: map['isOff'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weekday': weekday,
      'hours': hours,
      'isOff': isOff,
    };
  }
}

class VacationPeriod {
  const VacationPeriod({
    required this.id,
    required this.startDate,
    required this.endDate,
    this.label = '',
  });

  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final String label;

  factory VacationPeriod.fromMap(String id, Map<String, dynamic> map) {
    return VacationPeriod(
      id: id,
      startDate: parseDate(map['startDate']),
      endDate: parseDate(map['endDate']),
      label: map['label'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'label': label,
    };
  }

  bool includes(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);
    return !normalizedDate.isBefore(normalizedStart) &&
        !normalizedDate.isAfter(normalizedEnd);
  }
}

class TimelineSlot {
  const TimelineSlot({
    required this.id,
    required this.taskId,
    required this.date,
    required this.plannedHours,
    required this.startHour,
  });

  final String id;
  final String taskId;
  final DateTime date;
  final double plannedHours;
  final double startHour;

  factory TimelineSlot.fromMap(String id, Map<String, dynamic> map) {
    return TimelineSlot(
      id: id,
      taskId: map['taskId'] as String? ?? '',
      date: parseDate(map['date']),
      plannedHours: (map['plannedHours'] as num? ?? 0).toDouble(),
      startHour: (map['startHour'] as num? ?? 9).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'date': Timestamp.fromDate(date),
      'plannedHours': plannedHours,
      'startHour': startHour,
    };
  }

  TimelineSlot copyWith({
    String? id,
    String? taskId,
    DateTime? date,
    double? plannedHours,
    double? startHour,
  }) {
    return TimelineSlot(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      date: date ?? this.date,
      plannedHours: plannedHours ?? this.plannedHours,
      startHour: startHour ?? this.startHour,
    );
  }
}

class InvoiceDraft {
  const InvoiceDraft({
    required this.id,
    required this.companyId,
    required this.number,
    required this.amount,
    required this.status,
  });

  final String id;
  final String companyId;
  final String number;
  final double amount;
  final InvoiceStatus status;

  factory InvoiceDraft.fromMap(String id, Map<String, dynamic> map) {
    return InvoiceDraft(
      id: id,
      companyId: map['companyId'] as String? ?? '',
      number: map['number'] as String? ?? '',
      amount: (map['amount'] as num? ?? 0).toDouble(),
      status: parseInvoiceStatus(map['status'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'number': number,
      'amount': amount,
      'status': status.name,
    };
  }
}
