import 'dart:convert';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../../services/api_service.dart';
import '../../../../services/interview_syllabus_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static final _baseUrl = ApiService.baseUrl;

  Map<String, dynamic> _analytics = _fallbackAnalytics;
  Map<String, dynamic> _franchise = _fallbackFranchise;
  Map<String, dynamic> _placementAccess = const {
    'interview_prep': [],
    'interview_details': [],
  };
  List<Map<String, dynamic>> _syllabusFiles = const [];
  final _syllabusService = InterviewSyllabusService();
  final _syllabusTitle = TextEditingController();
  final _syllabusFileName = TextEditingController();
  final _syllabusUrl = TextEditingController();
  final _syllabusDescription = TextEditingController();
  final _placementAccessTitle = TextEditingController();
  final _placementAccessDetail = TextEditingController();
  final _placementAccessVideoTitle = TextEditingController();
  final _placementAccessVideoUrl = TextEditingController();
  final _placementAccessPdfTitle = TextEditingController();
  final _placementAccessPdfFileName = TextEditingController();
  final _placementAccessPdfUrl = TextEditingController();
  String _placementAccessSection = 'interview_prep';
  String? _selectedVideoPath;
  String? _selectedVideoName;
  String? _selectedPdfPath;
  String? _selectedPdfName;
  bool _loading = true;
  bool _usingFallback = false;
  bool _uploadingSyllabus = false;
  bool _savingPlacementAccess = false;
  int _currentSegment = 0;
  String _filterMode = 'month';
  DateTime _filterDate = DateTime.now();
  late DateTime _customStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  late DateTime _customEnd = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  @override
  void dispose() {
    _syllabusTitle.dispose();
    _syllabusFileName.dispose();
    _syllabusUrl.dispose();
    _syllabusDescription.dispose();
    _placementAccessTitle.dispose();
    _placementAccessDetail.dispose();
    _placementAccessVideoTitle.dispose();
    _placementAccessVideoUrl.dispose();
    _placementAccessPdfTitle.dispose();
    _placementAccessPdfFileName.dispose();
    _placementAccessPdfUrl.dispose();
    super.dispose();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _loading = true);
    var loadedAnalytics = false;
    var loadedFranchise = false;
    var loadedPlacementAccess = false;
    final query = _dashboardFilterQuery();

    try {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/admin/ai-analytics',
            ).replace(queryParameters: query),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _analytics = jsonDecode(response.body) as Map<String, dynamic>;
        loadedAnalytics = true;
      }
    } catch (_) {}

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/admin/placement/access'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _placementAccess = jsonDecode(response.body) as Map<String, dynamic>;
        loadedPlacementAccess = true;
      }
    } catch (_) {}

    try {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/admin/franchise-management',
            ).replace(queryParameters: query),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _franchise = jsonDecode(response.body) as Map<String, dynamic>;
        loadedFranchise = true;
      }
    } catch (_) {}

    if (!mounted) return;
    final syllabusFiles = await _syllabusService.getAdminSyllabus();
    if (!mounted) return;
    setState(() {
      if (!loadedAnalytics) _analytics = _fallbackAnalytics;
      if (!loadedFranchise) _franchise = _fallbackFranchise;
      if (!loadedPlacementAccess) {
        _placementAccess = const {
          'interview_prep': [],
          'interview_details': [],
        };
      }
      _syllabusFiles = syllabusFiles;
      _usingFallback = !loadedAnalytics || !loadedFranchise;
      _loading = false;
    });
  }

  Map<String, String> _dashboardFilterQuery() {
    final range = _filterRange();
    return {
      'period': _filterMode,
      'start_date': _dateParam(range.start),
      'end_date': _dateParam(range.end),
    };
  }

  DateTimeRange _filterRange() {
    switch (_filterMode) {
      case 'date':
        return DateTimeRange(start: _filterDate, end: _filterDate);
      case 'year':
        return DateTimeRange(
          start: DateTime(_filterDate.year),
          end: DateTime(_filterDate.year, 12, 31),
        );
      case 'custom':
        return DateTimeRange(start: _customStart, end: _customEnd);
      case 'month':
      default:
        return DateTimeRange(
          start: DateTime(_filterDate.year, _filterDate.month),
          end: DateTime(_filterDate.year, _filterDate.month + 1, 0),
        );
    }
  }

  Future<void> _selectFilterMode(String mode) async {
    if (mode == 'date') {
      final selected = await showDatePicker(
        context: context,
        initialDate: _filterDate,
        firstDate: DateTime(2020),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );
      if (selected == null) return;
      setState(() {
        _filterMode = mode;
        _filterDate = selected;
      });
      await _loadAnalytics();
      return;
    }

    if (mode == 'custom') {
      final selected = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        initialDateRange: DateTimeRange(start: _customStart, end: _customEnd),
      );
      if (selected == null) return;
      setState(() {
        _filterMode = mode;
        _customStart = selected.start;
        _customEnd = selected.end;
      });
      await _loadAnalytics();
      return;
    }

    setState(() => _filterMode = mode);
    await _loadAnalytics();
  }

  Future<void> _shiftFilterPeriod(int direction) async {
    setState(() {
      if (_filterMode == 'year') {
        _filterDate = DateTime(_filterDate.year + direction, _filterDate.month);
      } else if (_filterMode == 'date') {
        _filterDate = _filterDate.add(Duration(days: direction));
      } else {
        _filterDate = DateTime(
          _filterDate.year,
          _filterDate.month + direction,
        );
      }
    });
    await _loadAnalytics();
  }

  Future<void> _uploadInterviewSyllabus() async {
    final title = _syllabusTitle.text.trim();
    final fileName = _syllabusFileName.text.trim();
    if (title.isEmpty || fileName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter syllabus title and PDF file name')),
      );
      return;
    }

    setState(() => _uploadingSyllabus = true);
    final saved = await _syllabusService.uploadSyllabus(
      title: title,
      fileName: fileName,
      url: _syllabusUrl.text.trim(),
      description: _syllabusDescription.text.trim(),
    );
    final files = await _syllabusService.getAdminSyllabus();
    if (!mounted) return;
    setState(() {
      _syllabusFiles = files;
      _uploadingSyllabus = false;
    });
    if (saved) {
      _syllabusTitle.clear();
      _syllabusFileName.clear();
      _syllabusUrl.clear();
      _syllabusDescription.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Interview syllabus PDF uploaded for students'
              : 'Backend not reachable. Showing sample syllabus files.',
        ),
      ),
    );
  }

  Future<void> _deleteInterviewSyllabus(Map<String, dynamic> file) async {
    final id = file['id']?.toString();
    if (id == null || id.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete PDF?'),
        content: Text(
          'Remove "${file['title']?.toString() ?? 'this syllabus'}" from students?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await _syllabusService.deleteSyllabus(id);
    final files = await _syllabusService.getAdminSyllabus();
    if (!mounted) return;
    setState(() => _syllabusFiles = files);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Syllabus removed from students'
              : 'Unable to delete syllabus',
        ),
      ),
    );
  }

  Future<void> _pickVideoFile() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Video files',
          extensions: ['mp4', 'mov', 'avi', 'webm', 'mkv'],
          mimeTypes: [
            'video/mp4',
            'video/quicktime',
            'video/x-msvideo',
            'video/webm',
          ],
        ),
      ],
      confirmButtonText: 'Choose Video',
    );
    if (file != null) {
      setState(() {
        _selectedVideoPath = file.path;
        _selectedVideoName = file.name;
        if (_placementAccessVideoTitle.text.trim().isEmpty) {
          _placementAccessVideoTitle.text = file.name;
        }
      });
    }
  }

  Future<void> _pickPdfFile() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PDF files',
          extensions: ['pdf'],
          mimeTypes: ['application/pdf'],
        ),
      ],
      confirmButtonText: 'Choose PDF',
    );
    if (file != null) {
      setState(() {
        _selectedPdfPath = file.path;
        _selectedPdfName = file.name;
        if (_placementAccessPdfTitle.text.trim().isEmpty) {
          _placementAccessPdfTitle.text = file.name;
        }
        if (_placementAccessPdfFileName.text.trim().isEmpty) {
          _placementAccessPdfFileName.text = file.name;
        }
      });
    }
  }

  void _clearSelectedVideo() {
    setState(() {
      _selectedVideoPath = null;
      _selectedVideoName = null;
    });
  }

  void _clearSelectedPdf() {
    setState(() {
      _selectedPdfPath = null;
      _selectedPdfName = null;
    });
  }

  void _clearPlacementAccessForm() {
    setState(() {
      _placementAccessTitle.clear();
      _placementAccessDetail.clear();
      _placementAccessVideoTitle.clear();
      _placementAccessVideoUrl.clear();
      _placementAccessPdfTitle.clear();
      _placementAccessPdfFileName.clear();
      _placementAccessPdfUrl.clear();
      _selectedVideoPath = null;
      _selectedVideoName = null;
      _selectedPdfPath = null;
      _selectedPdfName = null;
    });
  }

  Future<void> _savePlacementAccess() async {
    final title = _placementAccessTitle.text.trim().isNotEmpty
        ? _placementAccessTitle.text.trim()
        : _defaultPlacementAccessTitle();
    final detail = _placementAccessDetail.text.trim().isNotEmpty
        ? _placementAccessDetail.text.trim()
        : 'Uploaded interview preparation resources for students.';
    final hasResource =
        (_placementAccessVideoUrl.text.trim().isNotEmpty ||
        _placementAccessPdfUrl.text.trim().isNotEmpty ||
        (_selectedVideoPath?.isNotEmpty ?? false) ||
        (_selectedPdfPath?.isNotEmpty ?? false));
    if (title.isEmpty || !hasResource) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a title or choose a video/PDF file'),
        ),
      );
      return;
    }

    setState(() => _savingPlacementAccess = true);
    var saved = false;
    var message = 'Unable to save placement access';
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/admin/placement/access'),
      );
      request.headers.addAll(ApiService.multipartHeaders);
      request.fields['section'] = _placementAccessSection;
      request.fields['title'] = title;
      request.fields['detail'] = detail;
      request.fields['video_title'] = _placementAccessVideoTitle.text.trim();
      request.fields['video_url'] = _placementAccessVideoUrl.text.trim();
      request.fields['pdf_title'] = _placementAccessPdfTitle.text.trim();
      request.fields['pdf_file_name'] = _placementAccessPdfFileName.text.trim();
      request.fields['pdf_url'] = _placementAccessPdfUrl.text.trim();

      if (_selectedVideoPath != null && _selectedVideoPath!.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'video_file',
            _selectedVideoPath!,
            filename: _selectedVideoName,
          ),
        );
      }
      if (_selectedPdfPath != null && _selectedPdfPath!.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'pdf_file',
            _selectedPdfPath!,
            filename: _selectedPdfName,
          ),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(minutes: 2),
      );
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        saved = body['success'] == true;
        message = saved
            ? 'Video and PDF access uploaded for students'
            : body['message']?.toString() ?? message;
      } else {
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          message = body['detail']?.toString() ?? message;
        } catch (_) {
          message = 'Upload failed with status ${response.statusCode}';
        }
      }
    } catch (error) {
      message = 'Upload failed: $error';
    }

    if (saved) {
      try {
        final response = await http
            .get(Uri.parse('$_baseUrl/admin/placement/access'))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          _placementAccess = jsonDecode(response.body) as Map<String, dynamic>;
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() => _savingPlacementAccess = false);
    if (saved) {
      _clearPlacementAccessForm();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _defaultPlacementAccessTitle() {
    final candidates = [
      _placementAccessPdfTitle.text,
      _placementAccessVideoTitle.text,
      _selectedPdfName ?? '',
      _selectedVideoName ?? '',
    ];

    for (final candidate in candidates) {
      final value = candidate.trim();
      if (value.isNotEmpty) return value;
    }

    return '';
  }

  Future<void> _deletePlacementAccess(Map<String, dynamic> item) async {
    final id = item['id'];
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete access?'),
        content: Text(
          'Remove "${item['title']?.toString() ?? 'this item'}" from the student Placement Hub?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    var deleted = false;
    try {
      final response = await http
          .delete(Uri.parse('$_baseUrl/admin/placement/access/$id'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        deleted = body['success'] == true;
      }
    } catch (_) {}

    if (deleted) {
      try {
        final response = await http
            .get(Uri.parse('$_baseUrl/admin/placement/access'))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          _placementAccess = jsonDecode(response.body) as Map<String, dynamic>;
        }
      } catch (_) {}
    }

    if (!mounted) return;
    if (deleted) setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Placement access deleted'
              : 'Unable to delete placement access',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final analyzed =
        _analytics['profiles_analyzed'] as Map<String, dynamic>? ?? {};
    final insights = (_analytics['insights'] as List?) ?? const [];
    final analyticsCharts =
        _analytics['charts'] as Map<String, dynamic>? ?? const {};
    final franchiseOverview =
        _franchise['overview'] as Map<String, dynamic>? ?? {};
    final franchiseFeatures = (_franchise['features'] as List?) ?? const [];
    final franchiseBranches = (_franchise['branches'] as List?) ?? const [];
    final leaderboard = (_franchise['leaderboard'] as List?) ?? const [];
    final franchiseCharts =
        _franchise['charts'] as Map<String, dynamic>? ?? const {};
    const segmentTitles = [
      'Admin AI Analytics',
      'Admin Placement',
      'Admin Robotics',
      'Admin Franchise',
    ];
    final pages = [
      [
        _HeroCard(
          title: _analytics['title']?.toString() ?? 'AI Analytics',
          subtitle: _analytics['subtitle']?.toString() ??
              'Profile intelligence for your ERP',
          health: _analytics['overall_health']?.toString() ?? '0',
          loading: _loading,
        ),
        if (_usingFallback) ...[
          const SizedBox(height: 10),
          const _ConnectionBanner(),
        ],
        const SizedBox(height: 18),
        const _AdminSectionHeader(
          icon: Icons.auto_graph_rounded,
          title: 'AI Analytics',
          subtitle: 'Profile intelligence, risks, and recommendations',
          color: Color(0xFF14A0E0),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _MetricCard(
              label: 'Students',
              value: analyzed['students']?.toString() ?? '0',
              icon: Icons.school_rounded,
              color: const Color(0xFF14A0E0),
            ),
            const SizedBox(width: 10),
            _MetricCard(
              label: 'Parents',
              value: analyzed['parents']?.toString() ?? '0',
              icon: Icons.people_rounded,
              color: const Color(0xFF46A800),
            ),
            const SizedBox(width: 10),
            _MetricCard(
              label: 'Trainers',
              value: analyzed['trainers']?.toString() ?? '0',
              icon: Icons.person_rounded,
              color: const Color(0xFFF59000),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _AiAnalyticsDashboard(
          charts: analyticsCharts,
          analyzed: analyzed,
          insights: insights,
        ),
      ],
      [
        if (_usingFallback) ...[
          const _ConnectionBanner(),
          const SizedBox(height: 18),
        ],
        const _AdminSectionHeader(
          icon: Icons.business_center_rounded,
          title: 'Placement & Internship System',
          subtitle: 'Company drives, internships, PDFs, and resume readiness',
          color: Color(0xFF46A800),
        ),
        const SizedBox(height: 10),
        _InterviewSyllabusAdminCard(
          files: _syllabusFiles,
          titleController: _syllabusTitle,
          fileNameController: _syllabusFileName,
          urlController: _syllabusUrl,
          descriptionController: _syllabusDescription,
          uploading: _uploadingSyllabus,
          onUpload: _uploadInterviewSyllabus,
          onDelete: _deleteInterviewSyllabus,
        ),
        const SizedBox(height: 14),
        _PlacementAccessAdminCard(
          access: _placementAccess,
          selectedSection: _placementAccessSection,
          titleController: _placementAccessTitle,
          detailController: _placementAccessDetail,
          videoTitleController: _placementAccessVideoTitle,
          videoUrlController: _placementAccessVideoUrl,
          pdfTitleController: _placementAccessPdfTitle,
          pdfFileNameController: _placementAccessPdfFileName,
          pdfUrlController: _placementAccessPdfUrl,
          selectedVideoName: _selectedVideoName,
          selectedPdfName: _selectedPdfName,
          saving: _savingPlacementAccess,
          onSectionChanged: (section) {
            if (section == null) return;
            setState(() => _placementAccessSection = section);
          },
          onPickVideoFile: _pickVideoFile,
          onPickPdfFile: _pickPdfFile,
          onCancelVideo: _clearSelectedVideo,
          onCancelPdf: _clearSelectedPdf,
          onCancelForm: _clearPlacementAccessForm,
          onSave: _savePlacementAccess,
          onDelete: _deletePlacementAccess,
        ),
        const SizedBox(height: 14),
        const _InternshipAdminControlCard(),
      ],
      [
        const _AdminSectionHeader(
          icon: Icons.memory_rounded,
          title: 'Robotics System',
          subtitle: 'Lab inventory, simulations, IoT, and LMS progress',
          color: Color(0xFFBB6EF0),
        ),
        const SizedBox(height: 10),
        const _RoboticsAdminCard(),
      ],
      [
        if (_usingFallback) ...[
          const _ConnectionBanner(),
          const SizedBox(height: 18),
        ],
        const _AdminSectionHeader(
          icon: Icons.account_tree_rounded,
          title: 'Franchise System',
          subtitle: 'Branch control, revenue sharing, and leaderboard',
          color: Color(0xFFF59000),
        ),
        const SizedBox(height: 10),
        _FranchiseHeroCard(
          title: _franchise['title']?.toString() ?? 'Franchise Management',
          subtitle: _franchise['subtitle']?.toString() ?? '',
          overview: franchiseOverview,
        ),
        const SizedBox(height: 14),
        _FranchiseFeatureGrid(
          items: franchiseFeatures,
          charts: franchiseCharts,
          branches: franchiseBranches,
          leaderboard: leaderboard,
        ),
        const SizedBox(height: 18),
        Text('Branch Control', style: _title(size: 18)),
        const SizedBox(height: 10),
        ...franchiseBranches.map(
          (item) => _BranchControlCard(
            branch: item as Map<String, dynamic>,
          ),
        ),
        const SizedBox(height: 6),
        Text('Branch Leaderboard', style: _title(size: 18)),
        const SizedBox(height: 10),
        _LeaderboardCard(items: leaderboard),
      ],
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF6EC),
        elevation: 0,
        foregroundColor: const Color(0xFF1C1C1E),
        title: Text(segmentTitles[_currentSegment], style: _title()),
        actions: [
          IconButton(
            tooltip: 'Refresh analytics',
            onPressed: _loadAnalytics,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF14A0E0),
        onRefresh: _loadAnalytics,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          child: ListView(
            key: ValueKey(_currentSegment),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
            children: [
              _AdminDashboardFilterBar(
                mode: _filterMode,
                range: _filterRange(),
                onModeSelected: _selectFilterMode,
                onShiftPeriod: _shiftFilterPeriod,
              ),
              const SizedBox(height: 14),
              ...pages[_currentSegment],
            ],
          ),
        ),
      ),
      bottomNavigationBar: _AdminSegmentNavBar(
        currentIndex: _currentSegment,
        onTap: (index) => setState(() => _currentSegment = index),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String health;
  final bool loading;

  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.health,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14A0E0),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF14A0E0).withValues(alpha: .28),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ADMIN', style: _body(color: Colors.white70)),
                const SizedBox(height: 8),
                Text(title, style: _title(color: Colors.white)),
                const SizedBox(height: 8),
                Text(subtitle, style: _body(color: Colors.white70)),
              ],
            ),
          ),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Text(
                      '$health%',
                      style: _title(color: Colors.white, size: 19),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDashboardFilterBar extends StatelessWidget {
  final String mode;
  final DateTimeRange range;
  final ValueChanged<String> onModeSelected;
  final ValueChanged<int> onShiftPeriod;

  const _AdminDashboardFilterBar({
    required this.mode,
    required this.range,
    required this.onModeSelected,
    required this.onShiftPeriod,
  });

  @override
  Widget build(BuildContext context) {
    final canShift = mode != 'custom';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.filter_alt_rounded,
                color: Color(0xFF14A0E0),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Dashboard Filter', style: _title(size: 15)),
              ),
              IconButton(
                tooltip: 'Previous period',
                onPressed: canShift ? () => onShiftPeriod(-1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(_rangeLabel(), style: _body(color: const Color(0xFF1C1C1E))),
              IconButton(
                tooltip: 'Next period',
                onPressed: canShift ? () => onShiftPeriod(1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipButton(
                  label: 'Date wise',
                  icon: Icons.today_rounded,
                  active: mode == 'date',
                  onTap: () => onModeSelected('date'),
                ),
                _FilterChipButton(
                  label: 'Month wise',
                  icon: Icons.calendar_month_rounded,
                  active: mode == 'month',
                  onTap: () => onModeSelected('month'),
                ),
                _FilterChipButton(
                  label: 'Year wise',
                  icon: Icons.event_available_rounded,
                  active: mode == 'year',
                  onTap: () => onModeSelected('year'),
                ),
                _FilterChipButton(
                  label: 'Customise',
                  icon: Icons.tune_rounded,
                  active: mode == 'custom',
                  onTap: () => onModeSelected('custom'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _rangeLabel() {
    switch (mode) {
      case 'date':
        return _displayDate(range.start);
      case 'month':
        return _monthLabel(range.start);
      case 'year':
        return range.start.year.toString();
      case 'custom':
        return '${_displayDate(range.start)} - ${_displayDate(range.end)}';
      default:
        return _monthLabel(range.start);
    }
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF14A0E0) : const Color(0xFFF4F6F8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? const Color(0xFF14A0E0) : const Color(0xFFE5E5EA),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : const Color(0xFF6E6E73),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: _body(
                  size: 12,
                  color: active ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminSegmentNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AdminSegmentNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (Icons.auto_graph_rounded, 'AI'),
    (Icons.business_center_rounded, 'Career'),
    (Icons.memory_rounded, 'Robotics'),
    (Icons.account_tree_rounded, 'Franchise'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .94),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFFE8DED0),
                width: 0.7,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .10),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (index) {
                final active = currentIndex == index;
                return GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 72,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          width: active ? 42 : 30,
                          height: 30,
                          decoration: active
                              ? BoxDecoration(
                                  color: const Color(
                                    0xFF14A0E0,
                                  ).withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(10),
                                )
                              : null,
                          child: Icon(
                            _items[index].$1,
                            color: active
                                ? const Color(0xFF14A0E0)
                                : const Color(0xFF8E8E93),
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[index].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active
                                ? const Color(0xFF14A0E0)
                                : const Color(0xFF8E8E93),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _AdminSectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _title(size: 18)),
              Text(subtitle, style: _body(size: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(const Color(0xFFFFF1E4)),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: Color(0xFFF59000)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Backend not reachable. Showing sample AI analytics data.',
              style: _body(color: const Color(0xFF3C3C43)),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterviewSyllabusAdminCard extends StatelessWidget {
  final List<Map<String, dynamic>> files;
  final TextEditingController titleController;
  final TextEditingController fileNameController;
  final TextEditingController urlController;
  final TextEditingController descriptionController;
  final bool uploading;
  final VoidCallback onUpload;
  final ValueChanged<Map<String, dynamic>> onDelete;

  const _InterviewSyllabusAdminCard({
    required this.files,
    required this.titleController,
    required this.fileNameController,
    required this.urlController,
    required this.descriptionController,
    required this.uploading,
    required this.onUpload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: Color(0xFFEC3A3A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Interview Syllabus PDFs', style: _title(size: 17)),
                    Text(
                      'Upload PDF syllabus files for student profiles',
                      style: _body(size: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AdminSyllabusField(
            controller: titleController,
            label: 'Syllabus title',
            icon: Icons.title_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: fileNameController,
            label: 'PDF file name',
            icon: Icons.picture_as_pdf_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: urlController,
            label: 'PDF URL or storage path',
            icon: Icons.link_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: descriptionController,
            label: 'Syllabus details',
            icon: Icons.notes_rounded,
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: uploading ? null : onUpload,
              icon: const Icon(Icons.cloud_upload_rounded),
              label: Text(uploading ? 'Uploading...' : 'Upload PDF Syllabus'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14A0E0),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          if (files.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Visible to students', style: _title(size: 15)),
            const SizedBox(height: 8),
            ...files.map(
              (file) => _UploadedSyllabusRow(
                file: file,
                onDelete: onDelete,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminSyllabusField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;

  const _AdminSyllabusField({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 19),
        filled: true,
        fillColor: const Color(0xFFF7F7F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _UploadedSyllabusRow extends StatelessWidget {
  final Map<String, dynamic> file;
  final ValueChanged<Map<String, dynamic>> onDelete;

  const _UploadedSyllabusRow({
    required this.file,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF4),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEC3A3A)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file['title']?.toString() ?? 'Interview Syllabus',
                  style: _title(size: 13),
                ),
                Text(
                  file['file_name']?.toString() ?? 'syllabus.pdf',
                  style: _body(size: 11, color: const Color(0xFF3C3C43)),
                ),
              ],
            ),
          ),
          const Icon(Icons.visibility_rounded,
              color: Color(0xFF46A800), size: 19),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => onDelete(file),
            icon: const Icon(Icons.delete_outline_rounded),
            color: Color(0xFFFF3B30),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _PlacementAccessAdminCard extends StatelessWidget {
  final Map<String, dynamic> access;
  final String selectedSection;
  final TextEditingController titleController;
  final TextEditingController detailController;
  final TextEditingController videoTitleController;
  final TextEditingController videoUrlController;
  final TextEditingController pdfTitleController;
  final TextEditingController pdfFileNameController;
  final TextEditingController pdfUrlController;
  final String? selectedVideoName;
  final String? selectedPdfName;
  final bool saving;
  final ValueChanged<String?> onSectionChanged;
  final VoidCallback onPickVideoFile;
  final VoidCallback onPickPdfFile;
  final VoidCallback onCancelVideo;
  final VoidCallback onCancelPdf;
  final VoidCallback onCancelForm;
  final VoidCallback onSave;
  final ValueChanged<Map<String, dynamic>> onDelete;

  const _PlacementAccessAdminCard({
    required this.access,
    required this.selectedSection,
    required this.titleController,
    required this.detailController,
    required this.videoTitleController,
    required this.videoUrlController,
    required this.pdfTitleController,
    required this.pdfFileNameController,
    required this.pdfUrlController,
    required this.selectedVideoName,
    required this.selectedPdfName,
    required this.saving,
    required this.onSectionChanged,
    required this.onPickVideoFile,
    required this.onPickPdfFile,
    required this.onCancelVideo,
    required this.onCancelPdf,
    required this.onCancelForm,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final prepItems = _items('interview_prep');
    final detailItems = _items('interview_details');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Color(0xFF14A0E0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Admin Upload Access', style: _title(size: 17)),
                    Text(
                      'Upload interview videos and PDFs visible only in student profiles',
                      style: _body(size: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedSection,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'interview_prep',
                    child: Text('How To Prepare For Interviews'),
                  ),
                  DropdownMenuItem(
                    value: 'interview_details',
                    child: Text('Interview Details'),
                  ),
                ],
                onChanged: saving ? null : onSectionChanged,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: titleController,
            label: 'Title',
            icon: Icons.title_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: detailController,
            label: 'Student profile detail',
            icon: Icons.notes_rounded,
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: videoTitleController,
            label: 'Video title',
            icon: Icons.video_library_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: videoUrlController,
            label: 'Video URL (optional)',
            icon: Icons.link_rounded,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: saving ? null : onPickVideoFile,
                    icon: const Icon(Icons.video_file_rounded),
                    label: Text(
                      selectedVideoName != null && selectedVideoName!.isNotEmpty
                          ? 'Video ready: $selectedVideoName'
                          : 'Choose video file',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF14A0E0),
                      side: const BorderSide(color: Color(0xFF14A0E0)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (selectedVideoName != null && selectedVideoName!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: saving ? null : onCancelVideo,
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: pdfTitleController,
            label: 'PDF syllabus title',
            icon: Icons.picture_as_pdf_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: pdfFileNameController,
            label: 'PDF file name',
            icon: Icons.attach_file_rounded,
          ),
          const SizedBox(height: 10),
          _AdminSyllabusField(
            controller: pdfUrlController,
            label: 'PDF URL (optional)',
            icon: Icons.link_rounded,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: saving ? null : onPickPdfFile,
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: Text(
                      selectedPdfName != null && selectedPdfName!.isNotEmpty
                          ? 'PDF ready: $selectedPdfName'
                          : 'Choose PDF file',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEC3A3A),
                      side: const BorderSide(color: Color(0xFFEC3A3A)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (selectedPdfName != null && selectedPdfName!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: saving ? null : onCancelPdf,
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: saving ? null : onCancelForm,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6E6E73),
                    side: const BorderSide(color: Color(0xFFD1D1D6)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: saving ? null : onSave,
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: Text(saving ? 'Uploading...' : 'Upload to Students'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF46A800),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (prepItems.isNotEmpty || detailItems.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Uploaded for Student Profiles', style: _title(size: 15)),
            const SizedBox(height: 8),
            ...prepItems.map(
              (item) => _PlacementAccessRow(
                item: item,
                label: 'Prepare',
                color: const Color(0xFF14A0E0),
                onDelete: onDelete,
              ),
            ),
            ...detailItems.map(
              (item) => _PlacementAccessRow(
                item: item,
                label: 'Details',
                color: const Color(0xFFF59000),
                onDelete: onDelete,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _items(String key) {
    final value = access[key];
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList();
  }
}

class _PlacementAccessRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final String label;
  final Color color;
  final ValueChanged<Map<String, dynamic>> onDelete;

  const _PlacementAccessRow({
    required this.item,
    required this.label,
    required this.color,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF4),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.visibility_rounded, color: color, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['title']?.toString() ?? label, style: _title(size: 13)),
                Text(
                  item['detail']?.toString() ?? '',
                  style: _body(size: 11, color: const Color(0xFF3C3C43)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if ((item['video_url']?.toString() ?? '').isNotEmpty)
                      _MiniAssetChip(
                        icon: Icons.video_library_rounded,
                        label: 'Video',
                        color: color,
                      ),
                    if ((item['pdf_url']?.toString() ?? '').isNotEmpty ||
                        (item['pdf_file_name']?.toString() ?? '').isNotEmpty)
                      const _MiniAssetChip(
                        icon: Icons.picture_as_pdf_rounded,
                        label: 'PDF',
                        color: Color(0xFFEC3A3A),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Text(label, style: _body(size: 11, color: color)),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => onDelete(item),
            icon: const Icon(Icons.delete_outline_rounded),
            color: const Color(0xFFFF3B30),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _MiniAssetChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniAssetChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: _body(size: 10, color: color)),
        ],
      ),
    );
  }
}

class _InternshipAdminControlCard extends StatelessWidget {
  const _InternshipAdminControlCard();

  @override
  Widget build(BuildContext context) {
    const metrics = [
      (Icons.assignment_turned_in_rounded, 'Assigned Projects', '24', Color(0xFFBB6EF0)),
      (Icons.business_center_rounded, 'Partner Openings', '18', Color(0xFF14A0E0)),
      (Icons.rate_review_rounded, 'Mentor Reviews', '31', Color(0xFF46A800)),
    ];
    const controls = [
      'Assign internship project details, milestones, and deadlines',
      'Review daily and weekly progress log submissions',
      'Link GitHub push history with each internship tracker',
      'Publish mentor feedback, rating, and completion certificates',
      'Manage partner internship and job openings with AI match scoring',
      'Monitor one-click applications and status stages',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7EEFF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Color(0xFFBB6EF0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Internship Admin Control', style: _title(size: 17)),
                    Text(
                      'Student, parent, and admin visibility for internships',
                      style: _body(size: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: metrics
                .map(
                  (item) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _InternshipAdminMetric(
                        icon: item.$1,
                        label: item.$2,
                        value: item.$3,
                        color: item.$4,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          ...controls.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF46A800),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: _body(color: const Color(0xFF1C1C1E), size: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF8FE),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF14A0E0).withValues(alpha: .18)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_rounded, color: Color(0xFF14A0E0)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'These modules appear in the student Placement & Internship hub and parent monitor.',
                    style: _body(color: const Color(0xFF3C3C43), size: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InternshipAdminMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InternshipAdminMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(value, style: _title(color: color, size: 17)),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _body(size: 10.5, color: const Color(0xFF3C3C43)),
          ),
        ],
      ),
    );
  }
}

class _RoboticsAdminCard extends StatelessWidget {
  const _RoboticsAdminCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7EEFF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.precision_manufacturing_rounded,
                  color: Color(0xFFBB6EF0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Robotics Admin Control', style: _title(size: 17)),
                    Text(
                      'Manage lab readiness, kits, simulations, and IoT access',
                      style: _body(size: 12),
                    ),
                  ],
                ),
              ),
              _RiskChip(label: 'Ready', color: const Color(0xFF46A800)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              _RoboticsAdminMetric(
                value: '24',
                label: 'Kits',
                icon: Icons.inventory_2_rounded,
                color: Color(0xFF14A0E0),
              ),
              SizedBox(width: 10),
              _RoboticsAdminMetric(
                value: '18',
                label: 'Devices',
                icon: Icons.sensors_rounded,
                color: Color(0xFF46A800),
              ),
              SizedBox(width: 10),
              _RoboticsAdminMetric(
                value: '92%',
                label: 'LMS',
                icon: Icons.timeline_rounded,
                color: Color(0xFFF59000),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _SystemControlLine(
            icon: Icons.science_rounded,
            title: 'Virtual robotics lab',
            detail: 'Enable circuit simulation and robot path practice.',
            color: Color(0xFFBB6EF0),
          ),
          const _SystemControlLine(
            icon: Icons.memory_rounded,
            title: 'Arduino and ESP32 access',
            detail: 'Track connected boards, ports, and student sessions.',
            color: Color(0xFF14A0E0),
          ),
          const _SystemControlLine(
            icon: Icons.video_library_rounded,
            title: 'Robotics LMS content',
            detail: 'Upload lessons, PDFs, assignments, and project guides.',
            color: Color(0xFFF59000),
          ),
        ],
      ),
    );
  }
}

class _RoboticsAdminMetric extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _RoboticsAdminMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: _title(size: 16)),
            Text(label, style: _body(size: 11)),
          ],
        ),
      ),
    );
  }
}

class _SystemControlLine extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final Color color;

  const _SystemControlLine({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _title(size: 13.5)),
                Text(detail, style: _body(size: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value, style: _title(size: 18)),
            Text(label, style: _body()),
          ],
        ),
      ),
    );
  }
}

class _FranchiseHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Map<String, dynamic> overview;

  const _FranchiseHeroCard({
    required this.title,
    required this.subtitle,
    required this.overview,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(const Color(0xFF1C1C1E)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree_rounded,
                  color: Color(0xFFFFD43B), size: 25),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: _title(color: Colors.white))),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: _body(color: Colors.white70)),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniMetric(
                label: 'Branches',
                value: overview['branches']?.toString() ?? '0',
              ),
              _MiniMetric(
                label: 'Students',
                value: overview['active_students']?.toString() ?? '0',
              ),
              _MiniMetric(
                label: 'Revenue',
                value: overview['monthly_revenue']?.toString() ?? 'Rs 0',
              ),
              _MiniMetric(
                label: 'Share',
                value: overview['revenue_share']?.toString() ?? '0%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: _title(color: Colors.white, size: 16)),
          Text(label, style: _body(color: Colors.white60, size: 11)),
        ],
      ),
    );
  }
}

class _AiAnalyticsDashboard extends StatelessWidget {
  final Map<String, dynamic> charts;
  final Map<String, dynamic> analyzed;
  final List<dynamic> insights;

  const _AiAnalyticsDashboard({
    required this.charts,
    required this.analyzed,
    required this.insights,
  });

  @override
  Widget build(BuildContext context) {
    final kpis = _chartList('kpis', charts).isNotEmpty
        ? _chartList('kpis', charts)
        : [
            {
              'label': 'Profiles Analyzed',
              'value':
                  _asNum(analyzed['students']) +
                  _asNum(analyzed['parents']) +
                  _asNum(analyzed['trainers']),
            },
            {'label': 'Engagement Score', 'value': 72, 'format': 'percent'},
            {'label': 'Course Progress', 'value': 62, 'format': 'percent'},
            {'label': 'Avg XP', 'value': 1280},
          ];
    final profileDistribution = _chartList(
      'profile_distribution',
      charts,
    ).isNotEmpty
        ? _chartList('profile_distribution', charts)
        : [
            {'label': 'Students', 'value': analyzed['students'] ?? 0},
            {'label': 'Parents', 'value': analyzed['parents'] ?? 0},
            {'label': 'Trainers', 'value': analyzed['trainers'] ?? 0},
          ];
    final riskByProfile = _chartList('risk_by_profile', charts).isNotEmpty
        ? _chartList('risk_by_profile', charts)
        : insights
              .whereType<Map>()
              .map(
                (item) => {
                  'label': item['role']?.toString() ?? 'Profile',
                  'value': item['risk_score'] ?? 0,
                },
              )
              .toList();
    final learningSignals = _chartList('learning_signals', charts);
    final scatter = _chartList('engagement_scatter', charts).isNotEmpty
        ? _chartList('engagement_scatter', charts)
        : [
            {
              'label': 'Students',
              'x': analyzed['students'] ?? 0,
              'y': 58,
              'size': 62,
            },
            {'label': 'Parents', 'x': analyzed['parents'] ?? 0, 'y': 43, 'size': 48},
            {'label': 'Trainers', 'x': analyzed['trainers'] ?? 0, 'y': 65, 'size': 72},
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AiKpiGrid(items: kpis),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _FranchiseChartCard(
                title: 'Profile Mix',
                subtitle: 'Students, parents, and trainers',
                child: _AnalyticsPieChart(items: profileDistribution),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FranchiseChartCard(
                title: 'Risk Score',
                subtitle: 'AI risk by profile type',
                child: _AnalyticsBarChart(
                  items: riskByProfile,
                  valueSuffix: '%',
                ),
              ),
            ),
          ],
        ),
        if (learningSignals.isNotEmpty) ...[
          const SizedBox(height: 12),
          _FranchiseChartCard(
            title: 'Learning Signals',
            subtitle: 'Backend records feeding analytics',
            child: _AnalyticsBarChart(items: learningSignals),
          ),
        ],
        const SizedBox(height: 12),
        _FranchiseChartCard(
          title: 'Engagement Scatter',
          subtitle: 'Profile count vs AI confidence',
          child: _AnalyticsScatterPlot(items: scatter),
        ),
      ],
    );
  }
}

class _AiKpiGrid extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _AiKpiGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.25,
      children: items
          .map(
            (item) => _FranchiseKpiCard(
              label: item['label']?.toString() ?? 'Metric',
              value: _formatChartValue(item['value'], item['format']),
            ),
          )
          .toList(),
    );
  }
}

class _AnalyticsBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final String valueSuffix;

  const _AnalyticsBarChart({
    required this.items,
    this.valueSuffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = math.max<num>(
      1,
      items.fold<num>(0, (max, item) => math.max(max, _asNum(item['value']))),
    );
    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items.map((item) {
          final value = _asNum(item['value']);
          final height = ((value / maxValue) * 96).toDouble();
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${value.round()}$valueSuffix',
                    style: _body(size: 10.5, color: const Color(0xFF1C1C1E)),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    height: math.max<double>(8, height),
                    decoration: BoxDecoration(
                      color: _chartColor(items.indexOf(item)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _shortLabel(item['label']),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: _body(size: 9.5),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AnalyticsPieChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _AnalyticsPieChart({required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: _PieChartPainter(items),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => _ChartLegendRow(
              color: _chartColor(items.indexOf(item)),
              label: item['label']?.toString() ?? 'Profile',
              value: _asNum(item['value']).round().toString(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsScatterPlot extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _AnalyticsScatterPlot({required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: CustomPaint(
        painter: _AnalyticsScatterPlotPainter(items),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _FranchiseAnalyticsDashboard extends StatelessWidget {
  final Map<String, dynamic> charts;
  final List<dynamic> branches;

  const _FranchiseAnalyticsDashboard({
    required this.charts,
    required this.branches,
  });

  @override
  Widget build(BuildContext context) {
    final revenue = _chartList('revenue_by_branch', charts).isNotEmpty
        ? _chartList('revenue_by_branch', charts)
        : branches
              .map(
                (branch) => {
                  'label': (branch as Map<String, dynamic>)['name'],
                  'value': branch['monthly_revenue'],
                  'share': branch['franchise_share'],
                },
              )
              .toList();
    final shareSplit = _chartList('revenue_share_split', charts).isNotEmpty
        ? _chartList('revenue_share_split', charts)
        : [
            {
              'label': 'Franchise Share',
              'value': branches.fold<num>(
                0,
                (sum, branch) =>
                    sum + _asNum((branch as Map)['franchise_share']),
              ),
            },
            {
              'label': 'Head Office Share',
              'value': branches.fold<num>(
                0,
                (sum, branch) =>
                    sum +
                    _asNum((branch as Map)['monthly_revenue']) -
                    _asNum(branch['franchise_share']),
              ),
            },
          ];
    final trainerCertification = _chartList(
      'trainer_certification',
      charts,
    ).isNotEmpty
        ? _chartList('trainer_certification', charts)
        : branches
              .map(
                (branch) => {
                  'label': (branch as Map<String, dynamic>)['name'],
                  'certified': branch['certified_trainers'],
                  'total': branch['trainers'],
                },
              )
              .toList();
    final scatter = _chartList('performance_scatter', charts).isNotEmpty
        ? _chartList('performance_scatter', charts)
        : branches
              .map(
                (branch) => {
                  'label': (branch as Map<String, dynamic>)['name'],
                  'students': branch['students'],
                  'revenue': branch['monthly_revenue'],
                  'completion': branch['curriculum_completion'],
                },
              )
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FranchiseChartCard(
          title: 'Revenue by Branch',
          subtitle: 'Monthly gross revenue from backend',
          child: _FranchiseBarChart(items: revenue),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _FranchiseChartCard(
                title: 'Share Split',
                subtitle: 'Franchise vs head office',
                child: _FranchisePieChart(items: shareSplit),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FranchiseChartCard(
                title: 'Trainer Certification',
                subtitle: 'Certified trainer coverage',
                child: _FranchiseCertificationBars(
                  items: trainerCertification,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _FranchiseChartCard(
          title: 'Students vs Revenue',
          subtitle: 'Scatter plot sized by curriculum completion',
          child: _FranchiseScatterPlot(items: scatter),
        ),
      ],
    );
  }
}

class _FranchiseKpiCard extends StatelessWidget {
  final String label;
  final String value;

  const _FranchiseKpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: _title(size: 18)),
          const SizedBox(height: 3),
          Text(label, style: _body(size: 11.5)),
        ],
      ),
    );
  }
}

class _FranchiseChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _FranchiseChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _title(size: 15)),
          const SizedBox(height: 3),
          Text(subtitle, style: _body(size: 11)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FranchiseBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _FranchiseBarChart({required this.items});

  @override
  Widget build(BuildContext context) {
    final maxValue = items.fold<num>(
      0,
      (max, item) => math.max(max, _asNum(item['value'])),
    );
    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items.map((item) {
          final value = _asNum(item['value']);
          final height = maxValue == 0 ? 0.0 : ((value / maxValue) * 96).toDouble();
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _compactMoney(value),
                    style: _body(size: 10.5, color: const Color(0xFF1C1C1E)),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    height: math.max<double>(8, height),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14A0E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _shortLabel(item['label']),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: _body(size: 9.5),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FranchisePieChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _FranchisePieChart({required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: _PieChartPainter(items),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => _ChartLegendRow(
              color: _chartColor(items.indexOf(item)),
              label: item['label']?.toString() ?? 'Share',
              value: _compactMoney(_asNum(item['value'])),
            ),
          ),
        ],
      ),
    );
  }
}

class _FranchiseCertificationBars extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _FranchiseCertificationBars({required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Column(
        children: items.map((item) {
          final total = math.max(1, _asNum(item['total']));
          final certified = _asNum(item['certified']);
          final percent = (certified / total).clamp(0, 1).toDouble();
          return Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _shortLabel(item['label']),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _body(size: 10.5),
                      ),
                    ),
                    Text(
                      '${certified.toInt()}/${total.toInt()}',
                      style: _body(size: 10.5, color: const Color(0xFF1C1C1E)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFECECEF),
                    color: const Color(0xFF46A800),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FranchiseScatterPlot extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _FranchiseScatterPlot({required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: CustomPaint(
        painter: _ScatterPlotPainter(items),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ChartLegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _ChartLegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _body(size: 10.5),
            ),
          ),
          Text(value, style: _body(size: 10.5, color: const Color(0xFF1C1C1E))),
        ],
      ),
    );
  }
}

class _FranchiseFeatureGrid extends StatelessWidget {
  final List<dynamic> items;
  final Map<String, dynamic> charts;
  final List<dynamic> branches;
  final List<dynamic> leaderboard;

  const _FranchiseFeatureGrid({
    required this.items,
    required this.charts,
    required this.branches,
    required this.leaderboard,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        return GridView.count(
          crossAxisCount: narrow ? 1 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: narrow ? 1.0 : 1.15,
          children: items
              .map(
                (item) => _FranchiseFeatureTile(
                  item: item as Map<String, dynamic>,
                  charts: charts,
                  branches: branches,
                  leaderboard: leaderboard,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _FranchiseFeatureTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final Map<String, dynamic> charts;
  final List<dynamic> branches;
  final List<dynamic> leaderboard;

  const _FranchiseFeatureTile({
    required this.item,
    required this.charts,
    required this.branches,
    required this.leaderboard,
  });

  @override
  Widget build(BuildContext context) {
    final color = _franchiseColor(item['color']?.toString());
    final icon = item['icon']?.toString();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_franchiseIcon(icon), color: color, size: 23),
          const SizedBox(height: 10),
          Text(
            item['title']?.toString() ?? 'Feature',
            style: _title(size: 14),
          ),
          const SizedBox(height: 5),
          Text(
            item['detail']?.toString() ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _body(size: 11.5),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _FranchiseFeatureChart(
              icon: icon,
              charts: charts,
              branches: branches,
              leaderboard: leaderboard,
            ),
          ),
        ],
      ),
    );
  }
}

class _FranchiseFeatureChart extends StatelessWidget {
  final String? icon;
  final Map<String, dynamic> charts;
  final List<dynamic> branches;
  final List<dynamic> leaderboard;

  const _FranchiseFeatureChart({
    required this.icon,
    required this.charts,
    required this.branches,
    required this.leaderboard,
  });

  @override
  Widget build(BuildContext context) {
    switch (icon) {
      case 'revenue':
        return _FranchisePieChart(items: _franchiseShareSplit(charts, branches));
      case 'analytics':
        return _FranchiseScatterPlot(
          items: _franchisePerformanceScatter(charts, branches),
        );
      case 'curriculum':
        return _AnalyticsBarChart(
          items: _franchiseCurriculumItems(branches),
          valueSuffix: '%',
        );
      case 'certificate':
        return _FranchiseCertificationBars(
          items: _franchiseTrainerCertification(charts, branches),
        );
      case 'leaderboard':
        return _AnalyticsBarChart(
          items: _franchiseLeaderboardItems(leaderboard),
        );
      case 'branches':
      default:
        return _AnalyticsBarChart(items: _franchiseBranchStudentItems(branches));
    }
  }
}

class _BranchControlCard extends StatelessWidget {
  final Map<String, dynamic> branch;

  const _BranchControlCard({required this.branch});

  @override
  Widget build(BuildContext context) {
    final status = branch['status']?.toString() ?? 'Active';
    final color = status.toLowerCase() == 'watch'
        ? const Color(0xFFF59000)
        : const Color(0xFF46A800);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  branch['name']?.toString() ?? 'Branch',
                  style: _title(size: 16),
                ),
              ),
              _RiskChip(label: status, color: color),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Manager: ${branch['manager'] ?? 'Not assigned'}',
            style: _body(),
          ),
          const SizedBox(height: 12),
          _BranchInfoRow(
            left: 'Students',
            leftValue: branch['students']?.toString() ?? '0',
            right: 'Trainers',
            rightValue: branch['trainers']?.toString() ?? '0',
          ),
          _BranchInfoRow(
            left: 'Revenue',
            leftValue: _money(branch['monthly_revenue']),
            right: 'Share',
            rightValue: _money(branch['franchise_share']),
          ),
          _BranchInfoRow(
            left: 'Curriculum',
            leftValue: '${branch['curriculum_completion'] ?? 0}%',
            right: 'Certified',
            rightValue: branch['certified_trainers']?.toString() ?? '0',
          ),
        ],
      ),
    );
  }
}

class _BranchInfoRow extends StatelessWidget {
  final String left;
  final String leftValue;
  final String right;
  final String rightValue;

  const _BranchInfoRow({
    required this.left,
    required this.leftValue,
    required this.right,
    required this.rightValue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: _InfoPair(label: left, value: leftValue)),
          const SizedBox(width: 10),
          Expanded(child: _InfoPair(label: right, value: rightValue)),
        ],
      ),
    );
  }
}

class _InfoPair extends StatelessWidget {
  final String label;
  final String value;

  const _InfoPair({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: _title(size: 14)),
          Text(label, style: _body(size: 11)),
        ],
      ),
    );
  }
}

class _LeaderboardCard extends StatelessWidget {
  final List<dynamic> items;

  const _LeaderboardCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(Colors.white),
      child: Column(
        children: items
            .map(
              (item) => _LeaderboardRow(
                item: item as Map<String, dynamic>,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final Map<String, dynamic> item;

  const _LeaderboardRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: const Color(0xFF14A0E0).withValues(alpha: .12),
            child: Text(
              item['rank']?.toString() ?? '-',
              style: _body(color: const Color(0xFF14A0E0), size: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['branch']?.toString() ?? 'Branch',
                    style: _title(size: 14)),
                Text(item['badge']?.toString() ?? '', style: _body(size: 11)),
              ],
            ),
          ),
          Text('${item['score'] ?? 0}', style: _title(size: 16)),
        ],
      ),
    );
  }
}

