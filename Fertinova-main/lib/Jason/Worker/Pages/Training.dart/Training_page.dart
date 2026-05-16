import 'package:fertinova/Jason/Worker/Pages/Training.dart/Training-ins.dart';
import 'package:fertinova/Jason/Worker/Pages/Training.dart/Training_V.dart';
import 'package:flutter/material.dart';

class TrainingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Image.asset("images/fertinova3.png", width: 40),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  buildDashboardCard(
                    title: "Videos",
                    context: context,
                    subtitle: "",
                    icon: Icons.ondemand_video_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TrainingV()),
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildDashboardCard(
                    title: "Instructions",
                    context: context,
                    subtitle: "",
                    icon: Icons.list_alt,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Training_ins()),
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
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
        ],
      ),
    ),
  );
}
