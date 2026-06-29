part of 'student_screen.dart';

class RoboticsSimulationsPage extends StatefulWidget {
  final VoidCallback? onBack;

  const RoboticsSimulationsPage({super.key, this.onBack});

  @override
  State<RoboticsSimulationsPage> createState() =>
      _RoboticsSimulationsPageState();
}

class _RoboticsSimulationsPageState extends State<RoboticsSimulationsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _simulationController;
  final RoboticsService _roboticsService = RoboticsService();

  int _tabIndex = 0;
  bool _sensorSimulation = true;
  bool _iotMonitoring = true;
  bool _esp32Connected = false;
  double _motorSpeed = 58;
  double _distance = 34;
  double _battery = 76;
  bool _isLoading = true;

  List<_RoboticsStat> _labStats = _defaultLabStats;
  List<_RoboticsFeature> _assetTracking = _defaultAssetTracking;
  List<_RoboticsFeature> _reportsBooking = _defaultReportsBooking;
  List<_RoboticsFeature> _courseBuilder = _defaultCourseBuilder;
  List<_ProgressItem> _progressItems = _defaultProgressItems;
  List<_RoboticsFeature> _aiFeatures = _defaultAiFeatures;
  List<_RoboticsFeature> _roboticsFeatures = _defaultRoboticsFeatures;

  static const _tabs = ['Lab', 'Course', 'AI', 'Sim'];
  static const _defaultLabStats = [
    _RoboticsStat('18', 'Kits', Icons.inventory_2_rounded, _T.blue),
    _RoboticsStat('42', 'Assets', Icons.qr_code_rounded, _T.green),
    _RoboticsStat('3', 'Damage', Icons.report_problem_rounded, _T.red),
    _RoboticsStat('26', 'Spares', Icons.settings_rounded, _T.orange),
  ];
  static const _defaultAssetTracking = [
    _RoboticsFeature('Robotics kit inventory', '18 kits available'),
    _RoboticsFeature('QR tracking', 'Scan kit QR to open asset history'),
    _RoboticsFeature('IoT asset monitoring', 'Temperature and battery online'),
  ];
  static const _defaultReportsBooking = [
    _RoboticsFeature('Equipment booking', 'Book slots for lab sessions'),
    _RoboticsFeature('Damage reports', 'Submit issue with photo and notes'),
    _RoboticsFeature('Spare parts management', 'Motors, wheels, sensors, wires'),
  ];
  static const _defaultCourseBuilder = [
    _RoboticsFeature('Video lessons', 'Line follower robot: 12 min'),
    _RoboticsFeature('PDFs', 'Circuit basics and pin mapping guide'),
    _RoboticsFeature('Quizzes', 'Sensor calibration quiz ready'),
    _RoboticsFeature('Assignments', 'Upload robot path test evidence'),
    _RoboticsFeature('Coding exercises', 'Arduino loop and PWM practice'),
    _RoboticsFeature('Robotics simulation', 'Virtual lab task attached'),
    _RoboticsFeature('Live classes', 'Today 6:00 PM'),
    _RoboticsFeature('Recorded classes', '8 replays available'),
  ];
  static const _defaultProgressItems = [
    _ProgressItem('Video lessons', .72),
    _ProgressItem('Quizzes', .48),
    _ProgressItem('Assignments', .66),
    _ProgressItem('Coding exercises', .38),
  ];
  static const _defaultAiFeatures = [
    _RoboticsFeature('AI tutor assistant', 'Ask robotics doubts anytime'),
    _RoboticsFeature('Personalized learning path', 'Next: ultrasonic sensor'),
    _RoboticsFeature('AI doubt clarification', 'Explain circuit errors'),
    _RoboticsFeature('AI-generated quizzes', '5 questions after each lesson'),
    _RoboticsFeature('AI coding evaluator', 'Checks Arduino and Python code'),
    _RoboticsFeature('AI speech evaluation', 'Practice project explanation'),
    _RoboticsFeature('Adaptive difficulty', 'Auto adjusts challenge level'),
  ];
  static const _defaultRoboticsFeatures = [
    _RoboticsFeature('Hardware mapping', 'Arduino UNO, ESP32, motor driver'),
    _RoboticsFeature('Sensor simulation', 'IR, ultrasonic, light, temperature'),
    _RoboticsFeature('Arduino/ESP32 integration', 'USB or Wi-Fi connection'),
    _RoboticsFeature('Virtual robotics lab', 'Run robot behavior safely'),
    _RoboticsFeature('Circuit simulation', 'Validate wiring before hardware'),
  ];

  @override
  void initState() {
    super.initState();
    _simulationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _loadRobotics();
  }

  @override
  void dispose() {
    _simulationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _RoboticsTopBar(onBack: widget.onBack),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                const _RoboticsHeroCard(),
                if (_isLoading) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(
                    minHeight: 3,
                    color: _T.green,
                    backgroundColor: _T.separator,
                  ),
                ],
                const SizedBox(height: 14),
                _RoboticsSegmentedTabs(
                  tabs: _tabs,
                  selectedIndex: _tabIndex,
                  onChanged: (index) => setState(() => _tabIndex = index),
                ),
                const SizedBox(height: 14),
                if (_tabIndex == 0) ..._labManagement(),
                if (_tabIndex == 1) ..._courseManagement(),
                if (_tabIndex == 2) ..._aiLearning(),
                if (_tabIndex == 3) ..._roboticsSimulation(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadRobotics() async {
    final data = await _roboticsService.getRobotics();
    if (!mounted || data == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final simulation = data['simulation'] as Map<String, dynamic>? ?? {};
    setState(() {
      _labStats = _parseStats(data['lab_stats'], _defaultLabStats);
      _assetTracking =
          _parseFeatures(data['asset_tracking'], _defaultAssetTracking);
      _reportsBooking =
          _parseFeatures(data['reports_booking'], _defaultReportsBooking);
      _courseBuilder =
          _parseFeatures(data['course_builder'], _defaultCourseBuilder);
      _progressItems = _parseProgress(data['progress'], _defaultProgressItems);
      _aiFeatures = _parseFeatures(data['ai_features'], _defaultAiFeatures);
      _roboticsFeatures =
          _parseFeatures(data['robotics_features'], _defaultRoboticsFeatures);
      _motorSpeed = _asDouble(simulation['motor_speed'], _motorSpeed);
      _distance = _asDouble(simulation['distance'], _distance);
      _battery = _asDouble(simulation['battery'], _battery);
      _sensorSimulation =
          simulation['sensor_simulation'] as bool? ?? _sensorSimulation;
      _iotMonitoring = simulation['iot_monitoring'] as bool? ?? _iotMonitoring;
      _esp32Connected =
          simulation['esp32_connected'] as bool? ?? _esp32Connected;
      _isLoading = false;
    });
  }

  void _syncSimulation() {
    _roboticsService.updateSimulation(
      motorSpeed: _motorSpeed,
      distance: _distance,
      battery: _battery,
      sensorSimulation: _sensorSimulation,
      iotMonitoring: _iotMonitoring,
      esp32Connected: _esp32Connected,
    );
  }

  void _updateMotorSpeed(double value) {
    setState(() => _motorSpeed = value);
    _syncSimulation();
  }

  void _updateSensorSimulation(bool value) {
    setState(() => _sensorSimulation = value);
    _syncSimulation();
  }

  void _updateIotMonitoring(bool value) {
    setState(() => _iotMonitoring = value);
    _syncSimulation();
  }

  void _updateEsp32Connected(bool value) {
    setState(() => _esp32Connected = value);
    _syncSimulation();
  }

  static double _asDouble(dynamic value, double fallback) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static List<_RoboticsStat> _parseStats(
    dynamic value,
    List<_RoboticsStat> fallback,
  ) {
    if (value is! List) return fallback;
    final stats = value
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => _RoboticsStat(
            item['value']?.toString() ?? '0',
            item['label']?.toString() ?? '',
            _roboticsIcon(item['icon']?.toString()),
            _roboticsColor(item['color']?.toString()),
          ),
        )
        .toList();
    return stats.isEmpty ? fallback : stats;
  }

  static List<_RoboticsFeature> _parseFeatures(
    dynamic value,
    List<_RoboticsFeature> fallback,
  ) {
    if (value is! List) return fallback;
    final features = value
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => _RoboticsFeature(
            item['title']?.toString() ?? 'Feature',
            item['detail']?.toString() ?? '',
          ),
        )
        .toList();
    return features.isEmpty ? fallback : features;
  }

  static List<_ProgressItem> _parseProgress(
    dynamic value,
    List<_ProgressItem> fallback,
  ) {
    if (value is! List) return fallback;
    final progress = value
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => _ProgressItem(
            item['label']?.toString() ?? 'Progress',
            _asDouble(item['value'], 0).clamp(0, 1).toDouble(),
          ),
        )
        .toList();
    return progress.isEmpty ? fallback : progress;
  }

  List<Widget> _labManagement() {
    return [
      const _RoboticsSectionTitle('Inventory & Lab Management'),
      const SizedBox(height: 10),
      _RoboticsStatsGrid(items: _labStats),
      const SizedBox(height: 14),
      _FeaturePanel(
        title: 'Asset Tracking',
        icon: Icons.track_changes_rounded,
        color: _T.blue,
        children: _featureRows(_assetTracking),
      ),
      const SizedBox(height: 14),
      _FeaturePanel(
        title: 'Reports & Booking',
        icon: Icons.event_available_rounded,
        color: _T.orange,
        children: _featureRows(_reportsBooking),
      ),
    ];
  }

  List<Widget> _courseManagement() {
    return [
      const _RoboticsSectionTitle('Course & LMS Management'),
      const SizedBox(height: 10),
      _FeaturePanel(
        title: 'Course Builder',
        icon: Icons.video_library_rounded,
        color: _T.green,
        children: _featureRows(_courseBuilder),
      ),
      const SizedBox(height: 14),
      _CourseProgressCard(items: _progressItems),
    ];
  }

  List<Widget> _aiLearning() {
    return [
      const _RoboticsSectionTitle('AI Learning Features'),
      const SizedBox(height: 10),
      _FeaturePanel(
        title: 'AI Study Assistant',
        icon: Icons.auto_awesome_rounded,
        color: _T.purple,
        children: _featureRows(_aiFeatures),
      ),
      const SizedBox(height: 14),
      const _AiPromptCard(),
    ];
  }

  List<Widget> _roboticsSimulation() {
    return [
      const _RoboticsSectionTitle('Robotics Simulation'),
      const SizedBox(height: 10),
      _VirtualLabCard(
        animation: _simulationController,
        motorSpeed: _motorSpeed,
        distance: _distance,
        battery: _battery,
        sensorSimulation: _sensorSimulation,
        iotMonitoring: _iotMonitoring,
        esp32Connected: _esp32Connected,
        onMotorChanged: _updateMotorSpeed,
        onSensorChanged: _updateSensorSimulation,
        onIotChanged: _updateIotMonitoring,
        onEspChanged: _updateEsp32Connected,
      ),
      const SizedBox(height: 14),
      _FeaturePanel(
        title: 'Robotics Features',
        icon: Icons.build_rounded,
        color: _T.blueDeep,
        children: _featureRows(_roboticsFeatures),
      ),
    ];
  }

  static List<Widget> _featureRows(List<_RoboticsFeature> features) {
    return features
        .map((feature) => _FeatureRow(feature.title, feature.detail))
        .toList();
  }
}

