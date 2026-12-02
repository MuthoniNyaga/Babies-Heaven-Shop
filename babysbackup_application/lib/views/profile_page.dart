import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

/// Used by both customers and the admin.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final u = auth.user.value!;
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              CircleAvatar(
                radius: 52,
                backgroundColor: AppColors.softPink,
                child: Text(u.username.isEmpty ? '?' : u.username[0].toUpperCase(),
                    style: const TextStyle(fontSize: 42, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 14),
              Text(u.username,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: 20),
              _info(Icons.person_outline, 'Username', u.username),
              _info(Icons.email_outlined, 'Email', u.email),
              _info(Icons.verified_user_outlined, 'Account type', u.isAdmin ? 'Admin' : 'User'),
              const SizedBox(height: 24),
              PrimaryButton(text: 'Logout', color: AppColors.lavender, onPressed: auth.logout),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.pink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
