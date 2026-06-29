import 'package:flutter/material.dart';

import '../../data/services/placement_monitor_service.dart';
import '../parent_theme.dart';

class ParentPlacementMonitorPage extends StatefulWidget {
  const ParentPlacementMonitorPage({super.key});

  @override
  State<ParentPlacementMonitorPage> createState() =>
      _ParentPlacementMonitorPageState();
}

class _ParentPlacementMonitorPageState extends State<ParentPlacementMonitorPage> {
  final ParentPlacementMonitorService _service = ParentPlacementMonitorService();

  Map<String, dynamic> _data = _fallbackPlacementMonitor;
  bool _loading = true;
  bool _usingFallback = false;

  @override
  void initState() {
    super.initState();
    _loadMonitor();
  }

  Future<void> _loadMonitor() async {
    final data = await _service.fetchPlacementMonitor();
    if (!mounted) return;

    setState(() {
      _data = data ?? _fallbackPlacementMonitor;
      _usingFallback = data == null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final student = _map(_data['student']);
    final summary = _map(_data['summary']);
    final applications = _list(_data['applications']);
    final performance = _list(_data['performance']);
    final mockReports = _list(_data['mock_test_reports']);
    final alerts = _list(_data['alerts']);
    final internship = _map(_data['internship']);
    final openings = _list(_data['internship_openings']);

    return Scaffold(
      backgroundColor: ParentTheme.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: ParentTheme.blue,
          onRefresh: _loadMonitor,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
            children: [
              ParentTopBar(
                title: 'Placement Monitor',
                subtitle: 'Student career performance',
                onBack: () => Navigator.maybePop(context),
              ),
              _PlacementHero(student: student, loading: _loading),
              if (_usingFallback) ...[
                const SizedBox(height: 10),
                const _ParentMonitorBanner(),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  _SummaryCard(
                    value: summary['eligible_drives']?.toString() ?? '0',
                    label: 'Eligible',
                    color: ParentTheme.green,
                    icon: Icons.work_rounded,
                  ),
                  const SizedBox(width: 10),
                  _SummaryCard(
                    value: summary['applications']?.toString() ?? '0',
                    label: 'Applied',
                    color: ParentTheme.blue,
                    icon: Icons.send_rounded,
                  ),
                  const SizedBox(width: 10),
                  _SummaryCard(
                    value: summary['upcoming_drives']?.toString() ?? '0',
                    label: 'Upcoming',
                    color: ParentTheme.orange,
                    icon: Icons.event_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const ParentSectionTitle(title: 'Internship Tracker'),
              const SizedBox(height: 10),
              _ParentInternshipCard(data: internship),
              const SizedBox(height: 16),
              const ParentSectionTitle(title: 'Internship & Job Applications'),
              const SizedBox(height: 10),
              ...openings.map(
                (item) => _ParentOpeningCard(opening: _map(item)),
              ),
              const SizedBox(height: 16),
              const ParentSectionTitle(title: 'Performance'),
              const SizedBox(height: 10),
              _PerformanceCard(items: performance),
              const SizedBox(height: 16),
              const ParentSectionTitle(title: 'Mock Test Reports'),
              const SizedBox(height: 10),
              _MockTestReportCard(items: mockReports),
              const SizedBox(height: 16),
              const ParentSectionTitle(title: 'Placement Drives'),
              const SizedBox(height: 10),
              ...applications.map(
                (item) => _ApplicationCard(application: _map(item)),
              ),
              const SizedBox(height: 14),
              _ActionList(items: alerts, icon: Icons.notifications_active_rounded),
            ],
          ),
        ),
      ),
    );
  }

  static Map<String, dynamic> _map(dynamic value) {
    return value is Map<String, dynamic> ? value : <String, dynamic>{};
  }

  static List<dynamic> _list(dynamic value) {
    return value is List ? value : const [];
  }
}

class _PlacementHero extends StatelessWidget {
  final Map<String, dynamic> student;
  final bool loading;