class _RiskChip extends StatelessWidget {
  final String label;
  final Color color;

  const _RiskChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: _body(color: color, size: 11)),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> items;

  _PieChartPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    final total = items.fold<num>(0, (sum, item) => sum + _asNum(item['value']));
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    var start = -math.pi / 2;

    if (total <= 0) {
      final paint = Paint()..color = const Color(0xFFECECEF);
      canvas.drawCircle(center, radius, paint);
      return;
    }

    for (var index = 0; index < items.length; index++) {
      final sweep = (_asNum(items[index]['value']) / total) * math.pi * 2;
      final paint = Paint()
        ..color = _chartColor(index)
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, start, sweep, true, paint);
      start += sweep;
    }

    canvas.drawCircle(
      center,
      radius * .52,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}

class _ScatterPlotPainter extends CustomPainter {
  final List<Map<String, dynamic>> items;

  _ScatterPlotPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const top = 14.0;
    const right = 12.0;
    const bottom = 34.0;
    final plot = Rect.fromLTWH(
      left,
      top,
      size.width - left - right,
      size.height - top - bottom,
    );
    final axisPaint = Paint()
      ..color = const Color(0xFFE3E3E8)
      ..strokeWidth = 1;
    final gridPaint = Paint()
      ..color = const Color(0xFFF0F0F3)
      ..strokeWidth = 1;

