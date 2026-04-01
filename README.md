# MBworkflow

MBworkflow is a Flutter Web SaaS foundation for:

- CRM hierarchy: company -> project -> phase -> task
- automatic planning against user availability
- time tracking and task completion
- invoice draft creation and XML export pipeline
- Firebase-based authentication and persistence

## Current stack

- Frontend: Flutter Web
- Backend: Firebase Auth + Cloud Firestore
- Planned server jobs: Cloud Functions for XML export and calendar sync

## Firebase

The project is wired to the Firebase web app for project `mbworkflow-8b9f6`.

Configured services in code:

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `firebase_analytics`

Before production usage, enable in Firebase Console:

- Authentication -> Email/Password
- Cloud Firestore
- App Check if needed

## Data model

Core CRM hierarchy:

```text
Company 1---N Project
Project 1---N Phase
Phase 1---N Task
```

Operational entities:

```text
User 1---N AvailabilityRule
User 1---N TimelineSlot
Company 1---N Invoice
Invoice 1---N InvoiceLine
Task 1---N TimelineSlot
```

Current Firestore shape:

```text
users/{userId}/availability/{weekday}
users/{userId}/timelineSlots/{slotId}
users/{userId}/companies/{companyId}
users/{userId}/projects/{projectId}
users/{userId}/phases/{phaseId}
users/{userId}/tasks/{taskId}
users/{userId}/invoices/{invoiceId}
```

## Timeline engine

The planning algorithm:

1. reads the user weekly availability table;
2. skips OFF days automatically;
3. subtracts already-planned hours from each working day;
4. allocates remaining task hours day by day until the deadline;
5. returns unallocated hours if capacity is insufficient.

See `lib/services/planning_service.dart` for the implementation and pseudocode.

## Analytics events

Current web analytics events:

- `app_open`
- `login`
- `sign_up`
- `screen_view`
- `seed_workspace`
- `task_time_changed`
- `task_completed`
- `timeline_slot_moved`
- `timeline_slot_resized`

## Suggested next steps

- Add CRUD forms for companies, projects, phases and tasks
- Add Cloud Functions for FatturaPA XML generation
- Add real task completion and logged-time writes
- Add Google Calendar sync and CalDAV/ICS export for Apple Calendar
- Add Firebase Messaging only if you want real browser push notifications
