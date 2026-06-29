import 'package:flutter/material.dart';

import '../parent_theme.dart';

class ParentProgressPage extends StatefulWidget {
  const ParentProgressPage({super.key});

  @override
  State<ParentProgressPage> createState() => _ParentProgressPageState();
}

class _ParentProgressPageState extends State<ParentProgressPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchTerm = '';

  final List<_ProgressItem> _progressItems = const [
    _ProgressItem(
      label: 'Courses completed',
      value: '82%',
      color: ParentTheme.green,
    ),
    _ProgressItem(
      label: 'Assignment score',
      value: '75%',
      color: ParentTheme.blue,
    ),
    _ProgressItem(
      label: 'Attendance trend',
      value: '92%',
      color: ParentTheme.orange,
    ),
    _ProgressItem(
      label: 'Exam readiness',
      value: '68%',
      color: ParentTheme.purple,
    ),
    _ProgressItem(
      label: 'Practical work',
      value: '87%',
      color: ParentTheme.greenDark,
    ),
  ];

  List<_ProgressItem> get _filteredItems {
    if (_searchTerm.isEmpty) return _progressItems;
    final query = _searchTerm.toLowerCase();
    return _progressItems
        .where((item) => item.label.toLowerCase().contains(query))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ParentTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            ParentTopBar(
              title: 'Progress Reports',
              subtitle: 'Academic performance',
              onBack: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                decoration: ParentTheme.cardDecoration(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: ParentTheme.labelTertiary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search progress',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: (value) =>
                            setState(() => _searchTerm = value),
                      ),
                    ),
                    if (_searchTerm.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchTerm = '');
                        },
                        child: const Icon(
                          Icons.close_rounded,
                          color: ParentTheme.labelTertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: ParentTheme.cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Learning Summary', style: ParentTheme.title()),
                        const SizedBox(height: 12),
                        ..._filteredItems.map(
                          (item) => _ProgressRow(
                            label: item.label,
                            value: item.value,
                            color: item.color,
                          ),
                        ),
                        if (_filteredItems.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              'No matching progress items found.',
                              style: ParentTheme.body(
                                color: ParentTheme.labelTertiary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const ParentInfoCard(
                    icon: Icons.description_rounded,
                    title: 'Academic Reports',
                    subtitle: 'No published reports yet',
                    color: ParentTheme.purple,
                    tint: ParentTheme.tintPurple,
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

class _ProgressItem {
  final String label;
  final String value;
  final Color color;

  const _ProgressItem({
    required this.label,
    required this.value,
    required this.color,
  });
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ProgressRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
              Text(value, style: ParentTheme.body(color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: 0.75,
              minHeight: 7,
              backgroundColor: color.withValues(alpha: .12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}