    for (var i = 0; i <= 3; i++) {
      final y = plot.top + (plot.height / 3) * i;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }
    canvas.drawLine(plot.bottomLeft, plot.bottomRight, axisPaint);
    canvas.drawLine(plot.bottomLeft, plot.topLeft, axisPaint);

    final maxStudents = math.max<num>(
      1,
      items.fold<num>(0, (max, item) => math.max(max, _asNum(item['students']))),
    );
    final maxRevenue = math.max<num>(
      1,
      items.fold<num>(0, (max, item) => math.max(max, _asNum(item['revenue']))),
    );

    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final x =
          plot.left +
          ((_asNum(item['students']) / maxStudents) * plot.width).toDouble();
      final y =
          plot.bottom -
          ((_asNum(item['revenue']) / maxRevenue) * plot.height).toDouble();
      final completion = _asNum(item['completion']).clamp(0, 100);
      final radius = 6 + (completion / 100) * 7;
      final color = _chartColor(index);
      canvas.drawCircle(
        Offset(x, y),
        radius.toDouble(),
        Paint()..color = color.withValues(alpha: .18),
      );
      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = color);
    }

    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    labelPainter.text = TextSpan(
      text: 'Students',
      style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF8E8E93)),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(plot.right - labelPainter.width, plot.bottom + 12));

    labelPainter.text = TextSpan(
      text: 'Revenue',
      style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF8E8E93)),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(0, plot.top));
  }

  @override
  bool shouldRepaint(covariant _ScatterPlotPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}

