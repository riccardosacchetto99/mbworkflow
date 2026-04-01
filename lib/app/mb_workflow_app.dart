import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/firestore_workspace_repository.dart';
import '../models/domain_models.dart';
import '../services/analytics_service.dart';
import '../services/planning_service.dart';

class MbWorkflowApp extends StatelessWidget {
  const MbWorkflowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.spaceGroteskTextTheme();

    return MaterialApp(
      title: 'MBworkflow',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [AnalyticsService.instance.observer],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2EDE3),
        textTheme: textTheme,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004E64),
          primary: const Color(0xFF004E64),
          secondary: const Color(0xFF8A5A44),
          surface: const Color(0xFFFCFAF5),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFCFAF5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFD8CCBB)),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return DashboardPage(user: snapshot.data!);
        }

        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;

  Future<void> _submit({required bool createUser}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (createUser) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        AnalyticsService.instance.logSignUp('password');
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        AnalyticsService.instance.logLogin('password');
      }
    } on FirebaseAuthException catch (error) {
      setState(() {
        _errorMessage = error.message ?? 'Authentication failed.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF004E64),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Firestore + Analytics + Planning',
            style: TextStyle(color: Colors.white),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'MBworkflow',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: const Color(0xFF102A43),
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        Text(
          'CRM, task planning, fatturazione e tracciamento eventi web in un unico workspace Firebase.',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF334E68),
                height: 1.5,
              ),
        ),
        const SizedBox(height: 20),
        const _FeatureLine('Autenticazione Firebase Auth'),
        const _FeatureLine('Persistenza Firestore per CRM e timeline'),
        const _FeatureLine('Analytics web per login e operativita task'),
        const _FeatureLine('Base pronta per notifiche e Cloud Functions'),
      ],
    );

    final form = Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Accesso operatore',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Email/password deve essere abilitato nel progetto Firebase.'),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Color(0xFF9F1239)),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isLoading ? null : () => _submit(createUser: false),
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Accedi'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => _submit(createUser: true),
                    child: const Text('Crea utente'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF2EDE3), Color(0xFFD8E2DC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 900;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: isCompact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            intro,
                            const SizedBox(height: 24),
                            form,
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 32),
                                child: intro,
                              ),
                            ),
                            Expanded(child: form),
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.user});

  final User user;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repository = FirestoreWorkspaceRepository();
  final _planner = const PlanningService();
  int selectedIndex = 0;
  late DateTime visibleWeekStart;

  @override
  void initState() {
    super.initState();
    visibleWeekStart = _startOfWeek(DateTime.now());
    AnalyticsService.instance.setUser(widget.user.uid);
    AnalyticsService.instance.logScreen('planning');
  }

  void _selectSection(int index) {
    setState(() => selectedIndex = index);
    final screens = ['planning', 'crm', 'tasks', 'settings'];
    AnalyticsService.instance.logScreen(screens[index]);
  }

  Future<void> _seedWorkspace() async {
    await _repository.seedWorkspace(widget.user.uid);
    await AnalyticsService.instance.logSeedWorkspace();
  }

  Future<void> _moveSlot(
    WorkspaceSnapshot workspace,
    TimelineSlot slot,
    DateTime newDate,
    double newStartHour,
  ) async {
    final updatedSlot = slot.copyWith(
      date: DateTime(newDate.year, newDate.month, newDate.day),
      startHour: newStartHour,
    );
    await _repository.updateTimelineSlot(widget.user.uid, updatedSlot);
    await AnalyticsService.instance.logTimelineSlotMoved();
  }

  Future<void> _resizeTaskEstimate(
    WorkspaceSnapshot workspace,
    TimelineSlot slot,
    double delta,
  ) async {
    final resizedHours = (slot.plannedHours + delta).clamp(0.5, 200.0).toDouble();
    final updatedSlot = slot.copyWith(plannedHours: resizedHours);
    await _repository.updateTimelineSlot(widget.user.uid, updatedSlot);
    await AnalyticsService.instance.logTimelineSlotResized();
  }

  Future<void> _createTask(
    WorkspaceSnapshot workspace,
    WorkTask task,
  ) async {
    await _repository.createTask(widget.user.uid, task);
  }

  Future<void> _scheduleTaskOnDay(
    WorkspaceSnapshot workspace,
    WorkTask task,
    DateTime startDate,
    double startHour,
  ) async {
    final normalizedDate = DateTime(startDate.year, startDate.month, startDate.day);
    final availability = workspace.availability.firstWhere(
      (entry) => entry.weekday == normalizedDate.weekday,
      orElse: () => const UserAvailability(weekday: 0, hours: 0, isOff: true),
    );
    if (availability.isOff || availability.hours <= 0 || _isVacationDay(workspace.vacations, normalizedDate)) {
      return;
    }

    final plannedHoursForDay = workspace.plannedSlots
        .where((slot) => _isSameDay(slot.date, normalizedDate))
        .fold<double>(0, (sum, slot) => sum + slot.plannedHours);
    final freeHours = (availability.hours - plannedHoursForDay).clamp(0, availability.hours).toDouble();
    if (freeHours <= 0) {
      return;
    }

    final slotHours = freeHours >= 1 ? 1.0 : freeHours;
    final slot = TimelineSlot(
      id: 'slot-${task.id}-${DateTime.now().microsecondsSinceEpoch}',
      taskId: task.id,
      date: normalizedDate,
      plannedHours: slotHours,
      startHour: _normalizeStartHourForDay(
        startHour: startHour,
        durationHours: slotHours,
        dayCapacity: availability.hours,
      ),
    );
    await _repository.updateTimelineSlot(widget.user.uid, slot);
  }

  Future<void> _updateTaskDefinition(
    WorkspaceSnapshot workspace,
    WorkTask task,
  ) async {
    await _repository.updateTask(widget.user.uid, task);
  }

  Future<void> _toggleTaskDone(WorkTask task, bool done) async {
    final nextTask = task.copyWith(
      status: done ? TaskStatus.done : TaskStatus.inProgress,
      loggedHours: done ? task.estimatedHours : task.loggedHours,
    );
    await _repository.updateTask(widget.user.uid, nextTask);
    if (done) {
      await _repository.removeTimelineSlotsForTask(widget.user.uid, task.id);
      await AnalyticsService.instance.logTaskCompleted();
    }
  }

  Future<void> _deleteTask(WorkTask task) async {
    await _repository.deleteTask(widget.user.uid, task.id);
    await _repository.removeTimelineSlotsForTask(widget.user.uid, task.id);
  }

  Future<void> _deleteTimelineSlot(TimelineSlot slot) async {
    await _repository.deleteTimelineSlot(widget.user.uid, slot.id);
  }

  Future<void> _createCompany(Company company) async {
    await _repository.createCompany(widget.user.uid, company);
  }

  Future<void> _updateCompany(Company company) async {
    await _repository.updateCompany(widget.user.uid, company);
  }

  Future<void> _toggleAvailability(
    WorkspaceSnapshot workspace,
    UserAvailability entry,
    bool isOff,
  ) async {
    final updatedEntry = UserAvailability(
      weekday: entry.weekday,
      hours: isOff ? 0 : (entry.hours == 0 ? 8 : entry.hours),
      isOff: isOff,
    );

    await _repository.updateAvailability(widget.user.uid, updatedEntry);
    final nextAvailability = workspace.availability
        .map((item) => item.weekday == entry.weekday ? updatedEntry : item)
        .toList();
    await _rebuildTimeline(workspace, nextAvailability, workspace.vacations);
  }

  Future<void> _createVacation(
    WorkspaceSnapshot workspace,
    VacationPeriod vacation,
  ) async {
    await _repository.createVacation(widget.user.uid, vacation);
    await _rebuildTimeline(
      workspace.copyWith(vacations: [...workspace.vacations, vacation]),
      workspace.availability,
      [...workspace.vacations, vacation],
    );
  }

  Future<void> _deleteVacation(
    WorkspaceSnapshot workspace,
    VacationPeriod vacation,
  ) async {
    await _repository.deleteVacation(widget.user.uid, vacation.id);
    final nextVacations = workspace.vacations.where((item) => item.id != vacation.id).toList();
    await _rebuildTimeline(
      workspace.copyWith(vacations: nextVacations),
      workspace.availability,
      nextVacations,
    );
  }

  Future<void> _rebuildTimeline(
    WorkspaceSnapshot workspace,
    List<UserAvailability> availability,
    List<VacationPeriod> vacations,
    {Map<String, DateTime>? forcedStarts}
  ) async {
    final alreadyPlanned = <DateTime, double>{};
    final nextSlots = <TimelineSlot>[];
    final activeTasks = workspace.tasks
        .where((task) => _taskRegistryStatus(task) == _TaskRegistryStatus.open)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    final blockedDates = _blockedDatesFromVacations(vacations);

    for (final task in activeTasks) {
      final startDate = forcedStarts?[task.id] ??
          _taskStartDate(workspace, task.id) ??
          DateTime.now();
      final result = _planner.distributeTask(
        task: task,
        startDate: startDate,
        weeklyAvailability: availability,
        blockedDates: blockedDates,
        alreadyPlannedHours: alreadyPlanned,
      );
      nextSlots.addAll(result.slots);
    }

    await _repository.replaceTimelineSlots(widget.user.uid, nextSlots);
  }

  void _shiftWeek(int delta) {
    setState(() {
      visibleWeekStart = visibleWeekStart.add(Duration(days: delta * 7));
    });
  }

  Future<void> _openCompanyDialog({
    required BuildContext context,
    Company? company,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: CompanyFormCard(
            company: company,
            onSubmit: company == null ? _createCompany : _updateCompany,
          ),
        ),
      ),
    );
  }

  Future<void> _openTaskDialog(
    BuildContext context,
    WorkspaceSnapshot workspace, {
    WorkTask? task,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: TaskCreationCard(
            workspace: workspace,
            userId: widget.user.uid,
            initialTask: task,
            onSubmit: (nextTask) => task == null
                ? _createTask(workspace, nextTask)
                : _updateTaskDefinition(workspace, nextTask),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = ['Planning', 'Aziende', 'Tasks', 'Impostazioni'];

    return StreamBuilder<WorkspaceSnapshot>(
      stream: _repository.watchWorkspace(widget.user.uid),
      initialData: WorkspaceSnapshot.empty,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return FirestoreErrorPage(
            error: snapshot.error.toString(),
            onSignOut: FirebaseAuth.instance.signOut,
          );
        }

        final workspace = snapshot.data ?? WorkspaceSnapshot.empty;
        final isPlanningSection = selectedIndex == 0;

        final content = isPlanningSection
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: workspace.isEmpty
                    ? EmptyWorkspaceCard(
                        onSeed: _seedWorkspace,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ActionToolbar(
                            onAddCompany: () => _openCompanyDialog(context: context),
                            onAddTask: () => _openTaskDialog(context, workspace),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: TimelinePlannerCard(
                              workspace: workspace,
                              onMoveSlot: (slot, date, startHour) =>
                                  _moveSlot(workspace, slot, date, startHour),
                              onResizeSlot: (slot, delta) =>
                                  _resizeTaskEstimate(workspace, slot, delta),
                              onToggleTaskDone: _toggleTaskDone,
                              onEditTask: (task) =>
                                  _openTaskDialog(context, workspace, task: task),
                              onDeleteTimelineSlot: _deleteTimelineSlot,
                              visibleWeekStart: visibleWeekStart,
                              onShiftWeek: _shiftWeek,
                              onScheduleTask: (task, date, startHour) =>
                                  _scheduleTaskOnDay(workspace, task, date, startHour),
                              onCommitResize: (slot, delta) =>
                                  _resizeTaskEstimate(workspace, slot, delta),
                              onResizeStateChanged: (_) {},
                              expandToFill: true,
                              showIntro: false,
                            ),
                          ),
                        ],
                      ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _MetricCard(
                    title: 'Ore pianificate',
                    value:
                        '${workspace.plannedSlots.fold<double>(0, (sum, slot) => sum + slot.plannedHours).toStringAsFixed(1)}h',
                    detail: 'Firestore timelineSlots',
                  ),
                  _MetricCard(
                    title: 'Task aperti',
                    value: '${workspace.tasks.where((task) => task.status != TaskStatus.done).length}',
                    detail: 'Firestore tasks',
                  ),
                  _MetricCard(
                    title: 'Bozze fatture',
                    value: '${workspace.invoiceDrafts.length}',
                    detail: 'Firestore invoices',
                  ),
                  _MetricCard(
                    title: 'Utente',
                    value: widget.user.email ?? 'Operatore',
                    detail: widget.user.uid,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ActionToolbar(
                onAddCompany: () => _openCompanyDialog(context: context),
                onAddTask: () => _openTaskDialog(context, workspace),
              ),
              const SizedBox(height: 24),
              if (workspace.isEmpty)
                EmptyWorkspaceCard(
                  onSeed: _seedWorkspace,
                )
              else if (selectedIndex == 1) ...[
                const _SectionTitle(
                  title: 'Anagrafiche aziende',
                  subtitle: 'Gestione clienti in tempo reale con dati fiscali, contatti e overview stile CRM professionale.',
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 1180) {
                      return Column(
                        children: [
                          CompanyPortfolioCard(
                            workspace: workspace,
                            onEditCompany: (company) =>
                                _openCompanyDialog(context: context, company: company),
                          ),
                          const SizedBox(height: 16),
                          CrmHierarchyCard(workspace: workspace, expandedMode: true),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CompanyPortfolioCard(
                                workspace: workspace,
                                onEditCompany: (company) => _openCompanyDialog(
                                  context: context,
                                  company: company,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CrmHierarchyCard(workspace: workspace, expandedMode: true),
                      ],
                    );
                  },
                ),
              ] else if (selectedIndex == 2) ...[
                const _SectionTitle(
                  title: 'Tasks',
                  subtitle: 'Registro completo dei task CRM con stato operativo e azioni rapide.',
                ),
                const SizedBox(height: 16),
                TaskRegistryCard(
                  workspace: workspace,
                  tasks: workspace.tasks,
                  onToggleTaskDone: _toggleTaskDone,
                  onEditTask: (task) => _openTaskDialog(context, workspace, task: task),
                  onDeleteTask: _deleteTask,
                ),
              ] else if (selectedIndex == 3) ...[
                const _SectionTitle(
                  title: 'Impostazioni',
                  subtitle: 'Disponibilita settimanale e ferie bloccano la timeline e la pianificazione automatica.',
                ),
                const SizedBox(height: 16),
                AvailabilityCard(
                  availability: workspace.availability,
                  onToggleOff: (entry, value) =>
                      _toggleAvailability(workspace, entry, value),
                ),
                const SizedBox(height: 16),
                VacationSettingsCard(
                  vacations: workspace.vacations,
                  onCreateVacation: (vacation) => _createVacation(workspace, vacation),
                  onDeleteVacation: (vacation) => _deleteVacation(workspace, vacation),
                ),
              ],
                  ],
                ),
              );

        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 960;

            if (isCompact) {
              return Scaffold(
                body: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MBworkflow',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF102A43),
                                  ),
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(
                                  sections.length,
                                  (index) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(sections[index]),
                                      selected: selectedIndex == index,
                                      onSelected: (_) => _selectSection(index),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: content),
                    ],
                  ),
                ),
                floatingActionButton: FloatingActionButton.small(
                  onPressed: FirebaseAuth.instance.signOut,
                  child: const Icon(Icons.logout),
                ),
              );
            }

            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: _selectSection,
                    backgroundColor: const Color(0xFF102A43),
                    indicatorColor: const Color(0xFF8A5A44),
                    selectedIconTheme: const IconThemeData(color: Colors.white),
                    selectedLabelTextStyle: const TextStyle(color: Colors.white),
                    unselectedIconTheme: const IconThemeData(color: Color(0xFFD9E2EC)),
                    unselectedLabelTextStyle: const TextStyle(color: Color(0xFFD9E2EC)),
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          'MBworkflow',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    labelType: NavigationRailLabelType.all,
                    destinations: sections
                        .map(
                          (section) => NavigationRailDestination(
                            icon: const Icon(Icons.circle_outlined),
                            selectedIcon: const Icon(Icons.circle),
                            label: Text(section),
                          ),
                        )
                        .toList(),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: IconButton(
                          onPressed: FirebaseAuth.instance.signOut,
                          color: Colors.white,
                          icon: const Icon(Icons.logout),
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: content),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class EmptyWorkspaceCard extends StatelessWidget {
  const EmptyWorkspaceCard({super.key, required this.onSeed});

  final Future<void> Function() onSeed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workspace Firestore vuoto',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Nessun dato CRM trovato per questo utente. Puoi caricare un seed iniziale su Firestore per iniziare subito a usare la piattaforma.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onSeed,
              child: const Text('Carica seed demo su Firestore'),
            ),
          ],
        ),
      ),
    );
  }
}