class _RoboticsTopBar extends StatelessWidget {
  final VoidCallback? onBack;

  const _RoboticsTopBar({this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: _T.bg,
      child: Row(
        children: [
          _StudentBackButton(onTap: onBack ?? () => Navigator.maybePop(context)),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _T.green,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.memory_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Robotics Simulations', style: _T.title3()),
                Text('Virtual lab, LMS, AI tutor, inventory',
                    style: _T.caption1()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoboticsHeroCard extends StatelessWidget {
  const _RoboticsHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _T.blueDeep,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _T.blueDeep.withValues(alpha: .24),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Virtual Robotics Lab',
                    style: _T.title3(color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  'Build lessons, simulate circuits, map hardware, monitor assets, and practice with AI support.',
                  style: _T.subheadline(color: Colors.white.withValues(alpha: .82)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoboticsSegmentedTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _RoboticsSegmentedTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _T.separator.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? _T.bgElevated : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: _T.caption1(
                    color: selected ? _T.blueDeep : _T.labelTertiary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _RoboticsSectionTitle extends StatelessWidget {
  final String title;

  const _RoboticsSectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title, style: _T.headline());
  }
}

class _RoboticsStat {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _RoboticsStat(this.value, this.label, this.icon, this.color);
}

class _RoboticsFeature {
  final String title;
  final String detail;

  const _RoboticsFeature(this.title, this.detail);
}

class _ProgressItem {
  final String label;
  final double value;

  const _ProgressItem(this.label, this.value);
}

IconData _roboticsIcon(String? value) {
  switch (value) {
    case 'qr':
      return Icons.qr_code_rounded;
    case 'warning':
      return Icons.report_problem_rounded;
    case 'settings':
      return Icons.settings_rounded;
    case 'inventory':
    default:
      return Icons.inventory_2_rounded;
  }
}

Color _roboticsColor(String? value) {
  switch (value) {
    case 'green':
      return _T.green;
    case 'red':
      return _T.red;
    case 'orange':
      return _T.orange;
    case 'purple':
      return _T.purple;
    case 'blue':
    default:
      return _T.blue;
  }
}

class _RoboticsStatsGrid extends StatelessWidget {
  final List<_RoboticsStat> items;

  const _RoboticsStatsGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.75,
      children: items.map((item) => _RoboticsStatCard(item: item)).toList(),
    );
  }
}

class _RoboticsStatCard extends StatelessWidget {
  final _RoboticsStat item;

  const _RoboticsStatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _T.tintCard(item.color.withValues(alpha: .11)),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(item.icon, color: item.color, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.value, style: _T.title3(color: item.color)),
                Text(item.label, style: _T.caption1()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePanel extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  const _FeaturePanel({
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
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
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

class _FeatureRow extends StatelessWidget {
  final String title;
  final String detail;

  const _FeatureRow(this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: _T.green, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _T.subheadline(color: _T.labelPrimary)),
                const SizedBox(height: 2),
                Text(detail, style: _T.caption1()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseProgressCard extends StatelessWidget {
  final List<_ProgressItem> items;

  const _CourseProgressCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.widgetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Robotics LMS Progress', style: _T.headline()),
          const SizedBox(height: 12),
          ...items.map(
            (item) => _ProgressLine(label: item.label, value: item.value),
          ),
        ],
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  final String label;
  final double value;

  const _ProgressLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: _T.caption1())),
              Text('${(value * 100).round()}%', style: _T.caption1(color: _T.blue)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: value,
              backgroundColor: _T.separator,
              valueColor: const AlwaysStoppedAnimation<Color>(_T.blue),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiPromptCard extends StatelessWidget {
  const _AiPromptCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _T.tintCard(_T.tintPurple),
      child: Row(
        children: [
          const Icon(Icons.psychology_rounded, color: _T.purple, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ask: Why is my ultrasonic sensor reading 0 cm?',
              style: _T.subheadline(color: _T.labelPrimary),
            ),
          ),
          Text('Ask AI', style: _T.caption1(color: _T.purple)),
        ],
      ),
    );
  }
}

class _VirtualLabCard extends StatelessWidget {
  final Animation<double> animation;
  final double motorSpeed;
  final double distance;
  final double battery;
  final bool sensorSimulation;
  final bool iotMonitoring;
  final bool esp32Connected;
  final ValueChanged<double> onMotorChanged;
  final ValueChanged<bool> onSensorChanged;
  final ValueChanged<bool> onIotChanged;
  final ValueChanged<bool> onEspChanged;

  const _VirtualLabCard({
    required this.animation,
    required this.motorSpeed,
    required this.distance,
    required this.battery,
    required this.sensorSimulation,
    required this.iotMonitoring,
    required this.esp32Connected,
    required this.onMotorChanged,
    required this.onSensorChanged,
    required this.onIotChanged,
    required this.onEspChanged,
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
              Text('Virtual Robotics Lab', style: _T.headline()),
              const Spacer(),
              _StatusPill(
                label: esp32Connected ? 'ESP32 Online' : 'Arduino Ready',
                color: esp32Connected ? _T.green : _T.orange,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: const Color(0xFF111A1F),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedBuilder(
                      animation: animation,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _CircuitPainter(
                            progress: animation.value,
                            motorSpeed: motorSpeed,
                            sensorSimulation: sensorSimulation,
                            iotMonitoring: iotMonitoring,
                            esp32Connected: esp32Connected,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: Text(
                    'Distance ${distance.round()} cm  |  Battery ${battery.round()}%',
                    style: _T.caption1(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _ToggleLine(
            title: 'Sensor simulation',
            value: sensorSimulation,
            onChanged: onSensorChanged,
          ),
          _ToggleLine(
            title: 'IoT asset monitoring',
            value: iotMonitoring,
            onChanged: onIotChanged,
          ),
          _ToggleLine(
            title: 'Arduino/ESP32 integration',
            value: esp32Connected,
            onChanged: onEspChanged,
          ),
          const SizedBox(height: 8),
          Text('Motor speed', style: _T.caption1(color: _T.labelSecondary)),
          Slider(
            value: motorSpeed,
            min: 0,
            max: 100,
            activeColor: _T.green,
            inactiveColor: _T.separator,
            onChanged: onMotorChanged,
          ),
        ],
      ),
    );
  }
}

class _ToggleLine extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleLine({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title, style: _T.subheadline(color: _T.labelPrimary)),
      value: value,
      activeThumbColor: _T.green,
      onChanged: onChanged,
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: _T.caption1(color: color)),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  final double progress;
  final double motorSpeed;
  final bool sensorSimulation;
  final bool iotMonitoring;
  final bool esp32Connected;

  const _CircuitPainter({
    required this.progress,
    required this.motorSpeed,
    required this.sensorSimulation,
    required this.iotMonitoring,
    required this.esp32Connected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final wirePaint = Paint()
      ..color = Colors.white.withValues(alpha: .32)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final glowPaint = Paint()
      ..color = _T.green.withValues(alpha: .16)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final boardPaint = Paint()..color = esp32Connected ? _T.green : _T.blueDeep;
    final bodyPaint = Paint()..color = _T.orange;
    final wheelPaint = Paint()..color = Colors.white.withValues(alpha: .9);
    final sensorPaint = Paint()..color = sensorSimulation ? _T.blue : _T.red;
    final iotPaint =
        Paint()..color = iotMonitoring ? _T.purple : _T.labelTertiary;
    final pulsePaint = Paint()
      ..color = sensorSimulation ? _T.yellow : _T.red
      ..style = PaintingStyle.fill;

    final board = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .12, size.height * .28, 74, 48),
      const Radius.circular(10),
    );
    canvas.drawRRect(board, boardPaint);
    canvas.drawCircle(Offset(size.width * .17, size.height * .42), 3,
        Paint()..color = Colors.white70);
    canvas.drawCircle(Offset(size.width * .24, size.height * .42), 3,
        Paint()..color = Colors.white70);

    final robotCenter = Offset(size.width * .72, size.height * .48);
    final robotBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: robotCenter, width: 68, height: 46),
      const Radius.circular(14),
    );
    canvas.drawRRect(robotBody, bodyPaint);
    canvas.drawCircle(robotCenter.translate(-22, 26), 13, wheelPaint);
    canvas.drawCircle(robotCenter.translate(22, 26), 13, wheelPaint);
    _drawWheelSpokes(canvas, robotCenter.translate(-22, 26), 9);
    _drawWheelSpokes(canvas, robotCenter.translate(22, 26), 9);
    canvas.drawCircle(robotCenter.translate(-15, -6), 4,
        Paint()..color = Colors.white);
    canvas.drawCircle(robotCenter.translate(15, -6), 4,
        Paint()..color = Colors.white);

    final sensorRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .38, size.height * .22, 46, 34),
      const Radius.circular(9),
    );
    canvas.drawRRect(sensorRect, sensorPaint);
    if (sensorSimulation) {
      final beamProgress = .45 + (progress < .5 ? progress : 1 - progress) * .44;
      final beamPaint = Paint()
        ..color = _T.blue.withValues(alpha: .22)
        ..style = PaintingStyle.fill;
      final sensorStart = Offset(size.width * .48, size.height * .34);
      final sensorEnd = Offset(size.width * beamProgress, size.height * .62);
      final beam = Path()
        ..moveTo(sensorStart.dx, sensorStart.dy)
        ..lineTo(sensorEnd.dx - 20, sensorEnd.dy)
        ..lineTo(sensorEnd.dx + 20, sensorEnd.dy)
        ..close();
      canvas.drawPath(beam, beamPaint);
    }

    final iotCenter = Offset(size.width * .52, size.height * .75);
    canvas.drawCircle(iotCenter, 17, iotPaint);
    if (iotMonitoring) {
      _drawSignalWaves(canvas, iotCenter);
    }

    final sensorPath = Path()
      ..moveTo(size.width * .28, size.height * .42)
      ..lineTo(size.width * .38, size.height * .39);
    final robotPath = Path()
      ..moveTo(size.width * .49, size.height * .39)
      ..lineTo(size.width * .64, size.height * .45);
    final iotPath = Path()
      ..moveTo(size.width * .26, size.height * .58)
      ..lineTo(size.width * .47, size.height * .75);

    for (final path in [sensorPath, robotPath, iotPath]) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, wirePaint);
      _drawTravelingPulse(canvas, path, pulsePaint);
    }

    final speedBars = (motorSpeed / 20).ceil().clamp(1, 5);
    for (var i = 0; i < speedBars; i++) {
      final barPaint = Paint()
        ..color = _T.green.withValues(alpha: .35 + i * .1)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final x = robotCenter.dx + 44 + i * 8;
      canvas.drawLine(
        Offset(x, robotCenter.dy - 12 + i * 2),
        Offset(x + 12, robotCenter.dy - 12 + i * 2),
        barPaint,
      );
    }
  }

  void _drawTravelingPulse(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      final distance = metric.length * progress;
      final tangent = metric.getTangentForOffset(distance);
      if (tangent == null) return;
      canvas.drawCircle(tangent.position, 4, paint);
    }
  }

  void _drawWheelSpokes(Canvas canvas, Offset center, double radius) {
    final spokePaint = Paint()
      ..color = _T.blueDeep.withValues(alpha: .72)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final turn = progress * (2.2 + motorSpeed / 22) * 6.28318;
    for (var i = 0; i < 3; i++) {
      final angle = turn + i * 2.09439;
      canvas.drawLine(
        center,
        center + Offset.fromDirection(angle, radius),
        spokePaint,
      );
    }
  }

  void _drawSignalWaves(Canvas canvas, Offset center) {
    final wavePaint = Paint()
      ..color = _T.purple.withValues(alpha: .35)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final wave = 10 + progress * 14;
    canvas.drawArc(
      Rect.fromCircle(center: center.translate(0, -2), radius: wave),
      -2.55,
      1.92,
      false,
      wavePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center.translate(0, -2), radius: wave + 12),
      -2.55,
      1.92,
      false,
      wavePaint..color = _T.purple.withValues(alpha: .22),
    );
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.motorSpeed != motorSpeed ||
        oldDelegate.sensorSimulation != sensorSimulation ||
        oldDelegate.iotMonitoring != iotMonitoring ||
        oldDelegate.esp32Connected != esp32Connected;
  }
}