class _AnalyticsScatterPlotPainter extends CustomPainter {
  final List<Map<String, dynamic>> items;

  _AnalyticsScatterPlotPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0;
    const top = 14.0;
    const right = 12.0;
    const bottom = 34.0;
    final plot = Rect.fromLTWH(
      left,
      top,
      size.width - left - right,
      size.height - top - bottom,
    );
    final axisPaint = Paint()
      ..color = const Color(0xFFE3E3E8)
      ..strokeWidth = 1;
    final gridPaint = Paint()
      ..color = const Color(0xFFF0F0F3)
      ..strokeWidth = 1;

    for (var i = 0; i <= 3; i++) {
      final y = plot.top + (plot.height / 3) * i;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }
    canvas.drawLine(plot.bottomLeft, plot.bottomRight, axisPaint);
    canvas.drawLine(plot.bottomLeft, plot.topLeft, axisPaint);

    final maxX = math.max<num>(
      1,
      items.fold<num>(0, (max, item) => math.max(max, _asNum(item['x']))),
    );
    final maxY = math.max<num>(
      1,
      items.fold<num>(0, (max, item) => math.max(max, _asNum(item['y']))),
    );

    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final x = plot.left + ((_asNum(item['x']) / maxX) * plot.width).toDouble();
      final y = plot.bottom - ((_asNum(item['y']) / maxY) * plot.height).toDouble();
      final sizeScore = _asNum(item['size']).clamp(0, 100);
      final radius = 6 + (sizeScore / 100) * 7;
      final color = _chartColor(index);
      canvas.drawCircle(
        Offset(x, y),
        radius.toDouble(),
        Paint()..color = color.withValues(alpha: .18),
      );
      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = color);
    }

    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    labelPainter.text = TextSpan(
      text: 'Profiles',
      style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF8E8E93)),
    );
    labelPainter.layout();
    labelPainter.paint(
      canvas,
      Offset(plot.right - labelPainter.width, plot.bottom + 12),
    );

    labelPainter.text = TextSpan(
      text: 'Confidence',
      style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF8E8E93)),
    );
    labelPainter.layout();
    labelPainter.paint(canvas, Offset(0, plot.top));
  }

  @override
  bool shouldRepaint(covariant _AnalyticsScatterPlotPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}

