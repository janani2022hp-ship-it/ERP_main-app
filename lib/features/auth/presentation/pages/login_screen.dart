// features/auth/presentation/pages/login_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/push_notification_service.dart';
import '../../../admin/presentation/pages/admin_screen.dart';
import '../../../parent/presentation/pages/parent_screen.dart';
import '../../../shared/role_portal_page.dart';
import '../../../student/presentation/pages/student_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _role = "Student";
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _loading = false;

  static const _roles = ["Student", "Trainer", "Parent", "Admin"];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              CircleAvatar(
                radius: 45,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.school,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "ScholarHub",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "AI Powered Learning Platform",
                style: TextStyle(color: Colors.grey),
              ),
              const Spacer(),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: "Email",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "Password",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _role,
                    isExpanded: true,
                    items: _roles
                        .map(
                          (role) =>
                              DropdownMenuItem(value: role, child: Text(role)),
                        )
                        .toList(),
                    onChanged: (role) {
                      if (role != null) {
                        setState(() {
                          _role = role;
                          _emailController.clear();
                          _passwordController.clear();
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),
              CustomButton(
                text: _loading ? "Logging in..." : "Login",
                onTap: _loading ? null : () => _login(context),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _login(BuildContext context) async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password.')),
      );
      return;
    }

    setState(() => _loading = true);
    final result = await _authService.login(
      email: _emailController.text,
      password: _passwordController.text,
      role: _role,
    );
    if (!mounted || !context.mounted) return;
    setState(() => _loading = false);

    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Invalid login details',
          ),
        ),
      );
      return;
    }

    final user = result['data'] is Map<String, dynamic>
        ? (result['data'] as Map<String, dynamic>)['user']
        : null;
    final loggedInRole = user is Map<String, dynamic>
        ? user['role']?.toString()
        : null;
    final accessToken = result['data'] is Map<String, dynamic>
        ? (result['data'] as Map<String, dynamic>)['access_token']?.toString()
        : null;
    final userId = user is Map<String, dynamic> ? user['id']?.toString() : null;

    unawaited(
      PushNotificationService.registerDeviceWithBackend(
        accessToken: accessToken,
        userId: userId,
        role: loggedInRole,
      ),
    );

    _openRole(context, loggedInRole);
  }

  void _openRole(BuildContext context, String? loggedInRole) {
    final roleName = (loggedInRole ?? _role).trim().toLowerCase();
    final Widget screen = switch (roleName) {
      "trainer" => const RolePortalPage(
        endpoint: "/trainer/dashboard",
        fallbackTitle: "Trainer",
        accent: Color(0xFF4B9EFF),
      ),
      "parent" => const ParentScreen(),
      "admin" => const AdminScreen(),
      _ => const StudentScreen(),
    };

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
