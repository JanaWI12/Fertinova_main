import 'package:fertinova/AI_SYS/front_ai/AnalyticsDashboard.dart';
import 'package:fertinova/AI_SYS/front_ai/EngineerPortalScreen.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable

    return Stack(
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
                  title: "Dashboared 1",
                  context: context,
                  subtitle: "",
                  icon: Icons.dashboard,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HomeScreen()),
                  ),
                ),
                const SizedBox(height: 20),
                buildDashboardCard(
                  title: "Dashboared 2",
                  context: context,
                  subtitle: "",
                  icon: Icons.bar_chart,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DashboardScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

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
              size: 58,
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
                      fontSize: 20,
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