List<Map<String, dynamic>> _chartList(
  String key,
  Map<String, dynamic> charts,
) {
  return ((charts[key] as List?) ?? const [])
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

List<Map<String, dynamic>> _franchiseShareSplit(
  Map<String, dynamic> charts,
  List<dynamic> branches,
) {
  final fromBackend = _chartList('revenue_share_split', charts);
  if (fromBackend.isNotEmpty) return fromBackend;
  return [
    {
      'label': 'Franchise Share',
      'value': branches.fold<num>(
        0,
        (sum, branch) => sum + _asNum((branch as Map)['franchise_share']),
      ),
    },
    {
      'label': 'Head Office Share',
      'value': branches.fold<num>(
        0,
        (sum, branch) =>
            sum +
            _asNum((branch as Map)['monthly_revenue']) -
            _asNum(branch['franchise_share']),
      ),
    },
  ];
}

List<Map<String, dynamic>> _franchiseTrainerCertification(
  Map<String, dynamic> charts,
  List<dynamic> branches,
) {
  final fromBackend = _chartList('trainer_certification', charts);
  if (fromBackend.isNotEmpty) return fromBackend;
  return branches
      .map(
        (branch) => {
          'label': (branch as Map<String, dynamic>)['name'],
          'certified': branch['certified_trainers'],
          'total': branch['trainers'],
        },
      )
      .toList();
}

List<Map<String, dynamic>> _franchisePerformanceScatter(
  Map<String, dynamic> charts,
  List<dynamic> branches,
) {
  final fromBackend = _chartList('performance_scatter', charts);
  if (fromBackend.isNotEmpty) return fromBackend;
  return branches
      .map(
        (branch) => {
          'label': (branch as Map<String, dynamic>)['name'],
          'students': branch['students'],
          'revenue': branch['monthly_revenue'],
          'completion': branch['curriculum_completion'],
        },
      )
      .toList();
}

List<Map<String, dynamic>> _franchiseBranchStudentItems(List<dynamic> branches) {
  return branches
      .map(
        (branch) => {
          'label': (branch as Map<String, dynamic>)['name'],
          'value': branch['students'],
        },
      )
      .toList();
}

List<Map<String, dynamic>> _franchiseCurriculumItems(List<dynamic> branches) {
  return branches
      .map(
        (branch) => {
          'label': (branch as Map<String, dynamic>)['name'],
          'value': branch['curriculum_completion'],
        },
      )
      .toList();
}

List<Map<String, dynamic>> _franchiseLeaderboardItems(List<dynamic> leaderboard) {
  return leaderboard
      .map(
        (item) => {
          'label': (item as Map<String, dynamic>)['branch'],
          'value': item['score'],
        },
      )
      .toList();
}

num _asNum(dynamic value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

String _formatChartValue(dynamic value, dynamic format) {
  switch (format?.toString()) {
    case 'money':
      return _money(value);
    case 'percent':
      return '${_asNum(value).round()}%';
    default:
      return value?.toString() ?? '0';
  }
}

String _compactMoney(num value) {
  if (value >= 100000) {
    return 'Rs ${(value / 100000).toStringAsFixed(value % 100000 == 0 ? 0 : 1)}L';
  }
  if (value >= 1000) {
    return 'Rs ${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}K';
  }
  return 'Rs ${value.round()}';
}

String _dateParam(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _displayDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _monthLabel(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.year}';
}

String _shortLabel(dynamic label) {
  final text = label?.toString() ?? '';
  final parts = text.split(' ');
  if (parts.length <= 1) return text;
  return parts.take(2).join(' ');
}

Color _chartColor(int index) {
  const colors = [
    Color(0xFF14A0E0),
    Color(0xFF46A800),
    Color(0xFFF59000),
    Color(0xFFBB6EF0),
    Color(0xFFEC3A3A),
  ];
  return colors[index % colors.length];
}

IconData _franchiseIcon(String? icon) {
  switch (icon) {
    case 'revenue':
      return Icons.payments_rounded;
    case 'analytics':
      return Icons.query_stats_rounded;
    case 'curriculum':
      return Icons.menu_book_rounded;
    case 'certificate':
      return Icons.verified_rounded;
    case 'leaderboard':
      return Icons.leaderboard_rounded;
    case 'branches':
    default:
      return Icons.account_tree_rounded;
  }
}

Color _franchiseColor(String? color) {
  switch (color) {
    case 'green':
      return const Color(0xFF46A800);
    case 'purple':
      return const Color(0xFFB800FF);
    case 'orange':
      return const Color(0xFFF59000);
    case 'red':
      return const Color(0xFFEC3A3A);
    case 'blue':
    default:
      return const Color(0xFF14A0E0);
  }
}

String _money(dynamic value) {
  final amount = value is num ? value : num.tryParse(value?.toString() ?? '');
  if (amount == null) return 'Rs 0';
  if (amount >= 100000) return 'Rs ${(amount / 100000).toStringAsFixed(1)}L';
  if (amount >= 1000) return 'Rs ${(amount / 1000).toStringAsFixed(1)}K';
  return 'Rs ${amount.round()}';
}

BoxDecoration _cardDecoration(Color color) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .05),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    );