  const _PlacementHero({required this.student, required this.loading});

  @override
  Widget build(BuildContext context) {
    final readiness = _num(student['resume_readiness']) / 100;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: ParentTheme.cardDecoration(color: ParentTheme.blue),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student['name']?.toString() ?? 'Student',
                  style: ParentTheme.title(color: Colors.white),
                ),
                const SizedBox(height: 5),
                Text(
                  student['course']?.toString() ?? 'Placement preparation',
                  style: ParentTheme.body(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  'Resume readiness ${student['resume_readiness'] ?? 0}%',
                  style: ParentTheme.body(color: Colors.white),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: readiness.clamp(0, 1).toDouble(),
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: loading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                : const Icon(
                    Icons.business_center_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ParentMonitorBanner extends StatelessWidget {
  const _ParentMonitorBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: ParentTheme.cardDecoration(color: ParentTheme.tintOrange),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: ParentTheme.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Backend not reachable. Showing sample placement monitor data.',
              style: ParentTheme.body(color: ParentTheme.labelPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: ParentTheme.cardDecoration(color: color),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 8),
            Text(value, style: ParentTheme.title(color: Colors.white, size: 17)),
            Text(label, style: ParentTheme.body(color: Colors.white70, size: 11)),
          ],
        ),
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  final List<dynamic> items;

  const _PerformanceCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        children: items.map((item) {
          final data = item is Map<String, dynamic> ? item : <String, dynamic>{};
          final value = _num(data['value']);
          final color = value >= 80
              ? ParentTheme.green
              : value >= 65
                  ? ParentTheme.orange
                  : ParentTheme.red;
          return _PerformanceRow(
            label: data['label']?.toString() ?? 'Performance',
            value: value,
            detail: data['detail']?.toString() ?? '',
            color: color,
          );
        }).toList(),
      ),
    );
  }
}

class _ParentInternshipCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _ParentInternshipCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final progress = _num(data['progress']);
    final milestones = data['milestones'] is List
        ? data['milestones'] as List
        : const [];
    final logs = data['logs'] is List ? data['logs'] as List : const [];
    final github = data['github'] is List ? data['github'] as List : const [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_turned_in_rounded, color: ParentTheme.purple),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  data['project']?.toString() ?? 'Internship Project',
                  style: ParentTheme.title(size: 16),
                ),
              ),
              _StatusChip(label: '$progress%', color: ParentTheme.purple),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data['deadline']?.toString() ?? '',
            style: ParentTheme.body(color: ParentTheme.labelPrimary),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: (progress / 100).clamp(0, 1).toDouble(),
              minHeight: 8,
              backgroundColor: ParentTheme.tintPurple,
              valueColor: const AlwaysStoppedAnimation(ParentTheme.purple),
            ),
          ),
          const SizedBox(height: 12),
          ...milestones.map(
            (item) => _ParentInfoLine(
              icon: Icons.flag_rounded,
              text: item.toString(),
              color: ParentTheme.blue,
            ),
          ),
          const SizedBox(height: 8),
          ...logs.map(
            (item) => _ParentInfoLine(
              icon: Icons.check_circle_rounded,
              text: item.toString(),
              color: ParentTheme.green,
            ),
          ),
          const SizedBox(height: 8),
          ...github.map(
            (item) => _ParentInfoLine(
              icon: Icons.commit_rounded,
              text: item.toString(),
              color: ParentTheme.orange,
            ),
          ),
          const SizedBox(height: 8),
          _ParentInfoLine(
            icon: Icons.rate_review_rounded,
            text: data['mentor_feedback']?.toString() ?? 'Mentor feedback pending',
            color: ParentTheme.green,
          ),
          _ParentInfoLine(
            icon: Icons.workspace_premium_rounded,
            text: data['certificate']?.toString() ?? 'Certificate pending',
            color: ParentTheme.purple,
          ),
        ],
      ),
    );
  }
}

