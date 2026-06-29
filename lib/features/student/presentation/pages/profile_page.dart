// features/student/presentation/pages/profile_page.dart

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../services/interview_syllabus_service.dart';
import '../../../../services/push_notification_service.dart';

const _green = Color(0xFF58CC02);
const _greenDark = Color(0xFF45A700);
const _orange = Color(0xFFFF9600);
const _blue = Color(0xFF1CB0F6);
const _blueDark = Color(0xFF0081C8);
const _blueDeep = Color(0xFF2B70C9);
const _red = Color(0xFFFF4B4B);
const _redDark = Color(0xFFCB3E3E);
const _purple = Color(0xFFCE82FF);
const _purpleDark = Color(0xFFB800FF);
const _yellow = Color(0xFFFFD900);

const _bg = Color(0xFFFDF6EC);
const _cardCream = Color(0xFFFFFAF4);
const _border = Color(0xFFE5E5EA);
const _textDark = Color(0xFF1C1C1E);
const _textGrey = Color(0xFF8E8E93);
const _textLight = Color(0xFFC7C7CC);

const _tintGreen = Color(0xFFEEFBDD);
const _tintBlue = Color(0xFFE3F5FE);
const _tintOrange = Color(0xFFFFF3E0);
const _tintRed = Color(0xFFFFECEC);
const _tintPurple = Color(0xFFF8EDFF);
const _tintYellow = Color(0xFFFFFBE0);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _syllabusService = InterviewSyllabusService();
  StreamSubscription<RemoteMessage>? _pushSubscription;
  Timer? _notificationTimer;
  List<Map<String, dynamic>> _syllabusFiles = const [];
  bool _loadingSyllabus = true;
  _ProfileNotification? _activeNotification;

  @override
  void initState() {
    super.initState();
    _loadSyllabus();
    _pushSubscription = PushNotificationService.foregroundMessages.listen(
      _showProfileNotification,
    );
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    _pushSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadSyllabus() async {
    final files = await _syllabusService.getStudentSyllabus();
    if (!mounted) return;
    setState(() {
      _syllabusFiles = files;
      _loadingSyllabus = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _ProfileCard(),
                        const SizedBox(height: 16),
                        const _AchievementsRow(),
                        const SizedBox(height: 20),
                        const _SectionLabel(title: 'Internship profile'),
                        const SizedBox(height: 12),
                        const _InternshipProfileCard(),
                        const SizedBox(height: 20),
                        const _SectionLabel(
                          title: 'Interview preparation syllabus',
                        ),
                        const SizedBox(height: 12),
                        _InterviewSyllabusCard(
                          files: _syllabusFiles,
                          loading: _loadingSyllabus,
                          onRefresh: _loadSyllabus,
                        ),
                        const SizedBox(height: 20),
                        const _SectionLabel(title: 'Personal information'),
                        const SizedBox(height: 12),
                        const _InfoCard(
                          icon: Icons.email_rounded,
                          iconBg: _tintBlue,
                          iconColor: _blueDeep,
                          title: 'Email',
                          value: 'arjun@gmail.com',
                        ),
                        const SizedBox(height: 10),
                        const _InfoCard(
                          icon: Icons.phone_rounded,
                          iconBg: _tintGreen,
                          iconColor: _greenDark,
                          title: 'Phone',
                          value: '+91 9876543210',
                        ),
                        const SizedBox(height: 10),
                        const _InfoCard(
                          icon: Icons.location_on_rounded,
                          iconBg: _tintRed,
                          iconColor: _redDark,
                          title: 'Location',
                          value: 'Tamil Nadu, India',
                        ),
                        const SizedBox(height: 10),
                        const _InfoCard(
                          icon: Icons.school_rounded,
                          iconBg: _tintPurple,
                          iconColor: _purpleDark,
                          title: 'Institution',
                          value: 'ScholarHub Institute',
                        ),
                        const SizedBox(height: 20),
                        const _StudentPushNotificationsCard(),
                        const SizedBox(height: 20),
                        const _SectionLabel(title: 'Settings'),
                        const SizedBox(height: 12),
                        const _SettingTile(
                          icon: Icons.notifications_active_rounded,
                          iconBg: _tintOrange,
                          iconColor: _orange,
                          title: 'Notifications',
                          subtitle: 'Manage alerts & reminders',
                        ),
                        const SizedBox(height: 10),
                        const _SettingTile(
                          icon: Icons.lock_rounded,
                          iconBg: _tintBlue,
                          iconColor: _blueDeep,
                          title: 'Privacy & Security',
                          subtitle: 'Password, 2FA, data',
                        ),
                        const SizedBox(height: 10),
                        const _SettingTile(
                          icon: Icons.palette_rounded,
                          iconBg: _tintPurple,
                          iconColor: _purple,
                          title: 'Appearance',
                          subtitle: 'Theme, font size',
                        ),
                        const SizedBox(height: 10),
                        const _SettingTile(
                          icon: Icons.help_rounded,
                          iconBg: _tintGreen,
                          iconColor: _greenDark,
                          title: 'Help & Support',
                          subtitle: 'FAQs, contact us',
                        ),
                        const SizedBox(height: 24),
                        const _LogoutButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            _ProfileNotificationBanner(
              notification: _activeNotification,
              onClose: _dismissProfileNotification,
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileNotification(RemoteMessage message) {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    _notificationTimer?.cancel();
    setState(() {
      _activeNotification = _ProfileNotification(
        title: title?.toString() ?? 'New notification',
        body: body?.toString() ?? '',
      );
    });
    _notificationTimer = Timer(
      const Duration(seconds: 5),
      _dismissProfileNotification,
    );
  }

  void _dismissProfileNotification() {
    if (!mounted || _activeNotification == null) return;
    _notificationTimer?.cancel();
    setState(() => _activeNotification = null);
  }
}

class _ProfileNotification {
  final String title;
  final String body;

  const _ProfileNotification({required this.title, required this.body});
}

class _ProfileNotificationBanner extends StatelessWidget {
  final _ProfileNotification? notification;
  final VoidCallback onClose;

  const _ProfileNotificationBanner({
    required this.notification,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final item = notification;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      top: item == null ? -120 : 8,
      left: 12,
      right: 12,
      child: IgnorePointer(
        ignoring: item == null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: item == null ? 0 : 1,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _blue.withValues(alpha: .22)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .14),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _tintBlue,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: _blue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item?.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: _textDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if ((item?.body ?? '').isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            item?.body ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: _textGrey,
                              fontWeight: FontWeight.w500,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onClose,
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        color: _textGrey,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      decoration: BoxDecoration(
        color: _cardCream,
        border: Border(bottom: BorderSide(color: _border, width: .5)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.maybePop(context);
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _cardCream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border, width: .5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _textDark,
                size: 17,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student profile',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Profile',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                    letterSpacing: -.5,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => HapticFeedback.lightImpact(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _tintBlue,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _blue.withValues(alpha: .25)),
              ),
              child: const Icon(Icons.settings_rounded, color: _blue, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border, width: .6),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _blue, width: 2),
                ),
                child: const CircleAvatar(
                  radius: 44,
                  backgroundImage: NetworkImage('https://i.pravatar.cc/300'),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Arjun Kumar',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: _textDark,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: _tintBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _blue.withValues(alpha: .25)),
            ),
            child: Text(
              'AI & Machine Learning · Batch 2024',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _blueDark,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              _ProfileStat(value: '12', label: 'Courses'),
              _VerticalDivider(),
              _ProfileStat(value: '34', label: 'Certificates'),
              _VerticalDivider(),
              _ProfileStat(value: '92%', label: 'Attendance'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _textDark,
            letterSpacing: -.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: _textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 34, color: _border);
}

class _AchievementsRow extends StatelessWidget {
  const _AchievementsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AchievementCard(
            icon: Icons.local_fire_department_rounded,
            iconBg: _tintOrange,
            iconColor: _orange,
            value: '5',
            label: 'Day streak',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AchievementCard(
            icon: Icons.star_rounded,
            iconBg: _tintYellow,
            iconColor: _yellow,
            value: '4.8',
            label: 'Avg. score',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _AchievementCard(
            icon: Icons.workspace_premium_rounded,
            iconBg: _tintPurple,
            iconColor: _purple,
            value: '34',
            label: 'Badges',
          ),
        ),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String label;

  const _AchievementCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: .5),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _textDark,
              letterSpacing: -.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: _textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InterviewSyllabusCard extends StatelessWidget {
  final List<Map<String, dynamic>> files;
  final bool loading;
  final VoidCallback onRefresh;

  const _InterviewSyllabusCard({
    required this.files,
    required this.loading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border, width: .5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _tintOrange,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: _orange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin uploaded PDF files',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: _textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Interview preparation syllabus for students',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, color: _blueDeep),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (loading)
            const LinearProgressIndicator(
              minHeight: 3,
              color: _orange,
              backgroundColor: _border,
            )
          else if (files.isEmpty)
            Text(
              'No syllabus PDF uploaded by admin yet.',
              style: GoogleFonts.inter(fontSize: 12, color: _textGrey),
            )
          else
            ...files.map((file) => _SyllabusFileTile(file: file)),
        ],
      ),
    );
  }
}

class _InternshipProfileCard extends StatelessWidget {
  const _InternshipProfileCard();

  @override
  Widget build(BuildContext context) {
    const rows = [
      (
        Icons.event_note_rounded,
        'Milestones',
        '2 completed, 2 upcoming',
        _blue,
      ),
      (
        Icons.commit_rounded,
        'GitHub pushes',
        '8 commits linked this week',
        _purple,
      ),
      (
        Icons.rate_review_rounded,
        'Mentor rating',
        '4.6 / 5 with feedback',
        _green,
      ),
      (
        Icons.workspace_premium_rounded,
        'Certificate',
        'Available after final review',
        _orange,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _tintPurple,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: _purpleDark,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Resume Screening Dashboard',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: _textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Assigned internship project - deadline 05 Jul',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _tintPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '68%',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _purpleDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: const LinearProgressIndicator(
              value: .68,
              minHeight: 8,
              backgroundColor: _border,
              valueColor: AlwaysStoppedAnimation(_purple),
            ),
          ),
          const SizedBox(height: 14),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: row.$4.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(row.$1, color: row.$4, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.$2,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: _textDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          row.$3,
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            color: _textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyllabusFileTile extends StatelessWidget {
  final Map<String, dynamic> file;

  const _SyllabusFileTile({required this.file});

  @override
  Widget build(BuildContext context) {
    final title = file['title']?.toString() ?? 'Interview Syllabus';
    final fileName = file['file_name']?.toString() ?? 'syllabus.pdf';
    final description = file['description']?.toString() ?? '';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _SyllabusPdfPage(file: file)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border, width: .5),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _tintRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.picture_as_pdf_rounded,
                color: _red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fileName,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _redDark,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        color: _textGrey,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: _textLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _SyllabusPdfPage extends StatelessWidget {
  final Map<String, dynamic> file;

  const _SyllabusPdfPage({required this.file});

  @override
  Widget build(BuildContext context) {
    final title = file['title']?.toString() ?? 'Interview Syllabus';
    final fileName = file['file_name']?.toString() ?? 'syllabus.pdf';
    final url = file['url']?.toString() ?? '';
    final description = file['description']?.toString() ?? '';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _textDark,
        elevation: 0,
        title: Text(
          title,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _cardCream,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border, width: .5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.picture_as_pdf_rounded, color: _red, size: 44),
                const SizedBox(height: 12),
                Text(
                  fileName,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    color: _textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: _textGrey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                _PdfInfoRow(
                  label: 'Uploaded by',
                  value: file['uploaded_by']?.toString() ?? 'Admin',
                ),
                _PdfInfoRow(
                  label: 'Uploaded on',
                  value: file['uploaded_on']?.toString() ?? '',
                ),
                _PdfInfoRow(
                  label: 'PDF link',
                  value: url.isEmpty ? 'No PDF link added' : url,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PdfInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _PdfInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: _textGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _textDark,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentPushNotificationsCard extends StatelessWidget {
  const _StudentPushNotificationsCard();

  static const _items = [
    _StudentNotificationRule(
      title: 'Class reminder',
      trigger: '30 min before batch starts',
      service: 'Batch service',
      icon: Icons.schedule_rounded,
      color: _blue,
      tint: _tintBlue,
    ),
    _StudentNotificationRule(
      title: 'Attendance marked',
      trigger: 'after RFID / face scan confirms presence',
      service: 'Attendance service',
      icon: Icons.how_to_reg_rounded,
      color: _greenDark,
      tint: _tintGreen,
    ),
    _StudentNotificationRule(
      title: 'Absent alert',
      trigger: 'class ends, student not marked present',
      service: 'Attendance service',
      icon: Icons.person_off_rounded,
      color: _red,
      tint: _tintRed,
    ),
    _StudentNotificationRule(
      title: 'New assignment posted',
      trigger: 'trainer uploads assignment',
      service: 'LMS service',
      icon: Icons.assignment_rounded,
      color: _purpleDark,
      tint: _tintPurple,
    ),
    _StudentNotificationRule(
      title: 'Quiz available',
      trigger: 'quiz published and unlocked',
      service: 'LMS service',
      icon: Icons.quiz_rounded,
      color: _orange,
      tint: _tintOrange,
    ),
    _StudentNotificationRule(
      title: 'Fee due reminder',
      trigger: '3 days before due date',
      service: 'Finance service',
      icon: Icons.event_busy_rounded,
      color: _redDark,
      tint: _tintRed,
    ),
    _StudentNotificationRule(
      title: 'Payment confirmed',
      trigger: 'payment gateway success',
      service: 'Finance service',
      icon: Icons.verified_rounded,
      color: _greenDark,
      tint: _tintGreen,
    ),
    _StudentNotificationRule(
      title: 'Certificate ready',
      trigger: 'course completed, cert auto-generated',
      service: 'LMS service',
      icon: Icons.workspace_premium_rounded,
      color: _yellow,
      tint: _tintYellow,
    ),
    _StudentNotificationRule(
      title: 'AI learning nudge',
      trigger: '5+ days inactive on a module',
      service: 'AI service',
      icon: Icons.auto_awesome_rounded,
      color: _purple,
      tint: _tintPurple,
      isAi: true,
    ),
    _StudentNotificationRule(
      title: 'Assignment feedback',
      trigger: 'trainer reviews submitted work',
      service: 'LMS service',
      icon: Icons.rate_review_rounded,
      color: _blueDeep,
      tint: _tintBlue,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border, width: .5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _tintOrange,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: _orange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student app',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: _textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '10 push notifications configured',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _tintGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ON',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _greenDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(
            _items.length,
            (index) => _StudentNotificationRuleTile(
              number: index + 1,
              rule: _items[index],
              isLast: index == _items.length - 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentNotificationRule {
  final String title;
  final String trigger;
  final String service;
  final IconData icon;
  final Color color;
  final Color tint;
  final bool isAi;

  const _StudentNotificationRule({
    required this.title,
    required this.trigger,
    required this.service,
    required this.icon,
    required this.color,
    required this.tint,
    this.isAi = false,
  });
}

class _StudentNotificationRuleTile extends StatelessWidget {
  final int number;
  final _StudentNotificationRule rule;
  final bool isLast;

  const _StudentNotificationRuleTile({
    required this.number,
    required this.rule,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _border, width: .5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              number.toString(),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: _textGrey,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: rule.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(rule.icon, color: rule.color, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rule.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: _textDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (rule.isAi)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _tintPurple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'AI',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: _purpleDark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Trigger - ${rule.trigger}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  rule.service,
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    color: rule.color,
                    fontWeight: FontWeight.w700,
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

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: _textDark,
        letterSpacing: -.2,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border, width: .5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: _textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border, width: .5),
            ),
            child: const Icon(Icons.edit_rounded, size: 14, color: _textGrey),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  }) : onTap = null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: _cardCream,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border, width: .5),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: _textGrey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _textLight),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => HapticFeedback.mediumImpact(),
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _tintRed,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _red.withValues(alpha: .25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: _red, size: 20),
            const SizedBox(width: 8),
            Text(
              'Log out',
              style: GoogleFonts.inter(
                color: _red,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