TextStyle _title({Color? color, double size = 20}) => GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? const Color(0xFF1C1C1E),
      height: 1.2,
    );

TextStyle _body({Color? color, double size = 13}) => GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: color ?? const Color(0xFF8E8E93),
      height: 1.35,
    );

const _fallbackAnalytics = {
  'title': 'AI Analytics',
  'subtitle': 'Profile intelligence for students, parents, and trainers',
  'overall_health': 82,
  'profiles_analyzed': {
    'students': 128,
    'parents': 96,
    'trainers': 14,
  },
  'charts': {
    'kpis': [
      {'label': 'Profiles Analyzed', 'value': 238},
      {'label': 'Engagement Score', 'value': 72, 'format': 'percent'},
      {'label': 'Course Progress', 'value': 62, 'format': 'percent'},
      {'label': 'Avg XP', 'value': 1280},
    ],
    'profile_distribution': [
      {'label': 'Students', 'value': 128},
      {'label': 'Parents', 'value': 96},
      {'label': 'Trainers', 'value': 14},
    ],
    'risk_by_profile': [
      {'label': 'Students', 'value': 42},
      {'label': 'Parents', 'value': 57},
      {'label': 'Trainers', 'value': 35},
    ],
    'learning_signals': [
      {'label': 'Attendance', 'value': 312},
      {'label': 'Assignments', 'value': 18},
      {'label': 'Submissions', 'value': 144},
      {'label': 'Enrollments', 'value': 128},
    ],
    'engagement_scatter': [
      {'label': 'Students', 'x': 128, 'y': 58, 'size': 62},
      {'label': 'Parents', 'x': 96, 'y': 43, 'size': 48},
      {'label': 'Trainers', 'x': 14, 'y': 65, 'size': 72},
    ],
  },
  'insights': [
    {
      'role': 'Student',
      'total_profiles': 128,
      'active_profiles': 118,
      'risk_score': 42,
      'risk_level': 'Low',
      'summary': 'Student profile analysis is low priority.',
      'highlights': [
        'Analyze attendance, assignments, course progress, and XP',
        'Detect students who need counselling or academic support',
        'Recommend personalized learning paths',
      ],
    },
    {
      'role': 'Parent',
      'total_profiles': 96,
      'active_profiles': 84,
      'risk_score': 57,
      'risk_level': 'Medium',
      'summary': 'Parent profile analysis is medium priority.',
      'highlights': [
        'Analyze fee follow-ups and communication engagement',
        'Identify parents needing progress reports',
        'Generate child performance summaries',
      ],
    },
    {
      'role': 'Trainer',
      'total_profiles': 14,
      'active_profiles': 13,
      'risk_score': 35,
      'risk_level': 'Low',
      'summary': 'Trainer profile analysis is low priority.',
      'highlights': [
        'Review class load and student outcomes',
        'Detect batches needing trainer support',
        'Suggest lesson and feedback improvements',
      ],
    },
  ],
  'recommendations': [
    'Run weekly AI profile analysis for all active users',
    'Send automated parent progress summaries',
    'Create intervention tasks for at-risk students',
    'Share trainer action plans for weak batches',
  ],
};

