part of 'student_screen.dart';

enum _CareerSection { placement, internship }

class PlacementPage extends StatefulWidget {
  final VoidCallback? onBack;
  const PlacementPage({super.key, this.onBack});

  @override
  State<PlacementPage> createState() => _PlacementPageState();
}

class _PlacementPageState extends State<PlacementPage> {
  final PlacementService _placementService = PlacementService();
  final InterviewSyllabusService _syllabusService = InterviewSyllabusService();

  List<_PlacementCompany> _ongoingCompanies = _fallbackOngoingCompanies;
  List<_PlacementCompany> _upcomingCompanies = _fallbackUpcomingCompanies;
  List<_GuideStep> _resumeSteps = _fallbackResumeSteps;
  List<_GuideStep> _interviewPrep = _fallbackInterviewPrep;
  List<_GuideStep> _interviewDetails = _fallbackInterviewDetails;
  List<_InternshipOpening> _internshipOpenings = _fallbackInternshipOpenings;
  List<Map<String, dynamic>> _syllabusFiles = const [];
  _CareerSection _careerSection = _CareerSection.placement;
  _PlacementStats _stats = const _PlacementStats(
    ongoing: 2,
    upcoming: 2,
    roundsAvg: 4,
  );
  bool _isLoading = true;

  static const _defaultOngoingCompanies = [
    _PlacementCompany(
      id: 'infosys-springboard',
      name: 'Infosys Springboard',
      status: 'Ongoing',
      date: 'Applications close: 18 Jun',
      roles: ['Junior Flutter Developer', 'QA Automation Trainee'],
      package: '3.6 - 5 LPA',
      jobDescription:
          'Build mobile screens, connect REST APIs, fix UI bugs, write basic widget tests, and document delivery status.',
      rounds: [
        'Aptitude and logical reasoning',
        'Coding task or debugging round',
        'Technical interview',
        'HR discussion',
      ],
      color: _T.blue,
      tint: _T.tintBlue,
      applied: false,
    ),
    _PlacementCompany(
      id: 'tcs-ion',
      name: 'TCS iON',
      status: 'Ongoing',
      date: 'Drive date: 22 Jun',
      roles: ['Python Developer Trainee', 'Data Analyst Intern'],
      package: '3 - 4.5 LPA',
      jobDescription:
          'Work on Python scripts, SQL reports, dashboards, data cleaning, and client support under a senior engineer.',
      rounds: [
        'Online aptitude test',
        'Python and SQL assessment',
        'Project explanation round',
        'Managerial and HR interview',
      ],
      color: _T.green,
      tint: _T.tintGreen,
      applied: false,
    ),
  ];

  static const _defaultUpcomingCompanies = [
    _PlacementCompany(
      id: 'zoho-schools-partner-drive',
      name: 'Zoho Schools Partner Drive',
      status: 'Upcoming',
      date: 'Expected: 30 Jun',
      roles: ['Software Engineer Trainee', 'Technical Support Engineer'],
      package: '4 - 6 LPA',
      jobDescription:
          'Solve programming problems, understand product workflows, troubleshoot customer cases, and communicate solutions clearly.',
      rounds: [
        'Programming basics test',
        'Advanced coding or case study',
        'Technical panel',
        'Culture and HR round',
      ],
      color: _T.orange,
      tint: _T.tintOrange,
      applied: false,
    ),
    _PlacementCompany(
      id: 'pinesphere-partner-network',
      name: 'Pinesphere Partner Network',
      status: 'Upcoming',
      date: 'Expected: 5 Jul',
      roles: ['AI Tools Intern', 'Frontend Developer Intern'],
      package: 'Internship + PPO',
      jobDescription:
          'Create AI-assisted workflows, prepare prompts, design responsive Flutter UI, and present weekly progress.',
      rounds: [
        'Resume shortlisting',
        'Portfolio or project demo',
        'Technical interview',
        'Final HR discussion',
      ],
      color: _T.purple,
      tint: _T.tintPurple,
      applied: false,
    ),
  ];

  static const _defaultResumeSteps = [
    _GuideStep(
      title: 'Add a clear headline',
      detail: 'Example: Flutter Developer Trainee | Python | SQL | REST APIs.',
    ),
    _GuideStep(
      title: 'Show projects first',
      detail:
          'Add 2-3 projects with problem, tech stack, features, and result.',
    ),
    _GuideStep(
      title: 'Use measurable points',
      detail:
          'Write outcomes like built 8 screens, reduced bugs, or completed 5 APIs.',
    ),
    _GuideStep(
      title: 'Keep it one page',
      detail:
          'Use simple sections: summary, skills, projects, education, certifications.',
    ),
  ];

  static const _defaultInterviewPrep = [
    _GuideStep(
      title: 'Before interview',
      detail:
          'Revise your projects, resume points, company profile, and role description.',
    ),
    _GuideStep(
      title: 'Technical round',
      detail:
          'Prepare OOP, DBMS, SQL, Git, REST API, Flutter widgets, and basic coding.',
    ),
    _GuideStep(
      title: 'Project round',
      detail:
          'Explain what you built, why you built it, challenges, and your exact work.',
    ),
    _GuideStep(
      title: 'HR round',
      detail:
          'Prepare self introduction, strengths, weakness, location, salary, and goals.',
    ),
  ];

  static const _interviewDetailsFallback = [
    _GuideStep(
      title: 'Round 1: Aptitude',
      detail:
          'Practice percentages, time and work, logical series, and verbal basics.',
    ),
    _GuideStep(
      title: 'Round 2: Coding',
      detail:
          'Solve arrays, strings, loops, functions, SQL queries, and debugging tasks.',
    ),
    _GuideStep(
      title: 'Round 3: Technical',
      detail:
          'Answer from your resume, projects, APIs, database, and framework knowledge.',
    ),
    _GuideStep(
      title: 'Round 4: HR',
      detail:
          'Speak clearly about yourself, strengths, goals, availability, and confidence.',
    ),
  ];

  static const _fallbackOngoingCompanies = _defaultOngoingCompanies;
  static const _fallbackUpcomingCompanies = _defaultUpcomingCompanies;
  static const _fallbackResumeSteps = _defaultResumeSteps;
  static const _fallbackInterviewPrep = _defaultInterviewPrep;
  static const _fallbackInterviewDetails = _interviewDetailsFallback;

  @override
  void initState() {
    super.initState();
    _loadPlacement();
  }

  Future<void> _loadPlacement() async {
    final results = await Future.wait([
      _placementService.getPlacement(),
      _syllabusService.getStudentSyllabus(),
    ]);
    final data = results[0] as Map<String, dynamic>?;
    final syllabusFiles = results[1] as List<Map<String, dynamic>>;
    if (!mounted || data == null) {
      if (mounted) {
        setState(() {
          _syllabusFiles = syllabusFiles;
          _isLoading = false;
        });
      }
      return;
    }

    final stats = data['stats'] as Map<String, dynamic>? ?? {};
    setState(() {
      _stats = _PlacementStats(
        ongoing: _asInt(stats['ongoing'], _fallbackOngoingCompanies.length),
        upcoming: _asInt(stats['upcoming'], _fallbackUpcomingCompanies.length),
        roundsAvg: _asInt(stats['rounds_avg'], 4),
      );
      _ongoingCompanies = _parseCompanies(
        data['ongoing_companies'],
        _fallbackOngoingCompanies,
      );
      _upcomingCompanies = _parseCompanies(
        data['upcoming_companies'],
        _fallbackUpcomingCompanies,
      );
      _resumeSteps = _parseSteps(data['resume_steps'], _fallbackResumeSteps);
      _interviewPrep = _parseSteps(
        data['interview_prep'],
        _fallbackInterviewPrep,
      );
      _interviewDetails = _parseSteps(
        data['interview_details'],
        _fallbackInterviewDetails,
      );
      _internshipOpenings = _parseInternshipOpenings(
        data['internship_openings'],
        _fallbackInternshipOpenings,
      );
      _syllabusFiles = syllabusFiles;
      _isLoading = false;
    });
  }

