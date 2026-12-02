import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ac = Get.find<AdminController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Registered Users', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: Obx(() => RefreshIndicator(
              onRefresh: ac.fetchUsers,
              child: ac.users.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 140),
                      Center(child: Text('No users yet')),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ac.users.length,
                      itemBuilder: (_, i) {
                        final u = ac.users[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration:
                              BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: u.isAdmin ? AppColors.blue : AppColors.softPink,
                                child: Text(u.username[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u.username,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, color: AppColors.text)),
                                    Text(u.email,
                                        style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                                  ],
                                ),
                              ),
                              Text(u.isAdmin ? 'Admin' : 'User',
                                  style: TextStyle(
                                      color: u.isAdmin ? AppColors.blue : AppColors.pink,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      },
                    ),
            )),
      ),
    );
  }
}