class FirestoreErrorPage extends StatelessWidget {
  const FirestoreErrorPage({
    super.key,
    required this.error,
    required this.onSignOut,
  });

  final String error;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Errore Firestore',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'L autenticazione puo essere riuscita, ma il CRM non riesce a leggere il workspace da Firestore.',
                    ),
                    const SizedBox(height: 12),
                    SelectableText(error),
                    const SizedBox(height: 16),
                    const Text(
                      'Controlla in Firebase Console: Firestore attivo e regole che permettano accesso a users/{uid}/... per l utente autenticato.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onSignOut,
                      child: const Text('Esci'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.north_east, size: 18, color: Color(0xFF8A5A44)),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.detail,
  });

  final String title;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(detail, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF102A43),
              ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF486581),
              ),
        ),
      ],
    );
  }
}

class ActionToolbar extends StatelessWidget {
  const ActionToolbar({
    super.key,
    required this.onAddCompany,
    required this.onAddTask,
  });

  final VoidCallback onAddCompany;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onAddTask,
              icon: const Icon(Icons.add_task),
              label: const Text('Aggiungi task'),
            ),
            OutlinedButton.icon(
              onPressed: onAddCompany,
              icon: const Icon(Icons.domain_add),
              label: const Text('Aggiungi societa'),
            ),
            const Text('Creazioni e modifiche avvengono da popup dedicati.'),
          ],
        ),
      ),
    );
  }
}

