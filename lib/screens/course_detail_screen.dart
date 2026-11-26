import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/app_models.dart';
import '../services/moodle_service.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;
  final VoidCallback onBack;
  final VoidCallback onOpenMoodleModal;

  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.onBack,
    required this.onOpenMoodleModal,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CourseModule> _moodleModules = [];
  List<Activity> _moodleActivities = [];
  bool _isLoadingMoodleData = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMoodleContents();
  }

  Future<void> _loadMoodleContents() async {
    try {
      final courseId = int.tryParse(widget.course.id) ?? 2;
      final rawContents = await MoodleService.getCourseContents(courseId);

      if (rawContents.isNotEmpty) {
        List<CourseModule> modules = [];
        List<Activity> activities = [];

        for (var section in rawContents) {
          final sName = (section['name'] ?? '').toString().trim();
          if (sName.isNotEmpty) {
            modules.add(CourseModule(
              title: sName,
              duration: 'Sección Moodle',
              isCompleted: true,
            ));
          }

          if (section['modules'] != null && section['modules'] is List) {
            for (var mod in section['modules']) {
              final mName = (mod['name'] ?? '').toString().trim();
              final modname = mod['modname'] ?? 'resource';
              if (mName.isNotEmpty) {
                activities.add(Activity(
                  id: 'm_${mod['id']}',
                  title: mName,
                  courseName: widget.course.name,
                  dueDate: 'Recurso / Tarea Moodle',
                  status: modname == 'assign' ? 'pendiente' : 'entregada',
                  type: modname,
                ));
              }
            }
          }
        }

        if (mounted) {
          setState(() {
            if (modules.isNotEmpty) _moodleModules = modules;
            if (activities.isNotEmpty) _moodleActivities = activities;
            _isLoadingMoodleData = false;
          });
        }
        return;
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoadingMoodleData = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modulesToDisplay = _moodleModules.isNotEmpty ? _moodleModules : widget.course.modules;
    final activitiesToDisplay = _moodleActivities.isNotEmpty ? _moodleActivities : widget.course.activities;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppTheme.primaryNavy,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryNavy, AppTheme.mediumBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.course.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.course.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.course.teacher,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                tabs: const [
                  Tab(text: 'General'),
                  Tab(text: 'Actividades'),
                  Tab(text: 'Calificaciones'),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // General Tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Moodle CTA Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.hub_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Aula Virtual Moodle',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Accede a foros, recursos y exámenes oficiales.',
                                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: widget.onOpenMoodleModal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          child: const Text('Ver', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Descripción de la materia',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.course.description,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textMuted, height: 1.4),
                  ),
                  const SizedBox(height: 24),

                  // Progress
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progreso general',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark),
                            ),
                            Text(
                              '${(widget.course.progress * 100).toInt()}%',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.skyBlue),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: widget.course.progress,
                          backgroundColor: AppTheme.borderColor,
                          color: AppTheme.skyBlue,
                          minHeight: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Unidades y Módulos Moodle',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      if (_isLoadingMoodleData)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.skyBlue)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  modulesToDisplay.isEmpty
                      ? const Text('Sin secciones encontradas en Moodle.', style: TextStyle(color: AppTheme.textMuted))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: modulesToDisplay.length,
                          itemBuilder: (context, index) {
                            final module = modulesToDisplay[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.borderColor),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    module.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                                    color: module.isCompleted ? AppTheme.successGreen : AppTheme.textMuted,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          module.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: module.isCompleted ? AppTheme.textDark : AppTheme.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          module.duration,
                                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),

            // Activities Tab
            activitiesToDisplay.isEmpty
                ? const Center(child: Text('Sin actividades encontradas en Moodle.', style: TextStyle(color: AppTheme.textMuted)))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: activitiesToDisplay.length,
                    itemBuilder: (context, index) {
                      final activity = activitiesToDisplay[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.skyBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.assignment, color: AppTheme.skyBlue),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activity.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Estado: ${activity.dueDate}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: activity.status == 'pendiente'
                                    ? AppTheme.warningOrange.withOpacity(0.15)
                                    : AppTheme.successGreen.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                activity.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: activity.status == 'pendiente'
                                      ? AppTheme.warningOrange
                                      : AppTheme.successGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

            // Grades Tab
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Calificaciones del curso (Moodle)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _gradeRow('Evaluación Diagnóstica', '100 / 100', 'Aprobado'),
                  _gradeRow('Actividad de Módulo 1', '95 / 100', 'Aprobado'),
                  _gradeRow('Proyecto Integrador', 'Pendiente', 'En evaluación'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.skyBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Promedio Moodle Actual',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryNavy),
                        ),
                        Text(
                          '97.5',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.skyBlue),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gradeRow(String title, String score, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(score, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.skyBlue)),
              const SizedBox(height: 2),
              Text(status, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}