class _ParentOpeningCard extends StatelessWidget {
  final Map<String, dynamic> opening;

  const _ParentOpeningCard({required this.opening});

  @override
  Widget build(BuildContext context) {
    final status = opening['status']?.toString() ?? 'Applied';
    final match = _num(opening['match']);
    final color = status == 'Shortlisted'
        ? ParentTheme.green
        : status == 'Under review'
            ? ParentTheme.orange
            : ParentTheme.blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  opening['role']?.toString() ?? 'Opening',
                  style: ParentTheme.title(size: 16),
                ),
              ),
              _StatusChip(label: status, color: color),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            opening['company']?.toString() ?? '',
            style: ParentTheme.body(color: ParentTheme.labelPrimary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  opening['type']?.toString() ?? 'Internship',
                  style: ParentTheme.body(color: ParentTheme.blue),
                ),
              ),
              Text('AI match $match%', style: ParentTheme.body(color: color)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParentInfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _ParentInfoLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: ParentTheme.body(color: ParentTheme.labelPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformanceRow extends StatelessWidget {
  final String label;
  final int value;
  final String detail;
  final Color color;

  const _PerformanceRow({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: ParentTheme.body(color: ParentTheme.labelPrimary),
                ),
              ),
              Text('$value%', style: ParentTheme.body(color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0, 1).toDouble(),
              minHeight: 7,
              backgroundColor: color.withValues(alpha: .12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 5),
          Text(detail, style: ParentTheme.body(size: 11)),
        ],
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final Map<String, dynamic> application;

  const _ApplicationCard({required this.application});

  @override
  Widget build(BuildContext context) {
    final roles = application['roles'] is List
        ? (application['roles'] as List).join(' / ')
        : '';
    final rounds = application['rounds'] is List
        ? (application['rounds'] as List).length
        : 0;
    final status = application['status']?.toString() ?? 'Upcoming';
    final color = status == 'Applied' ? ParentTheme.green : ParentTheme.blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  application['company']?.toString() ?? 'Company',
                  style: ParentTheme.title(size: 16),
                ),
              ),
              _StatusChip(label: status, color: color),
            ],
          ),
          const SizedBox(height: 5),
          Text(application['date']?.toString() ?? '', style: ParentTheme.body()),
          const SizedBox(height: 10),
          Text(roles, style: ParentTheme.body(color: ParentTheme.labelPrimary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  application['package']?.toString() ?? '',
                  style: ParentTheme.body(color: ParentTheme.greenDark),
                ),
              ),
              Text('$rounds rounds', style: ParentTheme.body(color: ParentTheme.blue)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockTestReportCard extends StatelessWidget {
  final List<dynamic> items;

  const _MockTestReportCard({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: ParentTheme.cardDecoration(),
        child: Row(
          children: [
            const Icon(Icons.assignment_turned_in_rounded, color: ParentTheme.blue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No mock test attended yet. Results will appear here after student submits MCQs.',
                style: ParentTheme.body(color: ParentTheme.labelPrimary),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        children: items.map((item) {
          final data = item is Map<String, dynamic> ? item : <String, dynamic>{};
          final score = _num(data['score']);
          final color = score >= 80
              ? ParentTheme.green
              : score >= 50
                  ? ParentTheme.orange
                  : ParentTheme.red;
          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${data['round'] ?? 'Mock'} - ${data['topic'] ?? 'Placement'}',
                        style: ParentTheme.title(size: 15),
                      ),
                    ),
                    _StatusChip(label: '$score%', color: color),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${data['difficulty'] ?? 'Medium'} level - ${data['correct'] ?? 0}/${data['total'] ?? 0} correct',
                  style: ParentTheme.body(color: ParentTheme.labelPrimary),
                ),
                const SizedBox(height: 5),
                Text(
                  data['feedback']?.toString() ?? 'AI correction report generated.',
                  style: ParentTheme.body(size: 11),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: ParentTheme.body(color: color, size: 11)),
    );
  }
}

class _ActionList extends StatelessWidget {
  final List<dynamic> items;
  final IconData icon;

  const _ActionList({required this.items, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ParentTheme.cardDecoration(),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: ParentTheme.blue, size: 17),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.toString(),
                        style: ParentTheme.body(
                          color: ParentTheme.labelPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

int _num(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

const _fallbackPlacementMonitor = {
  'student': {
    'name': 'Arjun Kumar',
    'student_id': 'STU-1024',
    'course': 'AI & Robotics - Batch A',
    'placement_status': 'Preparing',
    'resume_readiness': 72,
    'interview_readiness': 64,
    'technical_score': 78,
    'attendance': '92%',
    'course_progress': '78%',
  },
  'summary': {
    'eligible_drives': 2,
    'upcoming_drives': 2,
    'applications': 0,
    'average_rounds': 4,
  },
  'internship': {
    'project': 'AI Resume Screening Dashboard',
    'deadline': 'Final submission due: 05 Jul',
    'progress': 68,
    'milestones': [
      'Project kickoff completed',
      'UI and API integration due 21 Jun',
      'Mentor review demo due 28 Jun',
    ],
    'logs': [
      'Weekly log submitted: API integration at 70%',
      'Daily log submitted: resume ranking UI completed',
    ],
    'github': [
      '8 commits pushed this week',
      'Last branch: feature/internship-dashboard',
    ],
    'mentor_feedback':
        'Mentor rating 4.6/5. Improve error states and API retry handling.',
    'certificate': 'Completion certificate available after final review.',
  },
  'internship_openings': [
    {
      'company': 'Pinesphere Partner Network',
      'role': 'Flutter Internship',
      'type': 'Internship',
      'match': 92,
      'status': 'Shortlisted',
    },
    {
      'company': 'TCS iON',
      'role': 'Data Analyst Intern',
      'type': 'Internship',
      'match': 84,
      'status': 'Under review',
    },
    {
      'company': 'Infosys Springboard',
      'role': 'Junior Flutter Developer',
      'type': 'Job',
      'match': 78,
      'status': 'Applied',
    },
  ],
  'applications': [
    {
      'company': 'Infosys Springboard',
      'status': 'Ongoing',
      'date': 'Applications close: 18 Jun',
      'roles': ['Junior Flutter Developer', 'QA Automation Trainee'],
      'package': '3.6 - 5 LPA',
      'rounds': [
        'Aptitude and logical reasoning',
        'Coding task or debugging round',
        'Technical interview',
        'HR discussion',
      ],
    },
    {
      'company': 'TCS iON',
      'status': 'Ongoing',
      'date': 'Drive date: 22 Jun',
      'roles': ['Python Developer Trainee', 'Data Analyst Intern'],
      'package': '3 - 4.5 LPA',
      'rounds': [
        'Online aptitude test',
        'Python and SQL assessment',
        'Project explanation round',
        'Managerial and HR interview',
      ],
    },
  ],
  'performance': [
    {
      'label': 'Resume readiness',
      'value': 72,
      'detail': 'Project details need stronger outcomes.',
    },
    {
      'label': 'Interview readiness',
      'value': 64,
      'detail': 'Practice self introduction and project explanation.',
    },
    {
      'label': 'Technical score',
      'value': 78,
      'detail': 'Good in Flutter basics, REST APIs, and Python logic.',
    },
    {
      'label': 'Placement attendance',
      'value': 92,
      'detail': 'Consistent participation in placement sessions.',
    },
  ],
  'mock_test_reports': [
    {
      'round': 'Technical',
      'topic': 'Flutter projects and REST APIs',
      'difficulty': 'Medium',
      'score': 70,
      'correct': 7,
      'total': 10,
      'feedback':
          'Moderate Technical readiness. Review incorrect MCQs and revise REST API integration.',
    },
  ],
  'alerts': [
    'No application submitted yet for ongoing drives.',
    'Resume readiness should reach 80% before the next drive.',
  ],
};