class ExecutiveSummaryCard extends StatelessWidget {
  const ExecutiveSummaryCard({super.key, required this.workspace});

  final WorkspaceSnapshot workspace;

  @override
  Widget build(BuildContext context) {
    final billableHours = workspace.tasks.fold<double>(
      0,
      (sum, task) => sum + (task.billable ? task.estimatedHours : 0),
    );
    final overdue = workspace.tasks.where(
      (task) => task.status != TaskStatus.done && task.deadline.isBefore(DateTime.now()),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _KpiTile(
              title: 'Clienti attivi',
              value: '${workspace.companies.length}',
              subtitle: 'Anagrafiche realtime',
            ),
            _KpiTile(
              title: 'Progetti attivi',
              value: '${workspace.projects.length}',
              subtitle: 'Portfolio operativo',
            ),
            _KpiTile(
              title: 'Ore fatturabili',
              value: '${billableHours.toStringAsFixed(1)}h',
              subtitle: 'Da task e fasi correnti',
            ),
            _KpiTile(
              title: 'Task critici',
              value: '${overdue.length}',
              subtitle: 'Scaduti o in ritardo',
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3EC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(subtitle),
        ],
      ),
    );
  }
}

class CompanyPortfolioCard extends StatelessWidget {
  const CompanyPortfolioCard({
    super.key,
    required this.workspace,
    required this.onEditCompany,
  });

  final WorkspaceSnapshot workspace;
  final void Function(Company company) onEditCompany;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio clienti',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vista compatta in stile Teamleader: fiscale, referente, canali e volume operativo.',
            ),
            const SizedBox(height: 16),
            ...workspace.companies.map((company) {
              final projectCount = workspace.projects.where((project) => project.companyId == company.id).length;
              final taskCount = workspace.projects
                  .where((project) => project.companyId == company.id)
                  .map((project) => workspace.phases.where((phase) => phase.projectId == project.id))
                  .expand((phases) => phases)
                  .map((phase) => workspace.tasks.where((task) => task.phaseId == phase.id))
                  .expand((tasks) => tasks)
                  .length;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 270,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            company.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text('${company.city}, ${company.country}'),
                          Text('Referente: ${company.contactPerson.isEmpty ? '-' : company.contactPerson}'),
                        ],
                      ),
                    ),
                    _Badge(label: 'VAT ${company.vatNumber}'),
                    _Badge(label: 'PEC ${company.pec.isEmpty ? '-' : company.pec}'),
                    _Badge(label: '$projectCount progetti'),
                    _Badge(label: '$taskCount task'),
                    IconButton(
                      onPressed: () => onEditCompany(company),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}

class CompanyFormCard extends StatefulWidget {
  const CompanyFormCard({
    super.key,
    this.company,
    required this.onSubmit,
  });

  final Company? company;
  final Future<void> Function(Company company) onSubmit;

  @override
  State<CompanyFormCard> createState() => _CompanyFormCardState();
}