  static int _asInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static List<_GuideStep> _parseSteps(
    dynamic value,
    List<_GuideStep> fallback,
  ) {
    if (value is! List) return fallback;
    final steps = value
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => _GuideStep(
            title: item['title']?.toString() ?? 'Step',
            detail: item['detail']?.toString() ?? '',
            videoTitle: item['video_title']?.toString(),
            videoUrl: item['video_url']?.toString(),
            pdfTitle: item['pdf_title']?.toString(),
            pdfFileName: item['pdf_file_name']?.toString(),
            pdfUrl: item['pdf_url']?.toString(),
          ),
        )
        .toList();
    return steps.isEmpty ? fallback : steps;
  }

  static List<_PlacementCompany> _parseCompanies(
    dynamic value,
    List<_PlacementCompany> fallback,
  ) {
    if (value is! List) return fallback;
    final companies = value
        .whereType<Map<String, dynamic>>()
        .map((item) => _PlacementCompany.fromJson(item))
        .toList();
    return companies.isEmpty ? fallback : companies;
  }

  static List<_InternshipOpening> _parseInternshipOpenings(
    dynamic value,
    List<_InternshipOpening> fallback,
  ) {
    if (value is! List) return fallback;
    final openings = value
        .whereType<Map<String, dynamic>>()
        .map((item) => _InternshipOpening.fromJson(item))
        .toList();
    return openings.isEmpty ? fallback : openings;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _PlacementTopBar(onBack: widget.onBack),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                const _PlacementHeroCard(),
                if (_isLoading) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(
                    minHeight: 3,
                    color: _T.green,
                    backgroundColor: _T.separator,
                  ),
                ],
                const SizedBox(height: 14),
                _PlacementStatsRow(stats: _stats),
                const SizedBox(height: 18),
                _CareerOptionSelector(
                  selected: _careerSection,
                  onChanged: (section) {
                    HapticFeedback.selectionClick();
                    setState(() => _careerSection = section);
                  },
                ),
                const SizedBox(height: 18),
                if (_careerSection == _CareerSection.internship) ...[
                  const _InternshipTrackerCard(),
                  const SizedBox(height: 18),
                  _InternshipOpeningsSection(
                    service: _placementService,
                    openings: _internshipOpenings,
                  ),
                ] else ...[
                  _PlacementSection(
                    title: 'Ongoing Companies',
                    companies: _ongoingCompanies,
                    service: _placementService,
                  ),
                  const SizedBox(height: 18),
                  _PlacementSection(
                    title: 'Upcoming Companies',
                    companies: _upcomingCompanies,
                    service: _placementService,
                  ),
                  const SizedBox(height: 18),
                  _GuideCard(
                    icon: Icons.description_rounded,
                    title: 'How To Build Resume',
                    steps: _resumeSteps,
                    accent: _T.green,
                    tint: _T.tintGreen,
                    onOpen: () => _openInstructionPage(
                      context,
                      title: 'How To Build Resume',
                      icon: Icons.description_rounded,
                      steps: _resumeSteps,
                      accent: _T.green,
                      tint: _T.tintGreen,
                      videoTitle: 'Resume building video',
                      videoNote:
                          'Watch the uploaded resume guide before preparing your final resume.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AiResumeBuilderCard(
                    service: _placementService,
                    onOpenInstructions: () => _openInstructionPage(
                      context,
                      title: 'AI Resume Builder Instructions',
                      icon: Icons.auto_awesome_rounded,
                      steps: _aiResumeInstructions,
                      accent: _T.purple,
                      tint: _T.tintPurple,
                      videoTitle: 'AI resume builder video',
                      videoNote:
                          'Use the uploaded walkthrough to enter complete details correctly.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _GuideCard(
                    icon: Icons.record_voice_over_rounded,
                    title: 'How To Prepare For Interviews',
                    steps: _interviewPrep,
                    accent: _T.blue,
                    tint: _T.tintBlue,
                    onOpen: () => _openInstructionPage(
                      context,
                      title: 'How To Prepare For Interviews',
                      icon: Icons.record_voice_over_rounded,
                      steps: _interviewPrep,
                      accent: _T.blue,
                      tint: _T.tintBlue,
                      videoTitle: 'Interview preparation video',
                      videoNote:
                          'Review the uploaded preparation videos and PDFs for each round.',
                    ),
                  ),
                  if (_interviewPrep.any(
                        (step) => step.hasVideo || step.hasPdf,
                      ) ||
                      _syllabusFiles.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _UploadedInterviewResourcesCard(
                      steps: _interviewPrep,
                      syllabusFiles: _syllabusFiles,
                      accent: _T.blue,
                      tint: _T.tintBlue,
                    ),
                  ],
                  const SizedBox(height: 14),
                  _InterviewRoundsCard(
                    steps: _interviewDetails,
                    onOpen: () => _openInstructionPage(
                      context,
                      title: 'Interview Details',
                      icon: Icons.route_rounded,
                      steps: _interviewDetails,
                      accent: _T.orange,
                      tint: _T.tintOrange,
                      videoTitle: 'Interview round videos',
                      videoNote:
                          'Open the uploaded resources for aptitude, coding, technical, and HR rounds.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AiInterviewPracticeCard(service: _placementService),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _aiResumeInstructions = [
    _GuideStep(
      title: 'Enter complete details',
      detail:
          'Add your name, role target, skills, projects, education, and certifications.',
    ),
    _GuideStep(
      title: 'Generate with AI',
      detail:
          'AI prepares a resume draft with summary, skills, projects, and education sections.',
    ),
    _GuideStep(
      title: 'Review before upload',
      detail:
          'Check spelling, numbers, links, dates, and company-specific keywords.',
    ),
    _GuideStep(
      title: 'Upload for company apply',
      detail:
          'Use the Upload Resume option inside a company card before applying.',
    ),
  ];

  void _openInstructionPage(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<_GuideStep> steps,
    required Color accent,
    required Color tint,
    required String videoTitle,
    required String videoNote,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PlacementInstructionPage(
          title: title,
          icon: icon,
          steps: steps,
          accent: accent,
          tint: tint,
          videoTitle: videoTitle,
          videoNote: videoNote,
        ),
      ),
    );
  }
}

class _PlacementCompany {
  final String id;
  final String name;
  final String status;
  final String date;
  final List<String> roles;
  final String package;
  final String jobDescription;
  final List<String> rounds;
  final Color color;
  final Color tint;
  final bool applied;
  final String? resumeFile;
  final String? resumeUploadType;
  final String? resumeSource;
  final String? resumeLink;
  final String? resumeLocalPath;
  final String? resumeUrl;

  const _PlacementCompany({
    required this.id,
    required this.name,
    required this.status,
    required this.date,
    required this.roles,
    required this.package,
    required this.jobDescription,
    required this.rounds,
    required this.color,
    required this.tint,
    required this.applied,
    this.resumeFile,
    this.resumeUploadType,
    this.resumeSource,
    this.resumeLink,
    this.resumeLocalPath,
    this.resumeUrl,
  });

  factory _PlacementCompany.fromJson(Map<String, dynamic> json) {
    final colors = _placementColor(json['color']?.toString());
    return _PlacementCompany(
      id: json['id']?.toString() ?? json['name']?.toString() ?? 'company',
      name: json['name']?.toString() ?? 'Company',
      status: json['status']?.toString() ?? 'Upcoming',
      date: json['date']?.toString() ?? '',
      roles: _stringList(json['roles']),
      package: json['package']?.toString() ?? '',
      jobDescription:
          json['job_description']?.toString() ??
          json['jobDescription']?.toString() ??
          '',
      rounds: _stringList(json['rounds']),
      color: colors.key,
      tint: colors.value,
      applied: json['applied'] == true,
      resumeFile: json['resume_file']?.toString(),
      resumeUploadType: json['resume_upload_type']?.toString(),
      resumeSource: json['resume_source']?.toString(),
      resumeLink: json['resume_link']?.toString(),
      resumeLocalPath: json['resume_local_path']?.toString(),
      resumeUrl: json['resume_url']?.toString(),
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }
}

class _PlacementStats {
  final int ongoing;
  final int upcoming;
  final int roundsAvg;

  const _PlacementStats({
    required this.ongoing,
    required this.upcoming,
    required this.roundsAvg,
  });
}

MapEntry<Color, Color> _placementColor(String? value) {
  switch (value) {
    case 'green':
      return const MapEntry(_T.green, _T.tintGreen);
    case 'orange':
      return const MapEntry(_T.orange, _T.tintOrange);
    case 'purple':
      return const MapEntry(_T.purple, _T.tintPurple);
    case 'red':
      return const MapEntry(_T.red, _T.tintRed);
    case 'blue':
    default:
      return const MapEntry(_T.blue, _T.tintBlue);
  }
}

Future<void> _openPlacementResource(
  BuildContext context,
  String target, {
  String? fileName,
  required String missingMessage,
}) async {
  final resource = _resolvePlacementResource(target, fileName: fileName);

  if (resource.isEmpty) {
    _placementSnack(context, missingMessage);
    return;
  }

  try {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', resource]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [resource]);
    } else {
      await Process.start('xdg-open', [resource]);
    }
    if (context.mounted) _placementSnack(context, 'Opening file...');
  } catch (_) {
    if (context.mounted) {
      _placementSnack(context, 'Could not open this resource.');
    }
  }
}

Future<void> _downloadPlacementResource(
  BuildContext context,
  String target, {
  String? fileName,
  required String missingMessage,
}) async {
  final resource = _resolvePlacementResource(target, fileName: fileName);
  if (resource.isEmpty) {
    _placementSnack(context, missingMessage);
    return;
  }

  try {
    final localFile = _localPlacementFile(resource, fileName: fileName);
    if (localFile != null) {
      if (!localFile.existsSync()) {
        if (context.mounted) {
          _placementSnack(context, 'Local file is not available.');
        }
        return;
      }

      final downloads = _placementDownloadsDirectory();
      if (!downloads.existsSync()) downloads.createSync(recursive: true);
      final safeName = _safePlacementFileName(
        _placementDownloadName(localFile.path, fileName),
      );
      final targetFile = File(
        '${downloads.path}${Platform.pathSeparator}$safeName',
      );
      await localFile.copy(targetFile.path);

      if (context.mounted) {
        _placementSnack(context, 'Downloaded to ${targetFile.path}');
      }
      return;
    }

    final uri = Uri.tryParse(resource);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      if (context.mounted) {
        _placementSnack(context, 'Please upload a file or valid URL first.');
      }
      return;
    }

    final response = await http
        .get(uri, headers: ApiService.multipartHeaders)
        .timeout(const Duration(minutes: 2));
    if (response.statusCode != 200) {
      if (context.mounted) {
        _placementSnack(
          context,
          'Download failed with status ${response.statusCode}.',
        );
      }
      return;
    }

    final downloads = _placementDownloadsDirectory();
    if (!downloads.existsSync()) downloads.createSync(recursive: true);

    final safeName = _safePlacementFileName(
      _placementDownloadName(resource, fileName),
    );
    final file = File('${downloads.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(response.bodyBytes, flush: true);

    if (context.mounted) {
      _placementSnack(context, 'Downloaded to ${file.path}');
    }
  } catch (error) {
    if (context.mounted) {
      _placementSnack(context, 'Download failed: $error');
    }
  }
}

String _resolvePlacementResource(String target, {String? fileName}) {
  var resource = target.trim();
  final safeFileName = fileName?.trim();
  if (resource.isEmpty && safeFileName != null && safeFileName.isNotEmpty) {
    resource =
        '${ApiService.studentBaseUrl}/placement/resources/pdf/${Uri.encodeComponent(safeFileName)}';
  }

  if (resource.startsWith('/')) {
    resource = '${ApiService.baseUrl}$resource';
  }

  return resource;
}

File? _localPlacementFile(String resource, {String? fileName}) {
  if (resource.startsWith('file:///')) {
    return File(Uri.parse(resource).toFilePath());
  }

  if (RegExp(r'^[A-Za-z]:[\\/]').hasMatch(resource) ||
      resource.startsWith(r'\\')) {
    final type = FileSystemEntity.typeSync(resource);
    if (type == FileSystemEntityType.file) return File(resource);
    if (type == FileSystemEntityType.directory) {
      final safeName = fileName?.trim() ?? '';
      if (safeName.isEmpty) return null;

      final directory = Directory(resource);
      final candidates = safeName.contains('.')
          ? [safeName]
          : [
              safeName,
              '$safeName.pdf',
              '$safeName.mp4',
              '$safeName.mov',
              '$safeName.webm',
            ];
      for (final candidate in candidates) {
        final file = File('${directory.path}${Platform.pathSeparator}$candidate');
        if (file.existsSync()) return file;
      }
    }
    return null;
  }

  return null;
}

Directory _placementDownloadsDirectory() {
  final userProfile = Platform.environment['USERPROFILE'];
  if (Platform.isWindows && userProfile != null && userProfile.isNotEmpty) {
    return Directory('$userProfile${Platform.pathSeparator}Downloads');
  }

  final home = Platform.environment['HOME'];
  if (home != null && home.isNotEmpty) {
    return Directory('$home${Platform.pathSeparator}Downloads');
  }

  return Directory.current;
}

String _safePlacementFileName(String value) {
  final cleaned = value
      .replaceAll(RegExp(r'[<>:"/\\|?*]'), '-')
      .replaceAll(RegExp(r'\s+'), '-');
  return cleaned.isEmpty ? 'placement-resource' : cleaned;
}

String _placementDownloadName(String resource, String? fileName) {
  final preferred = fileName?.trim() ?? '';
  final uriName = Uri.parse(resource).pathSegments.isEmpty
      ? ''
      : Uri.parse(resource).pathSegments.last;
  if (preferred.isEmpty) return uriName.isEmpty ? 'placement-resource' : uriName;
  if (preferred.contains('.')) return preferred;

  final extensionMatch = RegExp(r'\.[A-Za-z0-9]+$').firstMatch(uriName);
  final extension = extensionMatch?.group(0) ?? '';
  return extension.isEmpty ? preferred : '$preferred$extension';
}

void _placementSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _GuideStep {
  final String title;
  final String detail;
  final String? videoTitle;
  final String? videoUrl;
  final String? pdfTitle;
  final String? pdfFileName;
  final String? pdfUrl;

  const _GuideStep({
    required this.title,
    required this.detail,
    this.videoTitle,
    this.videoUrl,
    this.pdfTitle,
    this.pdfFileName,
    this.pdfUrl,
  });

  bool get hasVideo => (videoUrl ?? '').trim().isNotEmpty;
  bool get hasPdf =>
      (pdfUrl ?? '').trim().isNotEmpty || (pdfFileName ?? '').trim().isNotEmpty;
}

class _PlacementTopBar extends StatelessWidget {
  final VoidCallback? onBack;
  const _PlacementTopBar({this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: _T.bg,
      child: Row(
        children: [
          _StudentBackButton(
            onTap: onBack ?? () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _T.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.work_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jobs', style: _T.title3()),
                Text('Placement and internship options', style: _T.caption1()),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _T.green.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Ready',
              style: GoogleFonts.inter(
                color: _T.green,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlacementHeroCard extends StatelessWidget {
  const _PlacementHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _T.blueDeep,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _T.blueDeep.withValues(alpha: .28),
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
                Text(
                  'Jobs',
                  style: _T.title3(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose Placement for company drives and interview prep, or Internships for assigned projects, openings, mentor feedback, and certificates.',
                  style: _T.subheadline(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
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

class _PlacementStatsRow extends StatelessWidget {
  final _PlacementStats stats;

  const _PlacementStatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PlacementStatCard(
            value: stats.ongoing.toString(),
            label: 'Ongoing',
            icon: Icons.play_circle_fill_rounded,
            color: _T.green,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _PlacementStatCard(
            value: stats.upcoming.toString(),
            label: 'Upcoming',
            icon: Icons.event_rounded,
            color: _T.orange,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _PlacementStatCard(
            value: stats.roundsAvg.toString(),
            label: 'Rounds Avg',
            icon: Icons.groups_rounded,
            color: _T.purple,
          ),
        ),
      ],
    );
  }
}

class _PlacementStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _PlacementStatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .32),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          Text(label, style: _T.caption1(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _CareerOptionSelector extends StatelessWidget {
  final _CareerSection selected;
  final ValueChanged<_CareerSection> onChanged;

  const _CareerOptionSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CareerOptionCard(
            title: 'Placement',
            subtitle: 'Company drives',
            icon: Icons.business_center_rounded,
            color: _T.blue,
            selected: selected == _CareerSection.placement,
            onTap: () => onChanged(_CareerSection.placement),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CareerOptionCard(
            title: 'Internships',
            subtitle: 'Projects & openings',
            icon: Icons.assignment_turned_in_rounded,
            color: _T.purple,
            selected: selected == _CareerSection.internship,
            onTap: () => onChanged(_CareerSection.internship),
          ),
        ),
      ],
    );
  }
}

class _CareerOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CareerOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color : _T.bgElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : _T.separator,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (selected ? color : Colors.black).withValues(
                alpha: selected ? .24 : .05,
              ),
              blurRadius: selected ? 18 : 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : color,
              size: 24,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _T.headline(
                color: selected ? Colors.white : _T.labelPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _T.caption1(
                color: selected ? Colors.white70 : _T.labelTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InternshipTrackerCard extends StatefulWidget {
  const _InternshipTrackerCard();

  @override
  State<_InternshipTrackerCard> createState() => _InternshipTrackerCardState();
}

class _InternshipTrackerCardState extends State<_InternshipTrackerCard> {
  final _progressController = TextEditingController();
  final List<String> _logs = ['Weekly log submitted: API integration at 70%'];

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _submitLog() {
    final text = _progressController.text.trim();
    if (text.isEmpty) {
      _placementSnack(context, 'Add daily or weekly progress before submitting.');
      return;
    }
    setState(() {
      _logs.insert(0, text);
      _progressController.clear();
    });
    _placementSnack(context, 'Internship progress log submitted.');
  }

  @override
  Widget build(BuildContext context) {
    const milestones = [
      ('Project kickoff', 'Completed', _T.green),
      ('UI and API integration', 'Due 21 Jun', _T.blue),
      ('Mentor review demo', 'Due 28 Jun', _T.orange),
      ('Final submission', 'Due 05 Jul', _T.purple),
    ];
    const commits = [
      '8 commits pushed this week',
      'Last push: feature/internship-dashboard',
      'GitHub linked to internship tracker',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _T.tintPurple,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: _T.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Assigned Internship Project', style: _T.headline()),
                    const SizedBox(height: 3),
                    Text(
                      'AI Resume Screening Dashboard',
                      style: _T.caption1(color: _T.labelSecondary),
                    ),
                  ],
                ),
              ),
              _StatusChip(label: '68%', color: _T.purple),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Build a Flutter dashboard that ranks resumes, shows skill gaps, and exports mentor review notes.',
            style: _T.subheadline(),
          ),
          const SizedBox(height: 14),
          ...milestones.map(
            (item) => _InternshipMilestoneRow(
              title: item.$1,
              status: item.$2,
              color: item.$3,
            ),
          ),
          const SizedBox(height: 12),
          Text('Daily / weekly progress log', style: _T.caption1(color: _T.labelSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _progressController,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Example: completed login API binding and pushed tests',
              hintStyle: _T.caption1(),
              filled: true,
              fillColor: _T.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submitLog,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Submit Progress Log'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _T.purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ..._logs.take(2).map(
            (log) => _InfoLine(icon: Icons.check_circle_rounded, text: log),
          ),
          const SizedBox(height: 12),
          _InternshipInfoPanel(
            icon: Icons.commit_rounded,
            title: 'GitHub Push Integration',
            items: commits,
            color: _T.blue,
          ),
          const SizedBox(height: 10),
          _InternshipInfoPanel(
            icon: Icons.rate_review_rounded,
            title: 'Mentor Feedback',
            items: const [
              'Rating: 4.6 / 5',
              'Feedback: improve error states and add API retry handling',
            ],
            color: _T.green,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _placementSnack(
                context,
                'Internship completion certificate download started.',
              ),
              icon: const Icon(Icons.workspace_premium_rounded),
              label: const Text('Download Completion Certificate'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _T.orange,
                side: BorderSide(color: _T.orange.withValues(alpha: .4)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InternshipMilestoneRow extends StatelessWidget {
  final String title;
  final String status;
  final Color color;

  const _InternshipMilestoneRow({
    required this.title,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(Icons.flag_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: _T.subheadline(color: _T.labelPrimary))),
          _StatusChip(label: status, color: color),
        ],
      ),
    );
  }
}

class _InternshipInfoPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;
  final Color color;

  const _InternshipInfoPanel({
    required this.icon,
    required this.title,
    required this.items,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 7),
              Text(title, style: _T.caption1(color: _T.labelSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) => _InfoLine(icon: Icons.circle_rounded, text: item)),
        ],
      ),
    );
  }
}

class _InternshipOpening {
  final String id;
  final String company;
  final String role;
  final String type;
  final String location;
  final int match;
  final String status;
  final Color color;

  const _InternshipOpening({
    required this.id,
    required this.company,
    required this.role,
    required this.type,
    required this.location,
    required this.match,
    required this.status,
    required this.color,
  });

  factory _InternshipOpening.fromJson(Map<String, dynamic> json) {
    final match = json['match'];
    final company = json['company']?.toString() ?? 'Partner Company';
    final role = json['role']?.toString() ?? 'Opening';
    return _InternshipOpening(
      id: json['id']?.toString() ??
          company
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
              .replaceAll(RegExp(r'^-|-$'), ''),
      company: company,
      role: role,
      type: json['type']?.toString() ?? 'Internship',
      location: json['location']?.toString() ?? 'Location shared by company',
      match: match is num
          ? match.round()
          : int.tryParse(match?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'Open',
      color: _placementColor(json['color']?.toString()).key,
    );
  }
}

const _fallbackInternshipOpenings = [
  _InternshipOpening(
    id: 'pinesphere-flutter-internship',
    company: 'Pinesphere Partner Network',
    role: 'Flutter Internship',
    type: 'Internship',
    location: 'Coimbatore / Remote',
    match: 92,
    status: 'Open',
    color: _T.purple,
  ),
  _InternshipOpening(
    id: 'tcs-ion-data-analyst-intern',
    company: 'TCS iON',
    role: 'Data Analyst Intern',
    type: 'Internship',
    location: 'Chennai',
    match: 84,
    status: 'Under review',
    color: _T.blue,
  ),
  _InternshipOpening(
    id: 'infosys-junior-flutter-developer',
    company: 'Infosys Springboard',
    role: 'Junior Flutter Developer',
    type: 'Job',
    location: 'Bengaluru',
    match: 78,
    status: 'Applied',
    color: _T.green,
  ),
];

class _InternshipOpeningsSection extends StatelessWidget {
  final PlacementService service;
  final List<_InternshipOpening> openings;

  const _InternshipOpeningsSection({
    required this.service,
    required this.openings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Internship & Job Openings', style: _T.headline()),
        const SizedBox(height: 10),
        ...openings.map(
          (opening) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _InternshipOpeningCard(opening: opening, service: service),
          ),
        ),
      ],
    );
  }
}

class _InternshipOpeningCard extends StatefulWidget {
  final _InternshipOpening opening;
  final PlacementService service;

  const _InternshipOpeningCard({
    required this.opening,
    required this.service,
  });

  @override
  State<_InternshipOpeningCard> createState() => _InternshipOpeningCardState();
}

class _InternshipOpeningCardState extends State<_InternshipOpeningCard> {
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.opening.status;
  }

  Future<void> _apply() async {
    setState(() => _saving = true);
    await widget.service.apply(widget.opening.id);
    if (!mounted) return;
    setState(() {
      _status = 'Applied';
      _saving = false;
    });
    _placementSnack(context, 'Applied with auto-attached resume.');
  }

  Future<void> _cancel() async {
    setState(() => _saving = true);
    await widget.service.cancel(widget.opening.id);
    if (!mounted) return;
    setState(() {
      _status = 'Open';
      _saving = false;
    });
    _placementSnack(context, 'Internship application cancelled.');
  }

  @override
  Widget build(BuildContext context) {
    final opening = widget.opening;
    final canApply = _status.toLowerCase() == 'open';
    final canCancel =
        _status.toLowerCase() != 'open' &&
        _status.toLowerCase() != 'result' &&
        !_saving;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: opening.color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.business_center_rounded, color: opening.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(opening.role, style: _T.headline()),
                    const SizedBox(height: 3),
                    Text(opening.company, style: _T.caption1()),
                  ],
                ),
              ),
              _StatusChip(label: '${opening.match}% match', color: opening.color),
            ],
          ),
          const SizedBox(height: 10),
          _InfoLine(icon: Icons.work_history_rounded, text: opening.type),
          const SizedBox(height: 7),
          _InfoLine(icon: Icons.location_on_rounded, text: opening.location),
          const SizedBox(height: 12),
          _ApplicationTimeline(status: _status, color: opening.color),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canApply && !_saving ? _apply : null,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(_saving ? 'Saving...' : 'One-click Apply'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: opening.color,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _T.separator,
                    disabledForegroundColor: _T.labelTertiary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canCancel ? _cancel : null,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _T.red,
                    disabledForegroundColor: _T.labelTertiary,
                    side: BorderSide(
                      color: canCancel
                          ? _T.red.withValues(alpha: .45)
                          : _T.separator,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ApplicationTimeline extends StatelessWidget {
  final String status;
  final Color color;

  const _ApplicationTimeline({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    const steps = ['Applied', 'Under review', 'Shortlisted', 'Result'];
    final active = steps.indexWhere(
      (step) => step.toLowerCase() == status.toLowerCase(),
    );

    return Row(
      children: List.generate(steps.length, (index) {
        final done = active >= 0 && index <= active;
        return Expanded(
          child: Column(
            children: [
              Container(
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: done ? color : _T.separator,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                steps[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _T.caption2(color: done ? color : _T.labelTertiary),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _PlacementSection extends StatelessWidget {
  final String title;
  final List<_PlacementCompany> companies;
  final PlacementService service;

  const _PlacementSection({
    required this.title,
    required this.companies,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _T.headline()),
        const SizedBox(height: 10),
        ...List.generate(
          companies.length,
          (index) => Padding(
            padding: EdgeInsets.only(
              bottom: index == companies.length - 1 ? 0 : 12,
            ),
            child: _CompanyCard(company: companies[index], service: service),
          ),
        ),
      ],
    );
  }
}

enum _ResumeUploadKind { pdf, link }

enum _ResumeOptionAction { upload, downloadResume, downloadTemplate }

class _ResumeTemplateOption {
  final String id;
  final String title;
  final String detail;
  final IconData icon;

  const _ResumeTemplateOption({
    required this.id,
    required this.title,
    required this.detail,
    required this.icon,
  });

  String get fileName => '$id-resume-template.pdf';
}

const _resumeTemplateOptions = [
  _ResumeTemplateOption(
    id: 'developer-showcase',
    title: 'Developer Showcase',
    detail: 'Project-first resume with tech stack, GitHub, APIs, and impact',
    icon: Icons.terminal_rounded,
  ),
  _ResumeTemplateOption(
    id: 'campus-premium',
    title: 'Campus Premium',
    detail:
        'Polished placement format with summary, skills, training, and achievements',
    icon: Icons.workspace_premium_rounded,
  ),
  _ResumeTemplateOption(
    id: 'internship-portfolio',
    title: 'Internship Portfolio',
    detail:
        'Strong visual structure for internships, live projects, and certifications',
    icon: Icons.dashboard_customize_rounded,
  ),
  _ResumeTemplateOption(
    id: 'data-analyst-pro',
    title: 'Data Analyst Pro',
    detail: 'Built for Python, SQL, dashboards, reports, and analytics roles',
    icon: Icons.analytics_rounded,
  ),
];

class _ResumeUploadSelection {
  final _ResumeOptionAction action;
  final String fileName;
  final String uploadType;
  final String source;
  final String? link;
  final String? localPath;
  final _ResumeTemplateOption? template;

  const _ResumeUploadSelection({
    required this.action,
    required this.fileName,
    required this.uploadType,
    required this.source,
    this.link,
    this.localPath,
    this.template,
  });
}

Future<_ResumeUploadSelection?> _showResumeUploadOptions(
  BuildContext context, {
  required _PlacementCompany company,
}) async {
  final linkController = TextEditingController();

  try {
    return await showModalBottomSheet<_ResumeUploadSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        var action = _ResumeOptionAction.upload;
        var kind = _ResumeUploadKind.pdf;
        var selectedSource = 'Computer / PC';
        var selectedTemplate = _resumeTemplateOptions.first;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final link = linkController.text.trim();
            final canContinue =
                action != _ResumeOptionAction.upload ||
                kind == _ResumeUploadKind.pdf ||
                link.isNotEmpty;

            Future<void> saveSelection() async {
              if (!canContinue) return;
              if (action == _ResumeOptionAction.downloadResume) {
                Navigator.pop(
                  sheetContext,
                  _ResumeUploadSelection(
                    action: action,
                    fileName: '${company.id}-resume.pdf',
                    uploadType: 'download',
                    source: 'Downloads',
                  ),
                );
                return;
              }
              if (action == _ResumeOptionAction.downloadTemplate) {
                Navigator.pop(
                  sheetContext,
                  _ResumeUploadSelection(
                    action: action,
                    fileName: selectedTemplate.fileName,
                    uploadType: 'template',
                    source: selectedTemplate.title,
                    template: selectedTemplate,
                  ),
                );
                return;
              }

              final isLink = kind == _ResumeUploadKind.link;
              XFile? localFile;
              if (!isLink && selectedSource == 'Computer / PC') {
                localFile = await openFile(
                  acceptedTypeGroups: const [
                    XTypeGroup(
                      label: 'PDF resume',
                      extensions: ['pdf'],
                      mimeTypes: ['application/pdf'],
                    ),
                  ],
                  confirmButtonText: 'Choose Resume',
                );
                if (localFile == null) return;
                if (!sheetContext.mounted) return;
              }
              Navigator.pop(
                sheetContext,
                _ResumeUploadSelection(
                  action: action,
                  fileName:
                      localFile?.name ??
                      (isLink
                          ? '${company.id}-resume-link'
                          : '${company.id}-${selectedSource.toLowerCase().replaceAll(' / ', '-').replaceAll(' ', '-')}-resume.pdf'),
                  uploadType: isLink ? 'link' : 'pdf',
                  source: isLink ? 'Link' : selectedSource,
                  link: isLink ? link : null,
                  localPath: localFile?.path,
                ),
              );
            }

            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: _T.bgElevated,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: _T.separator,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Resume Options', style: _T.title3()),
                      const SizedBox(height: 4),
                      Text(
                        company.name,
                        style: _T.subheadline(color: _T.labelSecondary),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _ResumeOptionTile(
                              icon: Icons.upload_file_rounded,
                              title: 'Upload',
                              subtitle: 'PDF or link',
                              color: company.color,
                              selected: action == _ResumeOptionAction.upload,
                              onTap: () => setSheetState(() {
                                action = _ResumeOptionAction.upload;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ResumeOptionTile(
                              icon: Icons.download_rounded,
                              title: 'Download',
                              subtitle: 'Save PDF',
                              color: company.color,
                              selected:
                                  action == _ResumeOptionAction.downloadResume,
                              onTap: () => setSheetState(() {
                                action = _ResumeOptionAction.downloadResume;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ResumeOptionTile(
                              icon: Icons.dashboard_customize_rounded,
                              title: 'Templates',
                              subtitle: 'Ready formats',
                              color: company.color,
                              selected:
                                  action ==
                                  _ResumeOptionAction.downloadTemplate,
                              onTap: () => setSheetState(() {
                                action = _ResumeOptionAction.downloadTemplate;
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: action == _ResumeOptionAction.downloadResume
                            ? Column(
                                key: const ValueKey('download-options'),
                                children: [
                                  _ResumeSourceRow(
                                    icon: Icons.file_download_done_rounded,
                                    title: 'Download uploaded resume PDF',
                                    color: company.color,
                                    selected: true,
                                    onTap: () {},
                                  ),
                                  const SizedBox(height: 8),
                                  _ResumeSourceRow(
                                    icon: Icons.folder_rounded,
                                    title: 'Save to Downloads folder',
                                    color: company.color,
                                    selected: true,
                                    onTap: () {},
                                  ),
                                ],
                              )
                            : action == _ResumeOptionAction.downloadTemplate
                            ? Column(
                                key: const ValueKey('template-options'),
                                children: _resumeTemplateOptions
                                    .map(
                                      (template) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: _ResumeSourceRow(
                                          icon: template.icon,
                                          title: template.title,
                                          subtitle: template.detail,
                                          color: company.color,
                                          selected:
                                              selectedTemplate.id ==
                                              template.id,
                                          onTap: () => setSheetState(() {
                                            selectedTemplate = template;
                                          }),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              )
                            : kind == _ResumeUploadKind.pdf
                            ? Column(
                                key: const ValueKey('pdf-options'),
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _ResumeOptionTile(
                                          icon: Icons.picture_as_pdf_rounded,
                                          title: 'PDF',
                                          subtitle: 'Choose storage',
                                          color: company.color,
                                          selected:
                                              kind == _ResumeUploadKind.pdf,
                                          onTap: () => setSheetState(() {
                                            kind = _ResumeUploadKind.pdf;
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _ResumeOptionTile(
                                          icon: Icons.link_rounded,
                                          title: 'Link',
                                          subtitle: 'Paste URL',
                                          color: company.color,
                                          selected:
                                              kind == _ResumeUploadKind.link,
                                          onTap: () => setSheetState(() {
                                            kind = _ResumeUploadKind.link;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _ResumeSourceRow(
                                    icon: Icons.cloud_rounded,
                                    title: 'Google Drive',
                                    color: company.color,
                                    selected: selectedSource == 'Google Drive',
                                    onTap: () => setSheetState(() {
                                      selectedSource = 'Google Drive';
                                    }),
                                  ),
                                  const SizedBox(height: 8),
                                  _ResumeSourceRow(
                                    icon: Icons.computer_rounded,
                                    title: 'Computer / PC',
                                    color: company.color,
                                    selected: selectedSource == 'Computer / PC',
                                    onTap: () => setSheetState(() {
                                      selectedSource = 'Computer / PC';
                                    }),
                                  ),
                                  const SizedBox(height: 8),
                                  _ResumeSourceRow(
                                    icon: Icons.folder_shared_rounded,
                                    title: 'OneDrive / Shared Drive',
                                    color: company.color,
                                    selected:
                                        selectedSource ==
                                        'OneDrive / Shared Drive',
                                    onTap: () => setSheetState(() {
                                      selectedSource =
                                          'OneDrive / Shared Drive';
                                    }),
                                  ),
                                ],
                              )
                            : TextField(
                                key: const ValueKey('link-option'),
                                controller: linkController,
                                keyboardType: TextInputType.url,
                                textInputAction: TextInputAction.done,
                                onChanged: (_) => setSheetState(() {}),
                                onSubmitted: (_) => saveSelection(),
                                decoration: InputDecoration(
                                  hintText: 'https://drive.google.com/...',
                                  prefixIcon: Icon(
                                    Icons.link_rounded,
                                    color: company.color,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: _T.separator,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: company.color,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: canContinue ? saveSelection : null,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(switch (action) {
                            _ResumeOptionAction.upload =>
                              kind == _ResumeUploadKind.pdf
                                  ? 'Use $selectedSource'
                                  : 'Upload Link',
                            _ResumeOptionAction.downloadResume =>
                              'Download Resume',
                            _ResumeOptionAction.downloadTemplate =>
                              'Download ${selectedTemplate.title}',
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: company.color,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: _T.separator,
                            disabledForegroundColor: _T.labelTertiary,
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
                ),
              ),
            );
          },
        );
      },
    );
  } finally {
    linkController.dispose();
  }
}

class _ResumeOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ResumeOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color.withValues(alpha: .55) : _T.separator,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(title, style: _T.headline()),
            const SizedBox(height: 3),
            Text(subtitle, style: _T.caption1(color: _T.labelSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ResumeSourceRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ResumeSourceRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : _T.separator),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _T.subheadline(color: _T.labelPrimary)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: _T.caption1(color: _T.labelSecondary),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? color : _T.labelTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

String _resumeActionMessage(
  _ResumeUploadSelection selection,
  bool saved,
  String? downloadedPath,
) {
  if (selection.action == _ResumeOptionAction.downloadResume) {
    return saved
        ? 'Resume downloaded to $downloadedPath'
        : 'Resume download failed. Backend is not reachable.';
  }

  if (selection.action == _ResumeOptionAction.downloadTemplate) {
    return saved
        ? '${selection.source} template downloaded to $downloadedPath'
        : 'Template download failed. Backend is not reachable.';
  }

  return saved
      ? '${selection.source} resume added'
      : '${selection.source} resume saved locally. Backend is not reachable.';
}

class _CompanyCard extends StatefulWidget {
  final _PlacementCompany company;
  final PlacementService service;

  const _CompanyCard({required this.company, required this.service});

  @override
  State<_CompanyCard> createState() => _CompanyCardState();
}

class _CompanyCardState extends State<_CompanyCard> {
  late bool _hasApplied;
  late String _resumeFileName;
  String? _resumeSource;
  String? _resumeLink;
  String? _resumeLocalPath;
  bool _isSaving = false;

  bool get _isOngoing => widget.company.status.toLowerCase() == 'ongoing';
  bool get _hasResume => _resumeFileName.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _hasApplied = widget.company.applied;
    _resumeFileName = widget.company.resumeFile ?? '';
    _resumeSource = widget.company.resumeSource;
    _resumeLink = widget.company.resumeLink;
    _resumeLocalPath = widget.company.resumeLocalPath;
  }

  Future<void> _apply() async {
    setState(() => _isSaving = true);
    final saved = await widget.service.apply(widget.company.id);
    if (!mounted) return;
    setState(() {
      _hasApplied = true;
      _isSaving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Applied for ${widget.company.name}'
              : 'Applied locally. Backend is not reachable.',
        ),
      ),
    );
  }

  Future<void> _cancel() async {
    setState(() => _isSaving = true);
    final saved = await widget.service.cancel(widget.company.id);
    if (!mounted) return;
    setState(() {
      _hasApplied = false;
      _isSaving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Application cancelled for ${widget.company.name}'
              : 'Cancelled locally. Backend is not reachable.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final canApply = _isOngoing && !_hasApplied && !_isSaving;
    final canCancel = _isOngoing && _hasApplied && !_isSaving;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: company.tint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.apartment_rounded,
                  color: company.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name, style: _T.headline()),
                    const SizedBox(height: 3),
                    Text(company.date, style: _T.caption1()),
                  ],
                ),
              ),
              _StatusChip(label: company.status, color: company.color),
              const SizedBox(width: 6),
              _ArrowButton(
                color: company.color,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _CompanyInstructionPage(
                      company: company,
                      service: widget.service,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoLine(icon: Icons.payments_rounded, text: company.package),
          const SizedBox(height: 8),
          _InfoLine(icon: Icons.badge_rounded, text: company.roles.join(' / ')),
          const SizedBox(height: 12),
          Text('Job Description', style: _T.caption1(color: _T.labelSecondary)),
          const SizedBox(height: 4),
          Text(company.jobDescription, style: _T.subheadline()),
          const SizedBox(height: 12),
          Text(
            'Interview Rounds',
            style: _T.caption1(color: _T.labelSecondary),
          ),
          const SizedBox(height: 8),
          ...List.generate(
            company.rounds.length,
            (index) =>
                _RoundRow(number: index + 1, text: company.rounds[index]),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canApply ? _apply : null,
                  icon: Icon(
                    _hasApplied ? Icons.check_rounded : Icons.send_rounded,
                  ),
                  label: Text(_hasApplied ? 'Applied' : 'Apply'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: company.color,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _T.separator,
                    disabledForegroundColor: _T.labelTertiary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canCancel ? _cancel : null,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _T.red,
                    disabledForegroundColor: _T.labelTertiary,
                    side: BorderSide(
                      color: canCancel
                          ? _T.red.withValues(alpha: .45)
                          : _T.separator,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_hasResume) ...[
            _UploadedResumeCard(
              color: company.color,
              fileName: _resumeFileName,
              source: _resumeSource,
              link: _resumeLink,
              localPath: _resumeLocalPath,
              isSaving: _isSaving,
              onDelete: _deleteResume,
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _uploadResume,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(_hasResume ? 'Change Resume' : 'Upload Resume'),
              style: OutlinedButton.styleFrom(
                foregroundColor: company.color,
                side: BorderSide(color: company.color.withValues(alpha: .35)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadResume() async {
    final selection = await _showResumeUploadOptions(
      context,
      company: widget.company,
    );
    if (selection == null) return;
    if (!mounted) return;

    setState(() => _isSaving = true);
    String? downloadedPath;
    bool saved = false;
    if (selection.action == _ResumeOptionAction.downloadResume) {
      downloadedPath = await widget.service.downloadCompanyResume(
        widget.company.id,
        _hasResume ? _resumeFileName : '${widget.company.id}-resume.pdf',
      );
      saved = downloadedPath != null;
    } else if (selection.action == _ResumeOptionAction.downloadTemplate) {
      downloadedPath = await widget.service.downloadResumeTemplate(
        selection.template!.id,
        selection.fileName,
      );
      saved = downloadedPath != null;
    } else {
      saved = await widget.service.uploadResume(
        widget.company.id,
        selection.fileName,
        uploadType: selection.uploadType,
        source: selection.source,
        link: selection.link,
        localPath: selection.localPath,
      );
      _resumeFileName = selection.fileName;
      _resumeSource = selection.source;
      _resumeLink = selection.link;
      _resumeLocalPath = selection.localPath;
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_resumeActionMessage(selection, saved, downloadedPath)),
      ),
    );
  }

  Future<void> _deleteResume() async {
    final confirmed = await _confirmDeleteResume(context);
    if (confirmed != true) return;
    if (!mounted) return;

    setState(() => _isSaving = true);
    final deleted = await widget.service.deleteResume(widget.company.id);
    if (!mounted) return;
    setState(() {
      if (deleted) {
        _resumeFileName = '';
        _resumeSource = null;
        _resumeLink = null;
        _resumeLocalPath = null;
      }
      _isSaving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Uploaded resume deleted'
              : 'Resume delete failed. Backend is not reachable.',
        ),
      ),
    );
  }
}

class _UploadedResumeCard extends StatelessWidget {
  final Color color;
  final String fileName;
  final String? source;
  final String? link;
  final String? localPath;
  final bool isSaving;
  final VoidCallback onDelete;

  const _UploadedResumeCard({
    required this.color,
    required this.fileName,
    required this.source,
    required this.link,
    required this.localPath,
    required this.isSaving,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final detail = link?.isNotEmpty == true
        ? link!
        : localPath?.isNotEmpty == true
        ? localPath!
        : source ?? 'Uploaded resume';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(Icons.description_rounded, color: color, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resume uploaded',
                  style: _T.subheadline(color: _T.labelPrimary),
                ),
                const SizedBox(height: 2),
                Text(fileName, style: _T.caption1(color: _T.labelSecondary)),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _T.caption1(color: _T.labelTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: isSaving ? null : onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            color: _T.red,
            tooltip: 'Delete uploaded resume',
          ),
        ],
      ),
    );
  }
}

Future<bool?> _confirmDeleteResume(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete resume?'),
      content: const Text(
        'This removes the uploaded resume from this company. You can upload the correct resume again.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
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
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: _T.labelTertiary, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: _T.subheadline(color: _T.labelSecondary)),
        ),
      ],
    );
  }
}

class _RoundRow extends StatelessWidget {
  final int number;
  final String text;

  const _RoundRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: _T.blue.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$number',
                style: GoogleFonts.inter(
                  color: _T.blue,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: _T.subheadline())),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<_GuideStep> steps;
  final Color accent;
  final Color tint;
  final VoidCallback? onOpen;

  const _GuideCard({
    required this.icon,
    required this.title,
    required this.steps,
    required this.accent,
    required this.tint,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: _T.headline())),
              _ArrowButton(color: accent, onTap: onOpen),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(
            steps.length,
            (index) => _GuideStepTile(
              number: index + 1,
              step: steps[index],
              accent: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadedInterviewResourcesCard extends StatelessWidget {
  final List<_GuideStep> steps;
  final List<Map<String, dynamic>> syllabusFiles;
  final Color accent;
  final Color tint;

  const _UploadedInterviewResourcesCard({
    required this.steps,
    required this.syllabusFiles,
    required this.accent,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final resourceSteps = steps
        .where((step) => step.hasVideo || step.hasPdf)
        .toList();
    final pdfFiles = syllabusFiles
        .where((file) => (file['file_name']?.toString() ?? '').isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.tintCard(tint),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.folder_copy_rounded, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Uploaded videos and PDFs', style: _T.headline()),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...resourceSteps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: _T.subheadline(color: _T.labelPrimary),
                  ),
                  const SizedBox(height: 7),
                  if (step.hasVideo)
                    _GuideAttachmentPill(
                      icon: Icons.video_library_rounded,
                      label: step.videoTitle?.trim().isNotEmpty == true
                          ? step.videoTitle!.trim()
                          : 'Watch video',
                      detail: '',
                      color: accent,
                      onTap: () => _openPlacementResource(
                        context,
                        step.videoUrl ?? '',
                        missingMessage: 'Video path is not available.',
                      ),
                      onDownload: () => _downloadPlacementResource(
                        context,
                        step.videoUrl ?? '',
                        fileName: step.videoTitle,
                        missingMessage: 'Video path is not available.',
                      ),
                    ),
                  if (step.hasPdf) ...[
                    if (step.hasVideo) const SizedBox(height: 6),
                    _GuideAttachmentPill(
                      icon: Icons.picture_as_pdf_rounded,
                      label: step.pdfTitle?.trim().isNotEmpty == true
                          ? step.pdfTitle!.trim()
                          : 'Syllabus PDF',
                      detail: (step.pdfFileName?.trim().isNotEmpty == true)
                          ? step.pdfFileName!.trim()
                          : step.pdfUrl ?? '',
                      color: _T.red,
                      onTap: () => _openPlacementResource(
                        context,
                        step.pdfUrl ?? '',
                        fileName: step.pdfFileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                      onDownload: () => _downloadPlacementResource(
                        context,
                        step.pdfUrl ?? '',
                        fileName: step.pdfFileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ...pdfFiles.map(
            (file) {
              final title = file['title']?.toString() ?? 'Interview syllabus';
              final fileName =
                  file['file_name']?.toString() ?? 'interview-syllabus.pdf';
              final url = _syllabusResourceUrl(file);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _T.subheadline(color: _T.labelPrimary),
                    ),
                    const SizedBox(height: 7),
                    _GuideAttachmentPill(
                      icon: Icons.picture_as_pdf_rounded,
                      label: title,
                      detail: fileName,
                      color: _T.red,
                      onTap: () => _openPlacementResource(
                        context,
                        url,
                        fileName: fileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                      onDownload: () => _downloadPlacementResource(
                        context,
                        url,
                        fileName: fileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _syllabusResourceUrl(Map<String, dynamic> file) {
    final url = file['url']?.toString().trim() ?? '';
    if (url.isNotEmpty) return url;

    final fileName = file['file_name']?.toString().trim() ?? '';
    if (fileName.isEmpty) return '';

    return '${ApiService.studentBaseUrl}/placement/resources/pdf/${Uri.encodeComponent(fileName)}';
  }
}

class _GuideStepTile extends StatelessWidget {
  final int number;
  final _GuideStep step;
  final Color accent;

  const _GuideStepTile({
    required this.number,
    required this.step,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$number',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: _T.subheadline(color: _T.labelPrimary)),
                const SizedBox(height: 2),
                Text(step.detail, style: _T.caption1()),
                if (step.hasVideo || step.hasPdf) ...[
                  const SizedBox(height: 8),
                  if (step.hasVideo)
                    _GuideAttachmentPill(
                      icon: Icons.video_library_rounded,
                      label: step.videoTitle?.trim().isNotEmpty == true
                          ? step.videoTitle!.trim()
                          : 'Watch video',
                      detail: '',
                      color: accent,
                      onTap: () => _openPlacementResource(
                        context,
                        step.videoUrl ?? '',
                        missingMessage: 'Video path is not available.',
                      ),
                      onDownload: () => _downloadPlacementResource(
                        context,
                        step.videoUrl ?? '',
                        fileName: step.videoTitle,
                        missingMessage: 'Video path is not available.',
                      ),
                    ),
                  if (step.hasPdf) ...[
                    if (step.hasVideo) const SizedBox(height: 6),
                    _GuideAttachmentPill(
                      icon: Icons.picture_as_pdf_rounded,
                      label: step.pdfTitle?.trim().isNotEmpty == true
                          ? step.pdfTitle!.trim()
                          : 'Syllabus PDF',
                      detail: (step.pdfFileName?.trim().isNotEmpty == true)
                          ? step.pdfFileName!.trim()
                          : step.pdfUrl ?? '',
                      color: _T.red,
                      onTap: () => _openPlacementResource(
                        context,
                        step.pdfUrl ?? '',
                        fileName: step.pdfFileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                      onDownload: () => _downloadPlacementResource(
                        context,
                        step.pdfUrl ?? '',
                        fileName: step.pdfFileName,
                        missingMessage: 'PDF file is not available.',
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideAttachmentPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String detail;
  final Color color;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;

  const _GuideAttachmentPill({
    required this.icon,
    required this.label,
    required this.detail,
    required this.color,
    this.onTap,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _T.caption1(color: _T.labelPrimary)),
                  if (detail.trim().isNotEmpty)
                    Text(
                      detail,
                      style: _T.caption2(color: _T.labelSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'View',
                onPressed: onTap,
                icon: Icon(Icons.visibility_rounded, color: color, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
            if (onDownload != null) ...[
              const SizedBox(width: 2),
              IconButton(
                tooltip: 'Download',
                onPressed: onDownload,
                icon: Icon(Icons.download_rounded, color: color, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AiInterviewPracticeCard extends StatelessWidget {
  final PlacementService service;

  const _AiInterviewPracticeCard({required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _T.tintPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.psychology_alt_rounded,
              color: _T.purple,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Interview Questions & Quizzes', style: _T.headline()),
                const SizedBox(height: 3),
                Text(
                  'Generate practice questions and MCQ quizzes by round.',
                  style: _T.caption1(color: _T.labelSecondary),
                ),
              ],
            ),
          ),
          _ArrowButton(
            color: _T.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _AiInterviewPracticePage(service: service),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiInterviewPracticePage extends StatefulWidget {
  final PlacementService service;

  const _AiInterviewPracticePage({required this.service});

  @override
  State<_AiInterviewPracticePage> createState() =>
      _AiInterviewPracticePageState();
}

class _AiInterviewPracticePageState extends State<_AiInterviewPracticePage> {
  final TextEditingController _topicController = TextEditingController(
    text: 'Flutter projects and REST APIs',
  );
  String _round = 'Technical';
  String _difficulty = 'Medium';
  _PracticeMode _mode = _PracticeMode.mockTest;
  bool _loadingQuestions = false;
  bool _loadingQuiz = false;
  bool _submittingMock = false;
  List<String> _questions = const [];
  List<Map<String, dynamic>> _quiz = const [];
  Map<int, String> _answers = const {};
  Map<String, dynamic>? _mockResult;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generateQuestions() async {
    setState(() => _loadingQuestions = true);
    final questions = await widget.service.generateInterviewQuestions(
      round: _round,
      topic: _topicController.text,
      difficulty: _difficulty,
    );
    if (!mounted) return;
    setState(() {
      _questions = questions.isEmpty
          ? _fallbackQuestions(_round, _topicController.text)
          : questions;
      _quiz = const [];
      _answers = const {};
      _mockResult = null;
      _loadingQuestions = false;
    });
  }

  Future<void> _generateQuiz() async {
    setState(() => _loadingQuiz = true);
    final quiz = await widget.service.generateQuiz(
      round: _round,
      topic: _topicController.text,
      difficulty: _difficulty,
    );
    if (!mounted) return;
    setState(() {
      _quiz = quiz.isEmpty ? _fallbackQuiz(_round, _topicController.text) : quiz;
      _questions = const [];
      _answers = const {};
      _mockResult = null;
      _loadingQuiz = false;
    });
  }

  Future<void> _submitMockTest() async {
    if (_quiz.isEmpty) return;
    if (_answers.length < _quiz.length) {
      _placementSnack(context, 'Please answer all MCQs before submitting.');
      return;
    }

    setState(() => _submittingMock = true);
    final result = await widget.service.submitMockTest(
      round: _round,
      topic: _topicController.text,
      difficulty: _difficulty,
      quiz: _quiz,
      answers: _answers,
    );
    if (!mounted) return;
    setState(() {
      _mockResult =
          result ?? _localMockResult(_round, _topicController.text, _quiz, _answers);
      _submittingMock = false;
    });
    _placementSnack(context, 'Mock test submitted. Parent report updated.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _InstructionTopBar(
              title: 'AI Interview Practice',
              icon: Icons.psychology_alt_rounded,
              accent: _T.purple,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: _T.widgetCard,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Practice setup', style: _T.headline()),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _ModeCard(
                                title: 'Mock Test',
                                subtitle: 'MCQs with AI correction',
                                icon: Icons.fact_check_rounded,
                                color: _T.orange,
                                selected: _mode == _PracticeMode.mockTest,
                                onTap: () => setState(() {
                                  _mode = _PracticeMode.mockTest;
                                  _questions = const [];
                                }),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ModeCard(
                                title: 'Practice Questions',
                                subtitle: 'Question paper only',
                                icon: Icons.article_rounded,
                                color: _T.blue,
                                selected: _mode == _PracticeMode.questions,
                                onTap: () => setState(() {
                                  _mode = _PracticeMode.questions;
                                  _quiz = const [];
                                  _answers = const {};
                                  _mockResult = null;
                                }),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _topicController,
                          decoration: InputDecoration(
                            labelText: 'Topic, skill, resume project, or role',
                            filled: true,
                            fillColor: _T.bgElevated,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: _T.separator),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ChoiceChips(
                          label: 'Round',
                          values: const ['Aptitude', 'Coding', 'Technical', 'HR'],
                          selected: _round,
                          color: _T.blue,
                          onChanged: (value) => setState(() => _round = value),
                        ),
                        const SizedBox(height: 10),
                        _ChoiceChips(
                          label: 'Level',
                          values: const ['Easy', 'Medium', 'Advanced'],
                          selected: _difficulty,
                          color: _T.purple,
                          onChanged: (value) =>
                              setState(() => _difficulty = value),
                        ),
                        const SizedBox(height: 14),
                        _PracticeButton(
                          label: _mode == _PracticeMode.mockTest
                              ? (_loadingQuiz ? 'Generating...' : 'Generate Mock Test')
                              : (_loadingQuestions
                                  ? 'Generating...'
                                  : 'Generate Practice Questions'),
                          icon: _mode == _PracticeMode.mockTest
                              ? Icons.quiz_rounded
                              : Icons.question_answer_rounded,
                          color: _mode == _PracticeMode.mockTest ? _T.orange : _T.blue,
                          onTap: _mode == _PracticeMode.mockTest
                              ? (_loadingQuiz ? null : _generateQuiz)
                              : (_loadingQuestions ? null : _generateQuestions),
                        ),
                      ],
                    ),
                  ),
                  if (_questions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _AiQuestionsResultCard(questions: _questions),
                  ],
                  if (_quiz.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _AiQuizResultCard(
                      quiz: _quiz,
                      selectedAnswers: _answers,
                      result: _mockResult,
                      onAnswer: (index, answer) => setState(() {
                        _answers = {..._answers, index: answer};
                        _mockResult = null;
                      }),
                      onSubmit: _submittingMock ? null : _submitMockTest,
                      submitting: _submittingMock,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static List<String> _fallbackQuestions(String round, String topic) {
    final cleanTopic = topic.trim().isEmpty ? 'your selected topic' : topic.trim();
    switch (_roundKey(round)) {
      case 'aptitude':
        return const [
          'Solve: A value increases by 20% and then decreases by 10%. Find the net change.',
          'A train crosses a pole in 18 seconds at 60 km/h. Find the train length.',
          'If 6 workers finish a task in 12 days, how many days will 9 workers take?',
          'Find the next number: 3, 7, 15, 31, 63, ?',
          'A product costs 800 and is sold for 1000. Find the profit percentage.',
          'Two numbers are in the ratio 3:5 and their sum is 96. Find both numbers.',
        ];
      case 'coding':
        return const [
          'Write logic to reverse a string without using built-in reverse functions.',
          'Write a program to find the second largest number in an array.',
          'Explain how to remove duplicates from a list while keeping order.',
          'Write pseudocode to count vowels and consonants in a string.',
          'Write logic to check whether a number is prime.',
          'Given an array, explain how to find pairs with a target sum.',
        ];
      case 'hr':
        return const [
          'Tell me about yourself.',
          'Why should we hire you?',
          'What are your strengths and weaknesses?',
          'Describe a time you handled pressure or a deadline.',
          'Tell me about a project you are proud of.',
          'Where do you see yourself in the next 2 years?',
        ];
      default:
        return [
          'Explain the core concept of $cleanTopic and where you used it.',
          'What are the common errors in $cleanTopic, and how do you debug them?',
          'Explain a real project architecture where $cleanTopic is used.',
          'What best practices should be followed when working with $cleanTopic?',
          'How do you test or validate work done using $cleanTopic?',
          'What performance or reliability issue can happen in $cleanTopic?',
        ];
    }
  }

  static List<Map<String, dynamic>> _fallbackQuiz(String round, String topic) {
    final cleanTopic = topic.trim().isEmpty ? 'the topic' : topic.trim();
    switch (_roundKey(round)) {
      case 'aptitude':
        return const [
          {
            'question': 'What is 15% of 240?',
            'options': ['36', '32', '40', '30'],
            'answer': '36',
          },
          {
            'question': 'If 8 workers complete work in 15 days, how many days will 12 workers take?',
            'options': ['10 days', '12 days', '18 days', '20 days'],
            'answer': '10 days',
          },
          {
            'question': 'Find the next number: 2, 6, 12, 20, 30, ?',
            'options': ['42', '40', '36', '44'],
            'answer': '42',
          },
        ];
      case 'coding':
        return const [
          {
            'question': 'What is the time complexity of a single loop over n items?',
            'options': ['O(n)', 'O(1)', 'O(n^2)', 'O(log n)'],
            'answer': 'O(n)',
          },
          {
            'question': 'Which condition is needed in recursion?',
            'options': ['Base case', 'Infinite loop', 'Random variable', 'Print only'],
            'answer': 'Base case',
          },
          {
            'question': 'Which data structure follows FIFO?',
            'options': ['Queue', 'Stack', 'Tree', 'Graph'],
            'answer': 'Queue',
          },
        ];
      case 'hr':
        return const [
          {
            'question': "What is the best way to answer 'Tell me about yourself'?",
            'options': ['Brief education, skills, project, and role fit', 'Only your name', 'Unrelated story', 'Ask to skip'],
            'answer': 'Brief education, skills, project, and role fit',
          },
          {
            'question': 'How should you answer a weakness question?',
            'options': ['Mention a real weakness and improvement action', 'Say no weakness', 'Blame others', 'Avoid the question'],
            'answer': 'Mention a real weakness and improvement action',
          },
          {
            'question': 'Which tone is best in HR round?',
            'options': ['Confident and respectful', 'Careless', 'Aggressive', 'Silent'],
            'answer': 'Confident and respectful',
          },
        ];
      default:
        return [
          {
            'question': 'What is the best explanation of $cleanTopic in a technical interview?',
            'options': ['Concept, use case, project example, and result', 'Only definition', 'Unrelated story', 'No example'],
            'answer': 'Concept, use case, project example, and result',
          },
          {
            'question': 'What should you do when $cleanTopic fails in a project?',
            'options': ['Check logs, inputs, configuration, and reproduce the issue', 'Guess randomly', 'Delete the feature', 'Ignore the error'],
            'answer': 'Check logs, inputs, configuration, and reproduce the issue',
          },
          {
            'question': 'Which detail makes a $cleanTopic answer stronger?',
            'options': ['A real project scenario', 'Only copied theory', 'Very long intro', 'No result'],
            'answer': 'A real project scenario',
          },
        ];
    }
  }

  static String _roundKey(String round) {
    final value = round.toLowerCase();
    if (value.contains('apt')) return 'aptitude';
    if (value.contains('cod')) return 'coding';
    if (value.contains('hr')) return 'hr';
    return 'technical';
  }

  static Map<String, dynamic> _localMockResult(
    String round,
    String topic,
    List<Map<String, dynamic>> quiz,
    Map<int, String> answers,
  ) {
    var correct = 0;
    final details = <Map<String, dynamic>>[];
    for (var index = 0; index < quiz.length; index += 1) {
      final answer = answers[index] ?? '';
      final correctAnswer = quiz[index]['answer']?.toString() ?? '';
      final isCorrect = answer == correctAnswer;
      if (isCorrect) correct += 1;
      details.add({
        'question': quiz[index]['question']?.toString() ?? 'Question',
        'selected': answer,
        'answer': correctAnswer,
        'is_correct': isCorrect,
      });
    }
    final score = quiz.isEmpty ? 0 : ((correct / quiz.length) * 100).round();
    return {
      'success': false,
      'score': score,
      'correct': correct,
      'total': quiz.length,
      'feedback': _mockFeedback(score, round, topic),
      'details': details,
    };
  }

  static String _mockFeedback(int score, String round, String topic) {
    if (score >= 80) {
      return 'Strong $round preparation. Keep revising $topic with timed practice.';
    }
    if (score >= 50) {
      return 'Moderate $round preparation. Review incorrect answers and retry $topic.';
    }
    return 'Needs more $round practice. Start with basics of $topic and take one more mock test.';
  }
}

enum _PracticeMode { mockTest, questions }

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : _T.bgElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : _T.separator),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(title, style: _T.subheadline(color: _T.labelPrimary)),
            const SizedBox(height: 3),
            Text(subtitle, style: _T.caption2(color: _T.labelSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChips extends StatelessWidget {
  final String label;
  final List<String> values;
  final String selected;
  final Color color;
  final ValueChanged<String> onChanged;

  const _ChoiceChips({
    required this.label,
    required this.values,
    required this.selected,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _T.caption1(color: _T.labelSecondary)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: values.map((value) {
            final isSelected = value == selected;
            return ChoiceChip(
              label: Text(value),
              selected: isSelected,
              selectedColor: color.withValues(alpha: .18),
              backgroundColor: _T.bgElevated,
              side: BorderSide(
                color: isSelected ? color : _T.separator,
              ),
              labelStyle: _T.caption1(
                color: isSelected ? color : _T.labelSecondary,
              ),
              onSelected: (_) => onChanged(value),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PracticeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _PracticeButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _AiQuestionsResultCard extends StatelessWidget {
  final List<String> questions;

  const _AiQuestionsResultCard({required this.questions});

  @override
  Widget build(BuildContext context) {
    return _ResultCard(
      title: 'Generated interview questions',
      icon: Icons.question_answer_rounded,
      color: _T.blue,
      children: List.generate(
        questions.length,
        (index) => _NumberedText(number: index + 1, text: questions[index]),
      ),
    );
  }
}

class _AiQuizResultCard extends StatelessWidget {
  final List<Map<String, dynamic>> quiz;
  final Map<int, String> selectedAnswers;
  final Map<String, dynamic>? result;
  final void Function(int index, String answer) onAnswer;
  final VoidCallback? onSubmit;
  final bool submitting;

  const _AiQuizResultCard({
    required this.quiz,
    required this.selectedAnswers,
    required this.result,
    required this.onAnswer,
    required this.onSubmit,
    required this.submitting,
  });

  @override
  Widget build(BuildContext context) {
    return _ResultCard(
      title: 'Mock test',
      icon: Icons.quiz_rounded,
      color: _T.orange,
      children: [
        ...List.generate(quiz.length, (index) {
          final item = quiz[index];
          final selected = selectedAnswers[index];
          final showResult = result != null;
          final correctAnswer = item['answer']?.toString() ?? '';
          final options = item['options'] is List
              ? (item['options'] as List)
                    .map((option) => option.toString())
                    .toList()
              : const <String>[];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${index + 1}. ${item['question']?.toString() ?? 'Question'}',
                  style: _T.subheadline(color: _T.labelPrimary),
                ),
                const SizedBox(height: 8),
                ...options.map((option) {
                  final isSelected = selected == option;
                  final isCorrect = showResult && option == correctAnswer;
                  final isWrong =
                      showResult && isSelected && option != correctAnswer;
                  final color = isCorrect
                      ? _T.green
                      : isWrong
                          ? _T.red
                          : isSelected
                              ? _T.orange
                              : _T.separator;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: InkWell(
                      onTap: showResult ? null : () => onAnswer(index, option),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: color),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: color == _T.separator
                                  ? _T.labelTertiary
                                  : color,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                option,
                                style: _T.caption1(color: _T.labelPrimary),
                              ),
                            ),
                            if (isCorrect)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: _T.green,
                                size: 18,
                              )
                            else if (isWrong)
                              const Icon(
                                Icons.cancel_rounded,
                                color: _T.red,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (showResult)
                  Text(
                    selected == correctAnswer
                        ? 'Correct'
                        : 'Incorrect. Correct answer: $correctAnswer',
                    style: _T.caption1(
                      color: selected == correctAnswer ? _T.green : _T.red,
                    ),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 4),
        _PracticeButton(
          label: submitting
              ? 'Submitting...'
              : result == null
                  ? 'Submit Mock Test'
                  : 'Submitted',
          icon: Icons.done_all_rounded,
          color: _T.green,
          onTap: result == null && !submitting ? onSubmit : null,
        ),
        if (result != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _T.tintGreen,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _T.green.withValues(alpha: .24)),
            ),
            child: Row(
              children: [
                const Icon(Icons.insights_rounded, color: _T.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Score ${result!['score'] ?? 0}% (${result!['correct'] ?? 0}/${result!['total'] ?? quiz.length}) - ${result!['feedback'] ?? 'Result saved for parent report.'}',
                    style: _T.caption1(color: _T.labelPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  const _ResultCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: _T.headline())),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _NumberedText extends StatelessWidget {
  final int number;
  final String text;

  const _NumberedText({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$number. ', style: _T.subheadline(color: _T.blue)),
          Expanded(child: Text(text, style: _T.subheadline())),
        ],
      ),
    );
  }
}

class _InterviewRoundsCard extends StatelessWidget {
  final List<_GuideStep> steps;
  final VoidCallback? onOpen;

  const _InterviewRoundsCard({required this.steps, this.onOpen});

  @override
  Widget build(BuildContext context) {
    return _GuideCard(
      icon: Icons.route_rounded,
      title: 'Interview Details',
      steps: steps,
      accent: _T.orange,
      tint: _T.tintOrange,
      onOpen: onOpen,
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final Color color;
  final VoidCallback? onTap;

  const _ArrowButton({required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.arrow_forward_ios_rounded, color: color, size: 16),
      ),
    );
  }
}

class _PlacementInstructionPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_GuideStep> steps;
  final Color accent;
  final Color tint;
  final String videoTitle;
  final String videoNote;

  const _PlacementInstructionPage({
    required this.title,
    required this.icon,
    required this.steps,
    required this.accent,
    required this.tint,
    required this.videoTitle,
    required this.videoNote,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _InstructionTopBar(title: title, icon: icon, accent: accent),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _AdminVideoInstructionCard(
                    title: videoTitle,
                    note: videoNote,
                    accent: accent,
                    tint: tint,
                  ),
                  const SizedBox(height: 14),
                  _GuideCard(
                    icon: icon,
                    title: 'Instructions',
                    steps: steps,
                    accent: accent,
                    tint: tint,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompanyInstructionPage extends StatefulWidget {
  final _PlacementCompany company;
  final PlacementService service;

  const _CompanyInstructionPage({required this.company, required this.service});

  @override
  State<_CompanyInstructionPage> createState() =>
      _CompanyInstructionPageState();
}

class _CompanyInstructionPageState extends State<_CompanyInstructionPage> {
  late bool _hasApplied;
  late String _resumeFileName;
  String? _resumeSource;
  String? _resumeLink;
  String? _resumeLocalPath;
  bool _isSaving = false;
  bool get _hasResume => _resumeFileName.isNotEmpty;

  bool get _canApply =>
      widget.company.status.toLowerCase() == 'ongoing' &&
      !_hasApplied &&
      !_isSaving;
  bool get _canCancel =>
      widget.company.status.toLowerCase() == 'ongoing' &&
      _hasApplied &&
      !_isSaving;

  @override
  void initState() {
    super.initState();
    _hasApplied = widget.company.applied;
    _resumeFileName = widget.company.resumeFile ?? '';
    _resumeSource = widget.company.resumeSource;
    _resumeLink = widget.company.resumeLink;
    _resumeLocalPath = widget.company.resumeLocalPath;
  }

  Future<void> _apply() async {
    setState(() => _isSaving = true);
    final saved = await widget.service.apply(widget.company.id);
    if (!mounted) return;
    setState(() {
      _hasApplied = true;
      _isSaving = false;
    });
    _showSnack(
      saved
          ? 'Applied for ${widget.company.name}'
          : 'Applied locally. Backend is not reachable.',
    );
  }

  Future<void> _cancel() async {
    setState(() => _isSaving = true);
    final saved = await widget.service.cancel(widget.company.id);
    if (!mounted) return;
    setState(() {
      _hasApplied = false;
      _isSaving = false;
    });
    _showSnack(
      saved
          ? 'Application cancelled for ${widget.company.name}'
          : 'Cancelled locally. Backend is not reachable.',
    );
  }

  Future<void> _uploadResume() async {
    final selection = await _showResumeUploadOptions(
      context,
      company: widget.company,
    );
    if (selection == null) return;
    if (!mounted) return;

    setState(() => _isSaving = true);
    String? downloadedPath;
    bool saved = false;
    if (selection.action == _ResumeOptionAction.downloadResume) {
      downloadedPath = await widget.service.downloadCompanyResume(
        widget.company.id,
        _hasResume ? _resumeFileName : '${widget.company.id}-resume.pdf',
      );
      saved = downloadedPath != null;
    } else if (selection.action == _ResumeOptionAction.downloadTemplate) {
      downloadedPath = await widget.service.downloadResumeTemplate(
        selection.template!.id,
        selection.fileName,
      );
      saved = downloadedPath != null;
    } else {
      saved = await widget.service.uploadResume(
        widget.company.id,
        selection.fileName,
        uploadType: selection.uploadType,
        source: selection.source,
        link: selection.link,
        localPath: selection.localPath,
      );
      _resumeFileName = selection.fileName;
      _resumeSource = selection.source;
      _resumeLink = selection.link;
      _resumeLocalPath = selection.localPath;
    }
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showSnack(_resumeActionMessage(selection, saved, downloadedPath));
  }

  Future<void> _deleteResume() async {
    final confirmed = await _confirmDeleteResume(context);
    if (confirmed != true) return;
    if (!mounted) return;

    setState(() => _isSaving = true);
    final deleted = await widget.service.deleteResume(widget.company.id);
    if (!mounted) return;
    setState(() {
      if (deleted) {
        _resumeFileName = '';
        _resumeSource = null;
        _resumeLink = null;
        _resumeLocalPath = null;
      }
      _isSaving = false;
    });
    _showSnack(
      deleted
          ? 'Uploaded resume deleted'
          : 'Resume delete failed. Backend is not reachable.',
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final steps = [
      _GuideStep(
        title: 'Read company details',
        detail: '${company.name} is hiring for ${company.roles.join(' / ')}.',
      ),
      _GuideStep(
        title: 'Check package and date',
        detail: '${company.package}. ${company.date}.',
      ),
      _GuideStep(title: 'Prepare rounds', detail: company.rounds.join(', ')),
      const _GuideStep(
        title: 'Upload resume',
        detail: 'Upload the latest resume before applying for this company.',
      ),
      const _GuideStep(
        title: 'Apply or cancel',
        detail:
            'Use Apply when ready. Use Cancel if you no longer want this company.',
      ),
    ];

    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _InstructionTopBar(
              title: company.name,
              icon: Icons.apartment_rounded,
              accent: company.color,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _AdminVideoInstructionCard(
                    title: 'Company instruction video',
                    note:
                        'Review the uploaded company video, drive rules, and application instructions.',
                    accent: company.color,
                    tint: company.tint,
                  ),
                  const SizedBox(height: 14),
                  _GuideCard(
                    icon: Icons.assignment_turned_in_rounded,
                    title: 'Company Instructions',
                    steps: steps,
                    accent: company.color,
                    tint: company.tint,
                  ),
                  const SizedBox(height: 14),
                  _CompanyActionPanel(
                    color: company.color,
                    hasApplied: _hasApplied,
                    isSaving: _isSaving,
                    canApply: _canApply,
                    canCancel: _canCancel,
                    resumeFileName: _resumeFileName,
                    resumeSource: _resumeSource,
                    resumeLink: _resumeLink,
                    resumeLocalPath: _resumeLocalPath,
                    onApply: _apply,
                    onCancel: _cancel,
                    onUploadResume: _uploadResume,
                    onDeleteResume: _deleteResume,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompanyActionPanel extends StatelessWidget {
  final Color color;
  final bool hasApplied;
  final bool isSaving;
  final bool canApply;
  final bool canCancel;
  final String resumeFileName;
  final String? resumeSource;
  final String? resumeLink;
  final String? resumeLocalPath;
  final VoidCallback onApply;
  final VoidCallback onCancel;
  final VoidCallback onUploadResume;
  final VoidCallback onDeleteResume;

  const _CompanyActionPanel({
    required this.color,
    required this.hasApplied,
    required this.isSaving,
    required this.canApply,
    required this.canCancel,
    required this.resumeFileName,
    required this.resumeSource,
    required this.resumeLink,
    required this.resumeLocalPath,
    required this.onApply,
    required this.onCancel,
    required this.onUploadResume,
    required this.onDeleteResume,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canApply ? onApply : null,
                  icon: Icon(
                    hasApplied ? Icons.check_rounded : Icons.send_rounded,
                  ),
                  label: Text(hasApplied ? 'Applied' : 'Apply'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _T.separator,
                    disabledForegroundColor: _T.labelTertiary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canCancel ? onCancel : null,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _T.red,
                    disabledForegroundColor: _T.labelTertiary,
                    side: BorderSide(
                      color: canCancel
                          ? _T.red.withValues(alpha: .45)
                          : _T.separator,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (resumeFileName.isNotEmpty) ...[
            _UploadedResumeCard(
              color: color,
              fileName: resumeFileName,
              source: resumeSource,
              link: resumeLink,
              localPath: resumeLocalPath,
              isSaving: isSaving,
              onDelete: onDeleteResume,
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSaving ? null : onUploadResume,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(
                resumeFileName.isNotEmpty ? 'Change Resume' : 'Upload Resume',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color.withValues(alpha: .35)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiResumeBuilderCard extends StatelessWidget {
  final PlacementService service;
  final VoidCallback onOpenInstructions;

  const _AiResumeBuilderCard({
    required this.service,
    required this.onOpenInstructions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _T.tintPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: _T.purple,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Use AI To Build Resume', style: _T.headline()),
                const SizedBox(height: 2),
                Text(
                  'Students enter details and AI prepares a resume draft.',
                  style: _T.caption1(),
                ),
              ],
            ),
          ),
          _ArrowButton(
            color: _T.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _AiResumeBuilderPage(
                  service: service,
                  onOpenInstructions: onOpenInstructions,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiResumeBuilderPage extends StatefulWidget {
  final PlacementService service;
  final VoidCallback onOpenInstructions;

  const _AiResumeBuilderPage({
    required this.service,
    required this.onOpenInstructions,
  });

  @override
  State<_AiResumeBuilderPage> createState() => _AiResumeBuilderPageState();
}

class _AiResumeBuilderPageState extends State<_AiResumeBuilderPage> {
  final _name = TextEditingController();
  final _targetRole = TextEditingController();
  final _skills = TextEditingController();
  final _projects = TextEditingController();
  final _education = TextEditingController();
  final _certifications = TextEditingController();
  String _resume = '';
  Map<String, String> _lastDetails = const {};
  bool _isBuilding = false;
  bool _isDownloading = false;

  @override
  void dispose() {
    _name.dispose();
    _targetRole.dispose();
    _skills.dispose();
    _projects.dispose();
    _education.dispose();
    _certifications.dispose();
    super.dispose();
  }

  Future<void> _buildResume() async {
    setState(() => _isBuilding = true);
    final details = _currentDetails();
    final serverResume = await widget.service.buildResumeWithAi(details);
    if (!mounted) return;
    setState(() {
      _resume = serverResume ?? _localResume(details);
      _lastDetails = details;
      _isBuilding = false;
    });
  }

  Map<String, String> _currentDetails() {
    return {
      'name': _name.text.trim(),
      'target_role': _targetRole.text.trim(),
      'skills': _skills.text.trim(),
      'projects': _projects.text.trim(),
      'education': _education.text.trim(),
      'certifications': _certifications.text.trim(),
    };
  }

  Future<void> _downloadResumePdf() async {
    final details = _lastDetails.isEmpty ? _currentDetails() : _lastDetails;
    setState(() => _isDownloading = true);
    final path = await widget.service.downloadAiResume(details);
    if (!mounted) return;
    setState(() => _isDownloading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          path == null
              ? 'Resume PDF download failed. Backend is not reachable.'
              : 'Resume PDF downloaded to $path',
        ),
      ),
    );
  }

  Future<void> _showDownloadOptions() async {
    final option = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: _T.bgElevated,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _T.separator,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Download Resume', style: _T.title3()),
              const SizedBox(height: 4),
              Text(
                'Save the generated resume as a PDF on local disk.',
                style: _T.subheadline(color: _T.labelSecondary),
              ),
              const SizedBox(height: 14),
              _ResumeSourceRow(
                icon: Icons.picture_as_pdf_rounded,
                title: 'PDF File',
                subtitle: 'Downloads folder',
                color: _T.purple,
                selected: true,
                onTap: () => Navigator.pop(sheetContext, 'pdf'),
              ),
              const SizedBox(height: 8),
              _ResumeSourceRow(
                icon: Icons.folder_rounded,
                title: 'Save to Local Disk',
                subtitle: 'Automatically saved in Downloads',
                color: _T.purple,
                selected: true,
                onTap: () => Navigator.pop(sheetContext, 'pdf'),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(sheetContext, 'pdf'),
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Download PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _T.purple,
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
        ),
      ),
    );
    if (option == 'pdf') {
      await _downloadResumePdf();
    }
  }

  String _localResume(Map<String, String> details) {
    final name = details['name']!.isEmpty ? 'Student Name' : details['name']!;
    final role = details['target_role']!.isEmpty
        ? 'Software Developer Trainee'
        : details['target_role']!;
    final skills = details['skills']!.isEmpty
        ? 'Flutter, Python, SQL, REST APIs, Git'
        : details['skills']!;
    final projects = details['projects']!.isEmpty
        ? 'Academic ERP app, API connected dashboard, responsive mobile screens'
        : details['projects']!;
    final education = details['education']!.isEmpty
        ? 'Course / Degree, Institute Name'
        : details['education']!;
    final certifications = details['certifications']!.isEmpty
        ? 'Relevant certifications and workshops'
        : details['certifications']!;

    return '$name\n'
        '$role\n\n'
        'Professional Summary\n'
        'Motivated $role with hands-on practice in $skills. Strong interest in building reliable applications, learning quickly, and contributing to team delivery.\n\n'
        'Skills\n'
        '$skills\n\n'
        'Projects\n'
        '$projects\n\n'
        'Education\n'
        '$education\n\n'
        'Certifications\n'
        '$certifications';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _InstructionTopBar(
              title: 'AI Resume Builder',
              icon: Icons.auto_awesome_rounded,
              accent: _T.purple,
              trailing: _ArrowButton(
                color: _T.purple,
                onTap: widget.onOpenInstructions,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _AdminVideoInstructionCard(
                    title: 'AI resume builder video',
                    note:
                        'Follow the uploaded guide before entering your resume details.',
                    accent: _T.purple,
                    tint: _T.tintPurple,
                  ),
                  const SizedBox(height: 14),
                  _ResumeInputField(controller: _name, label: 'Full Name'),
                  _ResumeInputField(
                    controller: _targetRole,
                    label: 'Target Role',
                  ),
                  _ResumeInputField(controller: _skills, label: 'Skills'),
                  _ResumeInputField(
                    controller: _projects,
                    label: 'Projects',
                    maxLines: 3,
                  ),
                  _ResumeInputField(controller: _education, label: 'Education'),
                  _ResumeInputField(
                    controller: _certifications,
                    label: 'Certifications',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 6),
                  ElevatedButton.icon(
                    onPressed: _isBuilding ? null : _buildResume,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      _isBuilding
                          ? 'Building Resume...'
                          : 'Build Resume With AI',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _T.purple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_resume.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isDownloading ? null : _showDownloadOptions,
                        icon: Icon(
                          _isDownloading
                              ? Icons.hourglass_top_rounded
                              : Icons.download_rounded,
                        ),
                        label: Text(
                          _isDownloading
                              ? 'Downloading PDF...'
                              : 'Download Resume PDF',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _T.blue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _T.separator,
                          disabledForegroundColor: _T.labelTertiary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _T.widgetCard,
                      child: SelectableText(
                        _resume,
                        style: _T.subheadline(color: _T.labelPrimary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumeInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int maxLines;

  const _ResumeInputField({
    required this.controller,
    required this.label,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: _T.bgElevated,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _T.separator),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _T.separator),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _T.purple),
          ),
        ),
      ),
    );
  }
}

class _InstructionTopBar extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final Widget? trailing;

  const _InstructionTopBar({
    required this.title,
    required this.icon,
    required this.accent,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: _T.bg,
      child: Row(
        children: [
          _StudentBackButton(onTap: () => Navigator.maybePop(context)),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: _T.title3())),
          ?trailing,
        ],
      ),
    );
  }
}

class _AdminVideoInstructionCard extends StatelessWidget {
  final String title;
  final String note;
  final Color accent;
  final Color tint;

  const _AdminVideoInstructionCard({
    required this.title,
    required this.note,
    required this.accent,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.tintCard(tint),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.video_library_rounded, color: accent, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _T.headline()),
                const SizedBox(height: 3),
                Text(note, style: _T.caption1(color: _T.labelSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
