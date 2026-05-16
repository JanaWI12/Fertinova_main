import 'package:flutter/material.dart';
import 'package:fertinova/Jason/Others/Colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Profile extends StatefulWidget {
  final Map<String, dynamic>? worker;

  const Profile({super.key, this.worker});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? worker;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.worker != null) {
      worker = widget.worker;
      isLoading = false;
    } else {
      fetchWorker();
    }
  }

  Future<void> fetchWorker() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('workers')
          .select()
          .eq('id', user.id)
          .single();

      setState(() {
        worker = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void showAboutAppDialog(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("About Ferti Nova"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Version: 1.0.0",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "Ferti Nova is a comprehensive farm management and safety monitoring system.",
              ),
              SizedBox(height: 10),
              Text("© 2026 All rights reserved."),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Image.asset("images/fertinova3.png", width: 40),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // خلفية الحاوية الأساسية تتبع الثيم
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: isDark
                  ? 0.15
                  : 0.25, // تقليل الشفافية في الدارك مود لراحة العين
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: isDark ? 0.1 : 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  // أضفت هذا لضمان عدم حدوث Overflow
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // ── Profile Card ──
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Theme.of(context).cardColor
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black26
                                  : Colors.black.withOpacity(0.05),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Theme.of(
                                context,
                              ).scaffoldBackgroundColor,

                              child: const Icon(Icons.person),
                            ),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  worker?['name'] ?? 'Unknown',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    worker?['role'] ?? '',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  "Shift: ${worker?['shift'] ?? ''}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // قائمة الخيارات
                      buildDashboardCard(
                        title: "Edit Profile",
                        context: context,
                        subtitle: "Update your profile information",
                        icon: Icons.person_outline,
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),
                      buildDashboardCard(
                        title: "Change Password",
                        context: context,
                        subtitle: "Secure your account",
                        icon: Icons.lock_outline,
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),
                      buildDashboardCard(
                        title: "Notifications",
                        context: context,
                        subtitle: "Manage your alerts",
                        icon: Icons.notifications_none,
                        onTap: () {},
                      ),
                      const SizedBox(height: 20),
                      buildDashboardCard(
                        title: "About",
                        context: context,
                        subtitle: "App information and version",
                        icon: Icons.info_outline,
                        onTap: () => showAboutAppDialog(context),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  // مكان الدالة الصحيح هو خارج دالة الـ build
  Widget buildDashboardCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        decoration: BoxDecoration(
          color: isDark ? Theme.of(context).cardColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: isDark
                  ? Theme.of(context).primaryColor
                  : const Color(0xFF35424A),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF35424A),
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