class _CompanyFormCardState extends State<CompanyFormCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _vat;
  late final TextEditingController _taxCode;
  late final TextEditingController _pec;
  late final TextEditingController _sdi;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _website;
  late final TextEditingController _address;
  late final TextEditingController _city;
  late final TextEditingController _postal;
  late final TextEditingController _country;
  late final TextEditingController _contact;
  late final TextEditingController _notes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final company = widget.company;
    _name = TextEditingController(text: company?.name ?? '');
    _vat = TextEditingController(text: company?.vatNumber ?? '');
    _taxCode = TextEditingController(text: company?.taxCode ?? '');
    _pec = TextEditingController(text: company?.pec ?? '');
    _sdi = TextEditingController(text: company?.sdiCode ?? '');
    _email = TextEditingController(text: company?.email ?? '');
    _phone = TextEditingController(text: company?.phone ?? '');
    _website = TextEditingController(text: company?.website ?? '');
    _address = TextEditingController(text: company?.addressLine ?? '');
    _city = TextEditingController(text: company?.city ?? '');
    _postal = TextEditingController(text: company?.postalCode ?? '');
    _country = TextEditingController(text: company?.country.isNotEmpty == true ? company!.country : 'Italia');
    _contact = TextEditingController(text: company?.contactPerson ?? '');
    _notes = TextEditingController(text: company?.notes ?? '');
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _vat,
      _taxCode,
      _pec,
      _sdi,
      _email,
      _phone,
      _website,
      _address,
      _city,
      _postal,
      _country,
      _contact,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    try {
      final company = Company(
        id: widget.company?.id ?? 'cmp-${DateTime.now().microsecondsSinceEpoch}',
        name: _name.text.trim(),
        vatNumber: _vat.text.trim(),
        taxCode: _taxCode.text.trim(),
        pec: _pec.text.trim(),
        sdiCode: _sdi.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        website: _website.text.trim(),
        addressLine: _address.text.trim(),
        city: _city.text.trim(),
        postalCode: _postal.text.trim(),
        country: _country.text.trim(),
        contactPerson: _contact.text.trim(),
        notes: _notes.text.trim(),
      );
      await widget.onSubmit(company);
      for (final controller in [
        _name,
        _vat,
        _taxCode,
        _pec,
        _sdi,
        _email,
        _phone,
        _website,
        _address,
        _city,
        _postal,
        _contact,
        _notes,
      ]) {
        controller.clear();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.company == null ? 'Azienda salvata in Firestore' : 'Azienda aggiornata',
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.company == null ? 'Nuova azienda' : 'Modifica azienda',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              const Text('Anagrafica cliente con campi fiscali e contatto principale.'),
              const SizedBox(height: 16),
              _FormField(controller: _name, label: 'Ragione sociale', required: true),
              _FormField(controller: _vat, label: 'Partita IVA', required: true),
              _FormField(controller: _taxCode, label: 'Codice fiscale'),
              _FormField(controller: _pec, label: 'PEC'),
              _FormField(controller: _sdi, label: 'Codice SDI'),
              _FormField(controller: _email, label: 'Email amministrativa'),
              _FormField(controller: _phone, label: 'Telefono'),
              _FormField(controller: _website, label: 'Sito web'),
              _FormField(controller: _contact, label: 'Referente'),
              _FormField(controller: _address, label: 'Indirizzo'),
              _FormField(controller: _city, label: 'Citta'),
              _FormField(controller: _postal, label: 'CAP'),
              _FormField(controller: _country, label: 'Paese'),
              _FormField(controller: _notes, label: 'Note CRM', maxLines: 3),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? 'Salvataggio...'
                        : widget.company == null
                            ? 'Salva azienda'
                            : 'Aggiorna azienda',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    this.required = false,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: required
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Campo obbligatorio';
                }
                return null;
              }
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class CrmHierarchyCard extends StatelessWidget {
  const CrmHierarchyCard({
    super.key,
    required this.workspace,
    this.expandedMode = false,
  });

  final WorkspaceSnapshot workspace;
  final bool expandedMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CRM hierarchy',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            ...workspace.companies.map((company) {
              final projects = workspace.projects.where((item) => item.companyId == company.id).toList();
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0D4C2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'VAT ${company.vatNumber} | SDI ${company.sdiCode} | PEC ${company.pec.isEmpty ? '-' : company.pec}',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${company.addressLine}${company.addressLine.isNotEmpty ? ', ' : ''}${company.city} ${company.postalCode} ${company.country}',
                    ),
                    Text(
                      'Referente ${company.contactPerson.isEmpty ? '-' : company.contactPerson} | Email ${company.email.isEmpty ? '-' : company.email} | Tel ${company.phone.isEmpty ? '-' : company.phone}',
                    ),
                    const SizedBox(height: 12),
                    ...projects.map((project) {
                      final phases = workspace.phases.where((item) => item.projectId == project.id).toList()
                        ..sort((a, b) => a.order.compareTo(b.order));
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Project ${project.code} - ${project.name}'),
                            const SizedBox(height: 8),
                            ...phases.map((phase) {
                              final tasks = workspace.tasks.where((task) => task.phaseId == phase.id).toList();
                              return Padding(
                                padding: const EdgeInsets.only(left: 12, bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Phase ${phase.order}. ${phase.name}'),
                                    const SizedBox(height: 6),
                                    ...tasks.map(
                                      (task) => Padding(
                                        padding: const EdgeInsets.only(left: 12, bottom: 4),
                                        child: Row(
                                          children: [
                                            Icon(
                                              task.status == TaskStatus.done
                                                  ? Icons.check_box
                                                  : Icons.check_box_outline_blank,
                                              size: 18,
                                              color: const Color(0xFF8A5A44),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${task.name} | est. ${task.estimatedHours}h | deadline ${_shortDate(task.deadline)}',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
            if (!expandedMode)
              Text(
                'Percorso Firestore utente: users/{uid}/companies, projects, phases, tasks',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class AvailabilityCard extends StatelessWidget {
  const AvailabilityCard({
    super.key,
    required this.availability,
    required this.onToggleOff,
  });

  final List<UserAvailability> availability;
  final Future<void> Function(UserAvailability entry, bool isOff) onToggleOff;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Disponibilita operatore',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...availability.map(
              (entry) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: entry.isOff ? const Color(0xFFFDE8E8) : const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(_weekdayName(entry.weekday))),
                    Text(entry.isOff ? 'OFF' : '${entry.hours.toStringAsFixed(1)}h'),
                    const SizedBox(width: 12),
                    Switch(
                      value: entry.isOff,
                      onChanged: (value) => onToggleOff(entry, value),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VacationSettingsCard extends StatefulWidget {
  const VacationSettingsCard({
    super.key,
    required this.vacations,
    required this.onCreateVacation,
    required this.onDeleteVacation,
  });

  final List<VacationPeriod> vacations;
  final Future<void> Function(VacationPeriod vacation) onCreateVacation;
  final Future<void> Function(VacationPeriod vacation) onDeleteVacation;

  @override
  State<VacationSettingsCard> createState() => _VacationSettingsCardState();
}

class _VacationSettingsCardState extends State<VacationSettingsCard> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _labelController = TextEditingController();

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ferie e blocchi calendario',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text('Inserisci un range date in cui la timeline non puo accettare task.'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _startDate ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setState(() => _startDate = picked);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _startDate == null ? 'Data inizio' : 'Dal ${_shortDate(_startDate!)}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _endDate ?? _startDate ?? DateTime.now(),
                        firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) {
                        setState(() => _endDate = picked);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _endDate == null ? 'Data fine' : 'Al ${_shortDate(_endDate!)}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Etichetta facoltativa',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () async {
                  if (_startDate == null || _endDate == null) {
                    return;
                  }
                  final start = _startDate!;
                  final end = _endDate!;
                  final normalizedStart = DateTime(start.year, start.month, start.day);
                  final normalizedEnd = DateTime(end.year, end.month, end.day);
                  final vacation = VacationPeriod(
                    id: 'vac-${DateTime.now().microsecondsSinceEpoch}',
                    startDate: normalizedStart,
                    endDate: normalizedEnd.isBefore(normalizedStart) ? normalizedStart : normalizedEnd,
                    label: _labelController.text.trim(),
                  );
                  await widget.onCreateVacation(vacation);
                  if (!mounted) {
                    return;
                  }
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                    _labelController.clear();
                  });
                },
                child: const Text('Aggiungi ferie'),
              ),
            ),
            const SizedBox(height: 16),
            ...widget.vacations.map(
              (vacation) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${vacation.label.isEmpty ? 'Ferie' : vacation.label} | ${_shortDate(vacation.startDate)} - ${_shortDate(vacation.endDate)}',
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await widget.onDeleteVacation(vacation);
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsCard extends StatelessWidget {
  const NotificationsCard({super.key, required this.workspace});

  final WorkspaceSnapshot workspace;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = workspace.tasks.where((task) => task.deadline.isBefore(now) && task.status != TaskStatus.done).toList();
    final atRisk = workspace.tasks.where((task) => task.remainingHours > 0 && task.deadline.difference(now).inDays <= 2).toList();
    final unplanned = workspace.tasks.where((task) {
      final planned = workspace.plannedSlots
          .where((slot) => slot.taskId == task.id)
          .fold<double>(0, (sum, slot) => sum + slot.plannedHours);
      return task.status != TaskStatus.done && planned < task.remainingHours;
    }).toList();

    final items = <String>[
      if (overdue.isNotEmpty) '${overdue.length} task scaduti e non completati',
      if (atRisk.isNotEmpty) '${atRisk.length} task con deadline entro 48 ore',
      if (unplanned.isNotEmpty) '${unplanned.length} task non coperti interamente in timeline',
      if (overdue.isEmpty && atRisk.isEmpty && unplanned.isEmpty) 'Nessuna anomalia operativa rilevata',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifiche operative',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Questa e una notification layer in-app. Le web push via Firebase Messaging richiedono una configurazione separata con service worker e VAPID key.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class TaskOperationsCard extends StatelessWidget {
  const TaskOperationsCard({
    super.key,
    required this.workspace,
    required this.tasks,
    required this.title,
    required this.onToggleTaskDone,
    required this.onEditTask,
    required this.onDeleteTask,
  });

  final WorkspaceSnapshot workspace;
  final List<WorkTask> tasks;
  final String title;
  final Future<void> Function(WorkTask task, bool done) onToggleTaskDone;
  final void Function(WorkTask task) onEditTask;
  final Future<void> Function(WorkTask task) onDeleteTask;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...tasks.map(
              (task) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.name),
                          const SizedBox(height: 6),
                          Text(
                            'Stimato ${task.estimatedHours}h | Consuntivato ${task.loggedHours.toStringAsFixed(1)}h | Stato ${task.status.name}',
                          ),
                          const SizedBox(height: 4),
                          Text(_taskLocationLabel(workspace, task)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _TaskActionsMenu(
                      task: task,
                      onEditTask: onEditTask,
                      onToggleTaskDone: onToggleTaskDone,
                      onDeleteTask: onDeleteTask,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskRegistryCard extends StatelessWidget {
  const TaskRegistryCard({
    super.key,
    required this.workspace,
    required this.tasks,
    required this.onToggleTaskDone,
    required this.onEditTask,
    required this.onDeleteTask,
  });

  final WorkspaceSnapshot workspace;
  final List<WorkTask> tasks;
  final Future<void> Function(WorkTask task, bool done) onToggleTaskDone;
  final void Function(WorkTask task) onEditTask;
  final Future<void> Function(WorkTask task) onDeleteTask;

  @override
  Widget build(BuildContext context) {
    final sortedTasks = [...tasks]
      ..sort((a, b) {
        final statusCompare =
            _taskRegistryStatus(a).index.compareTo(_taskRegistryStatus(b).index);
        if (statusCompare != 0) {
          return statusCompare;
        }
        return a.deadline.compareTo(b.deadline);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registro task',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...sortedTasks.map((task) {
              final status = _taskRegistryStatus(task);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(task.name)),
                              _TaskStatusBadge(status: status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Previsto ${task.estimatedHours.toStringAsFixed(1)}h | Consuntivato ${task.loggedHours.toStringAsFixed(1)}h | Scadenza ${_shortDate(task.deadline)}',
                          ),
                          const SizedBox(height: 4),
                          Text(_taskLocationLabel(workspace, task)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _TaskActionsMenu(
                      task: task,
                      onEditTask: onEditTask,
                      onToggleTaskDone: onToggleTaskDone,
                      onDeleteTask: onDeleteTask,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TaskActionsMenu extends StatelessWidget {
  const _TaskActionsMenu({
    required this.task,
    required this.onEditTask,
    required this.onToggleTaskDone,
    required this.onDeleteTask,
  });

  final WorkTask task;
  final void Function(WorkTask task) onEditTask;
  final Future<void> Function(WorkTask task, bool done) onToggleTaskDone;
  final Future<void> Function(WorkTask task) onDeleteTask;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_TaskMenuAction>(
      tooltip: 'Azioni task',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) async {
        switch (action) {
          case _TaskMenuAction.edit:
            onEditTask(task);
            break;
          case _TaskMenuAction.done:
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Segna task come fatto'),
                content: Text('Confermi che "${task.name}" e completato?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Annulla'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Conferma'),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await onToggleTaskDone(task, true);
            }
            break;
          case _TaskMenuAction.delete:
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Elimina task'),
                content: Text('Vuoi eliminare definitivamente "${task.name}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Annulla'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF9F1239),
                    ),
                    child: const Text('Elimina'),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await onDeleteTask(task);
            }
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _TaskMenuAction.edit,
          child: Text('Modifica task'),
        ),
        const PopupMenuItem(
          value: _TaskMenuAction.done,
          child: Text('Segna come fatto'),
        ),
        const PopupMenuItem(
          value: _TaskMenuAction.delete,
          child: Text('Elimina task'),
        ),
      ],
    );
  }
}

enum _TaskMenuAction { edit, done, delete }

class _TaskStatusBadge extends StatelessWidget {
  const _TaskStatusBadge({required this.status});

  final _TaskRegistryStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      _TaskRegistryStatus.open => ('Aperto', const Color(0xFF004E64)),
      _TaskRegistryStatus.closed => ('Chiuso', const Color(0xFF8A5A44)),
      _TaskRegistryStatus.completed => ('Completato', const Color(0xFF1F7A4C)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

enum _TaskRegistryStatus { open, closed, completed }

class TaskCreationCard extends StatefulWidget {
  const TaskCreationCard({
    super.key,
    required this.workspace,
    required this.userId,
    this.initialTask,
    required this.onSubmit,
  });

  final WorkspaceSnapshot workspace;
  final String userId;
  final WorkTask? initialTask;
  final Future<void> Function(WorkTask task) onSubmit;

  @override
  State<TaskCreationCard> createState() => _TaskCreationCardState();
}

class _TaskCreationCardState extends State<TaskCreationCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _hours;
  late DateTime _deadline;
  String? _companyId;
  String? _projectId;
  String? _phaseId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialTask?.name ?? '');
    _hours = TextEditingController(text: '${widget.initialTask?.estimatedHours ?? 2}');
    _deadline = widget.initialTask?.deadline ?? DateTime.now().add(const Duration(days: 3));
    _companyId = (widget.initialTask?.companyId.isNotEmpty ?? false) ? widget.initialTask!.companyId : null;
    _projectId = (widget.initialTask?.projectId.isNotEmpty ?? false) ? widget.initialTask!.projectId : null;
    _phaseId = (widget.initialTask?.phaseId.isNotEmpty ?? false) ? widget.initialTask!.phaseId : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _hours.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.workspace.projects
        .where((project) => project.companyId == _companyId)
        .toList();
    final phases = widget.workspace.phases
        .where((phase) => phase.projectId == _projectId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.initialTask == null ? 'Nuovo task' : 'Modifica task',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Crea un task associato a un cliente o a una fase di progetto. La durata prevista alimenta subito la timeline.',
              ),
              const SizedBox(height: 16),
              _FormField(controller: _name, label: 'Titolo task', required: true),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _companyId,
                      decoration: const InputDecoration(
                        labelText: 'Cliente',
                        border: OutlineInputBorder(),
                      ),
                      items: widget.workspace.companies
                          .map(
                            (company) => DropdownMenuItem(
                              value: company.id,
                              child: Text(company.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _companyId = value;
                          _projectId = null;
                          _phaseId = null;
                        });
                      },
                      validator: (value) => value == null ? 'Seleziona un cliente' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _projectId,
                      decoration: const InputDecoration(
                        labelText: 'Progetto',
                        border: OutlineInputBorder(),
                      ),
                      items: projects
                          .map(
                            (project) => DropdownMenuItem(
                              value: project.id,
                              child: Text(project.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _projectId = value;
                          _phaseId = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _phaseId,
                      decoration: const InputDecoration(
                        labelText: 'Fase',
                        border: OutlineInputBorder(),
                      ),
                      items: phases
                          .map(
                            (phase) => DropdownMenuItem(
                              value: phase.id,
                              child: Text(phase.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _phaseId = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hours,
                      decoration: const InputDecoration(
                        labelText: 'Durata prevista (ore)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
                        if (parsed == null || parsed <= 0) {
                          return 'Inserisci ore valide';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _deadline,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => _deadline = picked);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text('Scadenza ${_shortDate(_deadline)}'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final navigator = Navigator.of(context);
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }
                          setState(() => _saving = true);
                          try {
                            final estimatedHours = double.parse(_hours.text.replaceAll(',', '.'));
                            final task = WorkTask(
                              id: widget.initialTask?.id ?? 'tsk-${DateTime.now().microsecondsSinceEpoch}',
                              companyId: _companyId!,
                              projectId: _projectId ?? '',
                              phaseId: _phaseId ?? '',
                              assigneeId: widget.userId,
                              name: _name.text.trim(),
                              estimatedHours: estimatedHours,
                              loggedHours: widget.initialTask?.loggedHours ?? 0,
                              deadline: _deadline,
                              status: widget.initialTask?.status ?? TaskStatus.planned,
                              billable: widget.initialTask?.billable ?? true,
                            );
                            await widget.onSubmit(task);
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    widget.initialTask == null
                                        ? 'Task creato'
                                        : 'Task aggiornato',
                                  ),
                                ),
                              );
                              navigator.pop();
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _saving = false);
                            }
                          }
                        },
                  child: Text(
                    _saving
                        ? 'Salvataggio...'
                        : widget.initialTask == null
                            ? 'Salva task'
                            : 'Aggiorna task',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TimelinePlannerCard extends StatefulWidget {
  const TimelinePlannerCard({
    super.key,
    required this.workspace,
    required this.onMoveSlot,
    required this.onResizeSlot,
    required this.onToggleTaskDone,
    required this.onEditTask,
    required this.onDeleteTimelineSlot,
    required this.visibleWeekStart,
    required this.onShiftWeek,
    required this.onScheduleTask,
    required this.onCommitResize,
    required this.onResizeStateChanged,
    this.expandToFill = false,
    this.showIntro = true,
  });

  final WorkspaceSnapshot workspace;
  final Future<void> Function(TimelineSlot slot, DateTime newDate, double startHour) onMoveSlot;
  final Future<void> Function(TimelineSlot slot, double delta) onResizeSlot;
  final Future<void> Function(WorkTask task, bool done) onToggleTaskDone;
  final void Function(WorkTask task) onEditTask;
  final Future<void> Function(TimelineSlot slot) onDeleteTimelineSlot;
  final DateTime visibleWeekStart;
  final void Function(int delta) onShiftWeek;
  final Future<void> Function(WorkTask task, DateTime date, double startHour) onScheduleTask;
  final Future<void> Function(TimelineSlot slot, double delta) onCommitResize;
  final void Function(bool value) onResizeStateChanged;
  final bool expandToFill;
  final bool showIntro;

  @override
  State<TimelinePlannerCard> createState() => _TimelinePlannerCardState();
}

class _TimelinePlannerCardState extends State<TimelinePlannerCard> {
  final Map<String, double> _previewSlotHeights = {};

  void _previewResizeSlot(TimelineSlot slot, double delta) {
    setState(() {
      final current = _previewSlotHeights[slot.id] ?? slot.plannedHours;
      _previewSlotHeights[slot.id] = (current + delta).clamp(0.5, 200.0);
    });
  }

  Future<void> _commitResizePreview(TimelineSlot slot, double delta) async {
    setState(() {
      _previewSlotHeights.remove(slot.id);
    });
    await widget.onCommitResize(slot, delta);
  }

  Widget _buildPlannerDayColumn(
    BuildContext context,
    DateTime date,
    double dayWidth,
    double rightGap,
    Map<String, double> effectiveTaskPlannedHours,
  ) {
    final availability = widget.workspace.availability.firstWhere(
      (entry) => entry.weekday == date.weekday,
      orElse: () => const UserAvailability(weekday: 0, hours: 0, isOff: true),
    );
    final daySlots = widget.workspace.plannedSlots.where((slot) => _isSameDay(slot.date, date)).toList();
    final isVacation = _isVacationDay(widget.workspace.vacations, date);
    final isOff = availability.isOff || availability.hours == 0 || isVacation;
    final slotLayouts = _buildSlotLayouts(daySlots, _previewSlotHeights);

    return SizedBox(
      width: dayWidth,
      child: Padding(
        padding: EdgeInsets.only(right: rightGap),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isOff ? const Color(0xFFFDE8E8) : const Color(0xFFF9F6F0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFD8CCBB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_weekdayName(date.weekday)} ${date.day}/${date.month}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                isVacation
                    ? 'Ferie / non pianificabile'
                    : isOff
                        ? 'Blocked day'
                        : '${availability.hours.toStringAsFixed(1)}h capacity',
              ),
              const SizedBox(height: 12),
              Expanded(
                child: isOff
                    ? const _OffDayBanner()
                    : Builder(
                        builder: (gridContext) {
                          return DragTarget<Object>(
                            onAcceptWithDetails: (details) async {
                              final renderBox = gridContext.findRenderObject();
                              if (renderBox is! RenderBox) {
                                return;
                              }
                              final localOffset = renderBox.globalToLocal(details.offset);
                              final startHour = _startHourFromLocalOffset(localOffset.dy);
                              final data = details.data;
                              if (data is TimelineSlot) {
                                await widget.onMoveSlot(data, date, startHour);
                              } else if (data is WorkTask) {
                                await widget.onScheduleTask(data, date, startHour);
                              }
                            },
                            builder: (context, candidateData, rejectedData) => Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: candidateData.isNotEmpty
                                      ? const Color(0xFF004E64)
                                      : const Color(0xFFE2D7C8),
                                  width: candidateData.isNotEmpty ? 2 : 1,
                                ),
                              ),
                              child: SizedBox(
                                height: _plannerHeight,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Column(
                                        children: List.generate(
                                          _gridHours.length,
                                          (index) => Container(
                                            height: _timeSlotHeight,
                                            decoration: const BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(color: Color(0xFFE8DDD0)),
                                              ),
                                            ),
                                            child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Padding(
                                                padding: const EdgeInsets.only(left: 8, top: 4),
                                                child: Text(
                                                  _timeLabel(_gridHours[index]),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(color: const Color(0xFF7B8794)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    ...daySlots.map((slot) {
                                      final task = widget.workspace.tasks.firstWhere(
                                        (item) => item.id == slot.taskId,
                                      );
                                      final displayHours =
                                          _previewSlotHeights[slot.id] ?? slot.plannedHours;
                                      final layout = slotLayouts[slot.id] ??
                                          const _TimelineSlotLayout(lane: 0, laneCount: 1);
                                      final top = ((slot.startHour - _gridHours.first) * _pixelsPerHour)
                                          .clamp(0.0, _plannerHeight - 40)
                                          .toDouble();
                                      final height =
                                          (displayHours * _pixelsPerHour).clamp(44.0, _plannerHeight).toDouble();
                                      const leftRail = 44.0;
                                      const edgePadding = 8.0;
                                      const laneGap = 6.0;
                                      final usableWidth =
                                          (dayWidth - leftRail - (edgePadding * 2)).clamp(72.0, 600.0);
                                      final laneWidth = ((usableWidth -
                                                      ((layout.laneCount - 1) * laneGap)) /
                                                  layout.laneCount)
                                              .clamp(60.0, usableWidth)
                                              .toDouble();
                                      final left = leftRail + (layout.lane * (laneWidth + laneGap));
                                      return Positioned(
                                        left: left,
                                        width: laneWidth,
                                        top: top,
                                        height: height,
                                        child: _TaskSlotChip(
                                          task: task,
                                          slot: slot,
                                          displayHours: displayHours,
                                          totalPlannedHours:
                                              effectiveTaskPlannedHours[task.id] ?? 0,
                                          isOverplanned:
                                              (effectiveTaskPlannedHours[task.id] ?? 0) >
                                                  task.estimatedHours + 0.05,
                                          backgroundColor: _taskPlanningColor(task),
                                          onEditTask: widget.onEditTask,
                                          onDeleteTimelineSlot: widget.onDeleteTimelineSlot,
                                          onToggleTaskDone: widget.onToggleTaskDone,
                                          onResizeStateChanged: widget.onResizeStateChanged,
                                          onPreviewResize: _previewResizeSlot,
                                          onCommitResize: _commitResizePreview,
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = List.generate(
      7,
      (index) => widget.visibleWeekStart.add(Duration(days: index)),
    );
    final activeTasks = widget.workspace.tasks
        .where((task) => _taskRegistryStatus(task) == _TaskRegistryStatus.open)
        .toList();
    final effectiveTaskPlannedHours = <String, double>{};
    for (final slot in widget.workspace.plannedSlots) {
      final effectiveHours = _previewSlotHeights[slot.id] ?? slot.plannedHours;
      effectiveTaskPlannedHours.update(
        slot.taskId,
        (value) => value + effectiveHours,
        ifAbsent: () => effectiveHours,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.showIntro)
                  SizedBox(
                    width: 640,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Timeline planner',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Naviga settimana per settimana. Se aumenti la durata, la pianificazione salta i giorni OFF e continua sul primo giorno lavorativo utile.',
                        ),
                      ],
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () => widget.onShiftWeek(-1),
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Settimana prec.'),
                ),
                Text(_weekLabel(widget.visibleWeekStart)),
                OutlinedButton.icon(
                  onPressed: () => widget.onShiftWeek(1),
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Settimana succ.'),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF004E64),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    '${widget.workspace.plannedSlots.fold<double>(0, (sum, slot) => sum + slot.plannedHours).toStringAsFixed(1)}h totali',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TaskBacklogStrip(
              tasks: activeTasks,
              workspace: widget.workspace,
            ),
            const SizedBox(height: 16),
            (widget.expandToFill
                    ? Expanded(
                        child: LayoutBuilder(
                          builder: (context, viewportConstraints) {
                            return SizedBox(
                              height: viewportConstraints.maxHeight,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  const gap = 12.0;
                                  final availableWidth = constraints.maxWidth;
                                  final computedWidth = (availableWidth - (gap * 6)) / 7;
                                  final dayWidth = computedWidth >= 220 ? computedWidth : 240.0;
                                  final useScroll = computedWidth < 220;

                                  final dayColumns = weekDays
                                      .map(
                                        (date) => _buildPlannerDayColumn(
                                          context,
                                          date,
                                          dayWidth,
                                          date == weekDays.last ? 0 : gap,
                                          effectiveTaskPlannedHours,
                                        ),
                                      )
                                      .toList();

                                  if (useScroll) {
                                    return ListView(
                                      scrollDirection: Axis.horizontal,
                                      children: dayColumns,
                                    );
                                  }

                                  return Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: dayColumns,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      )
                    : SizedBox(
                        height: 620,
                        child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 12.0;
                  final availableWidth = constraints.maxWidth;
                  final computedWidth = (availableWidth - (gap * 6)) / 7;
                  final dayWidth = computedWidth >= 220 ? computedWidth : 240.0;
                  final useScroll = computedWidth < 220;

                  final dayColumns = weekDays
                      .map(
                        (date) => _buildPlannerDayColumn(
                          context,
                          date,
                          dayWidth,
                          date == weekDays.last ? 0 : gap,
                          effectiveTaskPlannedHours,
                        ),
                      )
                      .toList();

                  if (useScroll) {
                    return ListView(
                      scrollDirection: Axis.horizontal,
                      children: dayColumns,
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: dayColumns,
                  );
                },
              ),
                      )),
          ],
        ),
      ),
    );
  }
}

class _TaskSlotChip extends StatefulWidget {
  const _TaskSlotChip({
    required this.task,
    required this.slot,
    required this.displayHours,
    required this.totalPlannedHours,
    required this.isOverplanned,
    required this.backgroundColor,
    required this.onEditTask,
    required this.onDeleteTimelineSlot,
    required this.onToggleTaskDone,
    required this.onResizeStateChanged,
    required this.onPreviewResize,
    required this.onCommitResize,
  });

  final WorkTask task;
  final TimelineSlot slot;
  final double displayHours;
  final double totalPlannedHours;
  final bool isOverplanned;
  final Color backgroundColor;
  final void Function(WorkTask task) onEditTask;
  final Future<void> Function(TimelineSlot slot) onDeleteTimelineSlot;
  final Future<void> Function(WorkTask task, bool done) onToggleTaskDone;
  final void Function(bool value) onResizeStateChanged;
  final void Function(TimelineSlot slot, double delta) onPreviewResize;
  final Future<void> Function(TimelineSlot slot, double delta) onCommitResize;

  @override
  State<_TaskSlotChip> createState() => _TaskSlotChipState();
}

class _TaskSlotChipState extends State<_TaskSlotChip> {
  double _dragAccumulator = 0;
  late double _localDisplayHours;
  late double _pendingDelta;
  bool _isResizing = false;
  int? _resizePointer;
  double? _lastPointerY;

  Future<void> _openContextMenu(TapDownDetails details) async {
    final overlay = Overlay.of(context).context.findRenderObject();
    if (overlay is! RenderBox) {
      return;
    }

    final selected = await showMenu<_TimelineSlotAction>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromPoints(
          details.globalPosition,
          details.globalPosition,
        ),
        Offset.zero & overlay.size,
      ),
      items: const [
        PopupMenuItem(
          value: _TimelineSlotAction.removePlanned,
          child: Text('Rimuovi evento pianificato'),
        ),
        PopupMenuItem(
          value: _TimelineSlotAction.editTask,
          child: Text('Modifica task'),
        ),
        PopupMenuItem(
          value: _TimelineSlotAction.markDone,
          child: Text('Segna task come fatto'),
        ),
      ],
    );

    if (!mounted || selected == null) {
      return;
    }

    switch (selected) {
      case _TimelineSlotAction.removePlanned:
        await widget.onDeleteTimelineSlot(widget.slot);
        break;
      case _TimelineSlotAction.editTask:
        widget.onEditTask(widget.task);
        break;
      case _TimelineSlotAction.markDone:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Segna task come fatto'),
            content: Text('Confermi che "${widget.task.name}" e completato?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Annulla'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Conferma'),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          await widget.onToggleTaskDone(widget.task, true);
        }
        break;
    }
  }

  @override
  void didUpdateWidget(covariant _TaskSlotChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.id != widget.slot.id) {
      _dragAccumulator = 0;
      _pendingDelta = 0;
      _localDisplayHours = widget.displayHours;
      if (_isResizing) {
        _isResizing = false;
        _resizePointer = null;
        _lastPointerY = null;
        widget.onResizeStateChanged(false);
      }
      return;
    }
    if (oldWidget.displayHours != widget.displayHours && _pendingDelta == 0) {
      _localDisplayHours = widget.displayHours;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _handleResizeDrag(double deltaY) {
    _dragAccumulator += deltaY;

    while (_dragAccumulator >= _timeSlotHeight) {
      _dragAccumulator -= _timeSlotHeight;
      setState(() {
        _localDisplayHours = (_localDisplayHours + 0.5).clamp(0.5, 200.0);
        _pendingDelta = _localDisplayHours - widget.slot.plannedHours;
      });
    }

    while (_dragAccumulator <= -_timeSlotHeight) {
      _dragAccumulator += _timeSlotHeight;
      setState(() {
        _localDisplayHours = (_localDisplayHours - 0.5).clamp(0.5, 200.0);
        _pendingDelta = _localDisplayHours - widget.slot.plannedHours;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _localDisplayHours = widget.displayHours;
    _pendingDelta = 0;
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 11,
      height: 1.05,
    );
    final metaStyle = const TextStyle(
      color: Colors.white70,
      fontSize: 10,
      height: 1.0,
    );

    return Container(
      clipBehavior: Clip.hardEdge,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      decoration: BoxDecoration(
        color: _isPastDeadline(widget.slot.date, widget.task.deadline) || widget.isOverplanned
            ? const Color(0xFF9F1239)
            : widget.backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 10,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dense = constraints.maxHeight < 72;
                final ultraCompact = constraints.maxHeight < 38;
                final header = _TaskSlotHeader(
                  taskName: widget.task.name,
                  totalPlannedHours: _effectivePlannedTotal,
                  estimatedHours: widget.task.estimatedHours,
                  titleStyle: titleStyle,
                  metaStyle: metaStyle,
                  dense: dense,
                  ultraCompact: ultraCompact,
                );
                return Draggable<Object>(
                  data: widget.slot,
                  rootOverlay: true,
                  feedback: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      child: _PlanningDragFeedback(
                        title: widget.task.name,
                        subtitle:
                            '${_effectivePlannedTotal.toStringAsFixed(1)}h / ${widget.task.estimatedHours.toStringAsFixed(1)}h',
                        dense: dense,
                        ultraCompact: ultraCompact,
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.18,
                    child: header,
                  ),
                  child: AbsorbPointer(
                    absorbing: _isResizing,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onSecondaryTapDown: _openContextMenu,
                      child: header,
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeUpDown,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) {
                  if (event.buttons != kPrimaryMouseButton && event.kind == PointerDeviceKind.mouse) {
                    return;
                  }
                  _dragAccumulator = 0;
                  _resizePointer = event.pointer;
                  _lastPointerY = event.position.dy;
                  if (!_isResizing) {
                    setState(() => _isResizing = true);
                    widget.onResizeStateChanged(true);
                  }
                },
                onPointerMove: (event) {
                  if (!_isResizing || _resizePointer != event.pointer || _lastPointerY == null) {
                    return;
                  }
                  final deltaY = event.position.dy - _lastPointerY!;
                  _lastPointerY = event.position.dy;
                  _handleResizeDrag(deltaY);
                },
                child: SizedBox(
                  height: 10,
                  width: double.infinity,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerUp: (_) async {
                      if (_isResizing) {
                        setState(() => _isResizing = false);
                        _resizePointer = null;
                        _lastPointerY = null;
                        widget.onResizeStateChanged(false);
                      }
                      final delta = _pendingDelta;
                      _pendingDelta = 0;
                      _dragAccumulator = 0;
                      if (delta.abs() < 0.1) {
                        return;
                      }
                      await widget.onCommitResize(widget.slot, delta);
                    },
                    onPointerCancel: (_) {
                      _dragAccumulator = 0;
                      _pendingDelta = 0;
                      _localDisplayHours = widget.displayHours;
                      _resizePointer = null;
                      _lastPointerY = null;
                      if (_isResizing) {
                        setState(() => _isResizing = false);
                        widget.onResizeStateChanged(false);
                      }
                    },
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double get _effectivePlannedTotal =>
      (widget.totalPlannedHours - widget.slot.plannedHours + _localDisplayHours)
          .clamp(0.5, 200.0)
          .toDouble();
}

enum _TimelineSlotAction { removePlanned, editTask, markDone }

class _TaskSlotHeader extends StatelessWidget {
  const _TaskSlotHeader({
    required this.taskName,
    required this.totalPlannedHours,
    required this.estimatedHours,
    required this.titleStyle,
    required this.metaStyle,
    required this.dense,
    required this.ultraCompact,
  });

  final String taskName;
  final double totalPlannedHours;
  final double estimatedHours;
  final TextStyle titleStyle;
  final TextStyle metaStyle;
  final bool dense;
  final bool ultraCompact;

  @override
  Widget build(BuildContext context) {
    if (ultraCompact) {
      return Padding(
        padding: const EdgeInsets.only(right: 2),
        child: Text(
          taskName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            taskName,
            maxLines: dense ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
          if (!dense) const SizedBox(height: 4),
          if (!dense)
            Text(
              '${totalPlannedHours.toStringAsFixed(1)}h / ${estimatedHours.toStringAsFixed(1)}h',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: metaStyle,
            ),
        ],
      ),
    );
  }
}

class _PlanningDragFeedback extends StatelessWidget {
  const _PlanningDragFeedback({
    required this.title,
    required this.subtitle,
    required this.dense,
    required this.ultraCompact,
  });

  final String title;
  final String subtitle;
  final bool dense;
  final bool ultraCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF102A43).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: dense ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!dense && !ultraCompact) const SizedBox(height: 4),
          if (!dense && !ultraCompact)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineSlotLayout {
  const _TimelineSlotLayout({
    required this.lane,
    required this.laneCount,
  });

  final int lane;
  final int laneCount;
}

class _OffDayBanner extends StatelessWidget {
  const _OffDayBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF7F1D1D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Day off. Nessuna pianificazione consentita.',
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}

class TaskBacklogStrip extends StatelessWidget {
  const TaskBacklogStrip({
    super.key,
    required this.tasks,
    required this.workspace,
  });

  final List<WorkTask> tasks;
  final WorkspaceSnapshot workspace;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Task da pianificare',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: tasks.map((task) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Draggable<Object>(
                  data: task,
                  rootOverlay: true,
                  feedback: Material(
                    color: Colors.transparent,
                    child: SizedBox(
                      width: 260,
                      child: _PlanningDragFeedback(
                        title: task.name,
                        subtitle: 'Previsto ${task.estimatedHours.toStringAsFixed(1)}h',
                        dense: false,
                        ultraCompact: false,
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.35,
                    child: SizedBox(
                      width: 260,
                      child: _BacklogTaskChip(
                        task: task,
                        workspace: workspace,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: 260,
                    child: _BacklogTaskChip(
                      task: task,
                      workspace: workspace,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _BacklogTaskChip extends StatelessWidget {
  const _BacklogTaskChip({
    required this.task,
    required this.workspace,
  });

  final WorkTask task;
  final WorkspaceSnapshot workspace;

  @override
  Widget build(BuildContext context) {
    final plannedHours = workspace.plannedSlots
        .where((slot) => slot.taskId == task.id)
        .fold<double>(0, (sum, slot) => sum + slot.plannedHours);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _taskPlanningColor(task),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _taskLocationLabel(workspace, task),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            'Previsto ${task.estimatedHours.toStringAsFixed(1)}h | pianificato ${plannedHours.toStringAsFixed(1)}h',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class FiscalModuleCard extends StatelessWidget {
  const FiscalModuleCard({
    super.key,
    required this.workspace,
    this.expandedMode = false,
  });

  final WorkspaceSnapshot workspace;
  final bool expandedMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fiscal module',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Bozze fattura lette da Firestore. Il prossimo passo e spostare l export XML FatturaPA in Cloud Functions.',
            ),
            const SizedBox(height: 16),
            ...workspace.invoiceDrafts.map((invoice) {
              final company = workspace.companies.firstWhere(
                (item) => item.id == invoice.companyId,
                orElse: () => const Company(
                  id: 'unknown',
                  name: 'Unknown company',
                  vatNumber: '',
                  taxCode: '',
                  pec: '',
                  sdiCode: '',
                  email: '',
                  phone: '',
                  website: '',
                  addressLine: '',
                  city: '',
                  postalCode: '',
                  country: '',
                  contactPerson: '',
                  notes: '',
                ),
              );
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${invoice.number} - ${company.name}'),
                          const SizedBox(height: 6),
                          Text('Importo ${invoice.amount.toStringAsFixed(2)} EUR | Stato ${invoice.status.name}'),
                        ],
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () {},
                      child: const Text('Export XML'),
                    ),
                  ],
                ),
              );
            }),
            if (expandedMode) ...[
              const SizedBox(height: 12),
              const Text(
                'Per notifiche esterne reali: Firebase Messaging per web push, oppure Cloud Functions + email / webhook.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ArchitectureCard extends StatelessWidget {
  const ArchitectureCard({
    super.key,
    required this.planner,
  });

  final PlanningService planner;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'System blueprint',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 16),
            const SelectableText(
              '''
Current Firebase wiring
- Auth: email/password login
- Firestore: users/{uid}/companies, projects, phases, tasks, availability, timelineSlots, invoices
- Analytics: app_open, login, sign_up, screen_view, seed_workspace, task and timeline events

Suggested next backend step
- Cloud Functions for FatturaPA XML generation
- Calendar sync workers
- Optional Firebase Messaging for web push notifications
''',
            ),
            const SizedBox(height: 16),
            Text(
              'Planning pseudocode',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            SelectableText(planner.pseudocode()),
          ],
        ),
      ),
    );
  }
}

String _weekdayName(int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return 'Monday';
    case DateTime.tuesday:
      return 'Tuesday';
    case DateTime.wednesday:
      return 'Wednesday';
    case DateTime.thursday:
      return 'Thursday';
    case DateTime.friday:
      return 'Friday';
    case DateTime.saturday:
      return 'Saturday';
    case DateTime.sunday:
      return 'Sunday';
    default:
      return 'Unknown';
  }
}

String _shortDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

bool _isSameDay(DateTime left, DateTime right) {
  return left.year == right.year && left.month == right.month && left.day == right.day;
}

final List<double> _gridHours = List<double>.generate(24, (index) => 8 + (index * 0.5));
const double _timeSlotHeight = 22;
const double _pixelsPerHour = _timeSlotHeight * 2;
final double _plannerHeight = _gridHours.length * _timeSlotHeight;
const List<Color> _taskPalette = [
  Color(0xFF0B6E4F),
  Color(0xFF1D4ED8),
  Color(0xFF7C3AED),
  Color(0xFF0F766E),
  Color(0xFFB45309),
  Color(0xFFBE185D),
  Color(0xFF0369A1),
  Color(0xFF4F46E5),
];

DateTime _startOfWeek(DateTime date) {
  final normalized = DateTime(date.year, date.month, date.day);
  return normalized.subtract(Duration(days: normalized.weekday - 1));
}

String _weekLabel(DateTime startOfWeek) {
  final endOfWeek = startOfWeek.add(const Duration(days: 6));
  return '${_shortDate(startOfWeek)} - ${_shortDate(endOfWeek)}';
}

bool _isPastDeadline(DateTime slotDate, DateTime deadline) {
  final normalizedSlot = DateTime(slotDate.year, slotDate.month, slotDate.day);
  final normalizedDeadline = DateTime(deadline.year, deadline.month, deadline.day);
  return normalizedSlot.isAfter(normalizedDeadline);
}

Color _taskPlanningColor(WorkTask task) {
  final hash = task.id.codeUnits.fold<int>(0, (sum, value) => (sum + value) % 997);
  return _taskPalette[hash % _taskPalette.length];
}

Map<String, _TimelineSlotLayout> _buildSlotLayouts(
  List<TimelineSlot> slots,
  Map<String, double> previewHeights,
) {
  if (slots.isEmpty) {
    return const {};
  }

  final sorted = [...slots]
    ..sort((a, b) {
      final startCompare = a.startHour.compareTo(b.startHour);
      if (startCompare != 0) {
        return startCompare;
      }
      return a.id.compareTo(b.id);
    });

  double endHour(TimelineSlot slot) =>
      slot.startHour + (previewHeights[slot.id] ?? slot.plannedHours);

  final groups = <List<TimelineSlot>>[];
  final active = <TimelineSlot>[];
  var currentGroup = <TimelineSlot>[];

  for (final slot in sorted) {
    active.removeWhere((item) => endHour(item) <= slot.startHour);
    if (active.isEmpty && currentGroup.isNotEmpty) {
      groups.add(currentGroup);
      currentGroup = <TimelineSlot>[];
    }
    currentGroup.add(slot);
    active.add(slot);
  }
  if (currentGroup.isNotEmpty) {
    groups.add(currentGroup);
  }

  final layouts = <String, _TimelineSlotLayout>{};
  for (final group in groups) {
    final laneEnds = <double>[];
    final laneAssignments = <String, int>{};

    for (final slot in group) {
      final slotEnd = endHour(slot);
      var laneIndex = 0;
      while (laneIndex < laneEnds.length && laneEnds[laneIndex] > slot.startHour) {
        laneIndex++;
      }
      if (laneIndex == laneEnds.length) {
        laneEnds.add(slotEnd);
      } else {
        laneEnds[laneIndex] = slotEnd;
      }
      laneAssignments[slot.id] = laneIndex;
    }

    for (final slot in group) {
      layouts[slot.id] = _TimelineSlotLayout(
        lane: laneAssignments[slot.id] ?? 0,
        laneCount: laneEnds.length,
      );
    }
  }

  return layouts;
}

_TaskRegistryStatus _taskRegistryStatus(WorkTask task) {
  if (task.status == TaskStatus.done) {
    return _TaskRegistryStatus.completed;
  }
  if (task.deadline.isBefore(DateTime.now())) {
    return _TaskRegistryStatus.closed;
  }
  return _TaskRegistryStatus.open;
}

bool _isVacationDay(List<VacationPeriod> vacations, DateTime date) {
  return vacations.any((vacation) => vacation.includes(date));
}

Set<DateTime> _blockedDatesFromVacations(List<VacationPeriod> vacations) {
  final blockedDates = <DateTime>{};
  for (final vacation in vacations) {
    var cursor = DateTime(
      vacation.startDate.year,
      vacation.startDate.month,
      vacation.startDate.day,
    );
    final end = DateTime(
      vacation.endDate.year,
      vacation.endDate.month,
      vacation.endDate.day,
    );
    while (!cursor.isAfter(end)) {
      blockedDates.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }
  }
  return blockedDates;
}

String _timeLabel(double hourValue) {
  final hour = hourValue.floor();
  final minutes = ((hourValue - hour) * 60).round();
  return '$hour:${minutes == 0 ? '00' : '30'}';
}

double _startHourFromLocalOffset(double localDy) {
  final slotIndex = (localDy / _timeSlotHeight).floor().clamp(0, _gridHours.length - 1);
  return _gridHours[slotIndex];
}

double _normalizeStartHourForDay({
  required double startHour,
  required double durationHours,
  required double dayCapacity,
}) {
  final dayStart = _gridHours.first;
  final latestStart = dayStart + (dayCapacity - durationHours).clamp(0, dayCapacity);
  final normalized = startHour.clamp(dayStart, latestStart).toDouble();
  return (normalized * 2).round() / 2;
}

DateTime? _taskStartDate(WorkspaceSnapshot workspace, String taskId) {
  final slots = workspace.plannedSlots.where((slot) => slot.taskId == taskId).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  return slots.isEmpty ? null : slots.first.date;
}

String _taskLocationLabel(WorkspaceSnapshot workspace, WorkTask task) {
  final company = _firstWhereOrNull(workspace.companies, (item) => item.id == task.companyId);
  final project = _firstWhereOrNull(workspace.projects, (item) => item.id == task.projectId);
  final phase = _firstWhereOrNull(workspace.phases, (item) => item.id == task.phaseId);

  final parts = <String>[];
  if (company != null) {
    parts.add(company.name);
  }
  if (project != null) {
    parts.add(project.name);
  }
  if (phase != null) {
    parts.add(phase.name);
  }
  return parts.isEmpty ? 'Task non associato' : parts.join(' -> ');
}

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
  for (final item in items) {
    if (test(item)) {
      return item;
    }
  }
  return null;
}
