//import 'package:fertinova/Jason/Worker/Pages/emergency.dart';
//import 'package:fertinova/Worker/Pages/home_page.dart';

//import 'package:fertinova/Jason/Worker/Pages/report.dart';
//import 'package:fertinova/Jason/Worker/Pages/setting.dart';
import 'package:fertinova/AI_SYS/front_ai/ReportsArchiveScreen.dart';
import 'package:fertinova/Jason/Worker/Pages/profile.dart';
import 'package:fertinova/Jason/Others/theme_provider.dart';
import 'package:fertinova/Jason/engineer/Pages/DashBoard.dart';
import 'package:fertinova/Jason/engineer/Pages/home_page.dart';
import 'package:fertinova/Jason/log-in.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class Navigation_Bar_E extends StatefulWidget {
  final Map<String, dynamic>? worker;

  const Navigation_Bar_E({super.key, this.worker});

  @override
  State<Navigation_Bar_E> createState() => _Navigation_Bar_EState();
}

class _Navigation_Bar_EState extends State<Navigation_Bar_E> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? worker;
  bool isLoading = true;
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    fetchWorker();
    _pages = [
      Home_Page_E(worker: widget.worker),
      Dashboard(),
      ReportsArchiveScreen(),
      Profile(),
    ];
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> fetchWorker() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('workers')
          .select()
          .eq('id', user.id)
          .single();

      if (mounted) {
        setState(() {
          worker = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to exit?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await supabase.auth.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => Sign_in()),
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // تعريف الألوان بناءً على المود الحالي (فاتح أو داكن)
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget _buildNavItem(IconData icon, String label, int index) {
      bool isSelected = _currentIndex == index;
      return GestureDetector(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                      ? Theme.of(context).primaryColor
                      : const Color(0xFF35424A))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey),
              if (isSelected && label.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: false,
      extendBody: true,
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(
              Icons.menu,
              color: isDark ? Colors.white : const Color(0xFF35424A),
            ),
            onPressed: () => _scaffoldKey.currentState!.openDrawer(),
          ),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Image.asset("images/fertinova3.png", width: 40),
        centerTitle: true,
      ),
      drawer: Drawer(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: isDark
                    ? Theme.of(context).cardColor
                    : const Color(0xFF35424A),
              ),
              accountName: Text(
                worker?['name'] ?? 'Unknown',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              accountEmail: Text(supabase.auth.currentUser?.email ?? ""),
              currentAccountPicture: CircleAvatar(
                backgroundColor: isDark
                    ? Theme.of(context).primaryColor
                    : Colors.white,
                child: Icon(
                  Icons.person,
                  color: isDark ? Colors.white : const Color(0xFF35424A),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Profile()),
              ),
            ),
            ListTile(
              leading: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              title: const Text("Dark Mode"),
              trailing: Switch(
                // بيشوف هل المود الحالي داكن ولا لا
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (value) {
                  // الوصول للبروفايدر وتغيير الحالة
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme(value);
                },
              ),
            ),

            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.logout_outlined,
                color: Colors.redAccent,
              ),
              title: const Text(
                "Logout",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () => _showLogoutDialog(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: Stack(
        children: [
          // خلفية متغيرة حسب المود
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: isDark ? 0.2 : 0.45,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: isDark ? 0.15 : 0.3,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          IndexedStack(index: _currentIndex, children: _pages),
        ],
      ),
      bottomNavigationBar: Container(
        height: 80,
        margin: const EdgeInsets.fromLTRB(45, 0, 45, 30),
        decoration: BoxDecoration(
          color: isDark
              ? Theme.of(context).cardColor.withOpacity(0.95)
              : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(Icons.home_outlined, "Home", 0),
              _buildNavItem(Icons.dashboard_rounded, "Dashboard", 1),
              _buildNavItem(Icons.assignment_outlined, "Reports", 2),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? Theme.of(context).primaryColor : Colors.white,
        child: Icon(
          Icons.smart_toy,
          color: isDark ? Colors.white : const Color(0xFF35424A),
        ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Row(
                children: const [
                  Icon(Icons.smart_toy, size: 40, color: Colors.green),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "I am Ahmed 🤖",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