const _fallbackFranchise = {
  'title': 'Franchise Management',
  'subtitle': 'Multi-branch control, revenue, curriculum, trainers, and leaderboard',
  'overview': {
    'branches': 6,
    'active_students': 842,
    'monthly_revenue': 'Rs 18.4L',
    'revenue_share': '28%',
  },
  'features': [
    {
      'title': 'Multi-branch control',
      'detail': 'Monitor branch operations, students, trainers, and activity.',
      'icon': 'branches',
      'color': 'blue',
    },
    {
      'title': 'Revenue sharing',
      'detail': 'Track branch revenue split and pending settlements.',
      'icon': 'revenue',
      'color': 'green',
    },
    {
      'title': 'Franchise analytics',
      'detail': 'Compare branch growth, retention, quality, and compliance.',
      'icon': 'analytics',
      'color': 'purple',
    },
    {
      'title': 'Standardized curriculum',
      'detail': 'Push common courses, lessons, assignments, and assessments.',
      'icon': 'curriculum',
      'color': 'orange',
    },
    {
      'title': 'Trainer certification',
      'detail': 'Track trainer certification, renewals, and expiry dates.',
      'icon': 'certificate',
      'color': 'red',
    },
    {
      'title': 'Branch leaderboard',
      'detail': 'Rank branches by revenue, completion, quality, and compliance.',
      'icon': 'leaderboard',
      'color': 'blue',
    },
  ],
  'branches': [
    {
      'name': 'Chennai Adyar',
      'manager': 'Priya Raman',
      'students': 168,
      'trainers': 8,
      'monthly_revenue': 420000,
      'franchise_share': 117600,
      'curriculum_completion': 94,
      'certified_trainers': 7,
      'status': 'Excellent',
    },
    {
      'name': 'Coimbatore RS Puram',
      'manager': 'Arun Kumar',
      'students': 142,
      'trainers': 6,
      'monthly_revenue': 336000,
      'franchise_share': 94080,
      'curriculum_completion': 89,
      'certified_trainers': 5,
      'status': 'Good',
    },
    {
      'name': 'Madurai KK Nagar',
      'manager': 'Nivetha S',
      'students': 96,
      'trainers': 5,
      'monthly_revenue': 214000,
      'franchise_share': 59920,
      'curriculum_completion': 81,
      'certified_trainers': 4,
      'status': 'Watch',
    },
  ],
  'leaderboard': [
    {'rank': 1, 'branch': 'Chennai Adyar', 'score': 96, 'badge': 'Top Performer'},
    {'rank': 2, 'branch': 'Coimbatore RS Puram', 'score': 90, 'badge': 'Fast Growth'},
    {'rank': 3, 'branch': 'Madurai KK Nagar', 'score': 82, 'badge': 'Needs Support'},
  ],
};
