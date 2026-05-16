//import 'package:fertinova/Others/Colors.dart';
//import 'package:fertinova/AI/ReportsArchiveScreen.dart';
import 'package:fertinova/Jason/Worker/Pages/Training.dart/Training_page.dart';
//import 'package:fertinova/Jason/Worker/Pages/emergency.dart';
//import 'package:fertinova/Worker/Pages/report.dart';
import 'package:fertinova/Jason/Worker/Pages/workerpage.dart';
import 'package:fertinova/Jason/engineer/Pages/follow_production_page.dart';
import 'package:fertinova/core/adapters/stream_analysis_adapter.dart';
import 'package:fertinova/presentation/bloc/stream_analysis/stream_analysis_event.dart';
import 'package:fertinova/presentation/pages/stream_messages_screen.dart';
import 'package:flutter/material.dart';
import 'package:fertinova/Jason/log-in.dart';

//import 'package:fertinova/AI/EngineerPortalScreen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

//import 'package:fertinova/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Home_Page_E extends StatefulWidget {
  final Map<String, dynamic>? worker;

  const Home_Page_E({super.key, this.worker});

  @override
  State<Home_Page_E> createState() => _Home_Page_EState();
}

class _Home_Page_EState extends State<Home_Page_E> {
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? worker;
  bool isLoading = true;
  ///////////////////////////////////////
  /*@override
  void initState() {
    super.initState();
    if (widget.worker != null) {
      // جه من Login مباشرة
      worker = widget.worker;
      isLoading = false;
    } else {
      // جه من session محفوظة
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
*/
  //////////////////////////////////////////////////
  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Sign_in()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // تعريف حالة المود لضبط الشفافية
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // جعل الخلفية تقرأ من الثيم مباشرة
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      /* appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Home", style: TextStyle(color: Colors.black)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: logout,
          ),
        ],
      ),*/
      ////////////////////////////////////////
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

          //isLoading
          //  ? const Center(child: CircularProgressIndicator())
          //: Padding(
          //  padding: const EdgeInsets.all(20),
          SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 70),

                  GridView.count(
                    shrinkWrap:
                        true, // عشان ياخد مساحة على قد العناصر بس وميعملش Error جوه الـ Column
                    physics:
                        const NeverScrollableScrollPhysics(), // بنوقف السكرول بتاعه عشان نستخدم سكرول الصفحة الأساسية
                    crossAxisCount:
                        2, // عدد الأزرار في الصف الواحد (2 زي الصورة)
                    crossAxisSpacing: 15, // المسافة الأفقية بين الأزرار
                    mainAxisSpacing: 15, // المسافة الرأسية بين الصفوف
                    childAspectRatio:
                        0.85, // التحكم في نسبة الطول للعرض (زود الرقم عشان الكارت يقصر)
                    padding: const EdgeInsets.all(20), // مسافة من جوانب الشاشة
                    children: [
                      // 1
                      buildDashboardCard(
                        context: context,
                        title: "Worrker Page",
                        subtitle: "",
                        icon: Icons.engineering,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Workerpage()),
                        ),
                      ),
                      buildDashboardCard(
                        context: context,
                        title: "Stream",
                        subtitle: "",
                        icon: Icons.sensors,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) {
                                final remote =
                                    StreamMessageRemoteDataSourceImpl(
                                      Supabase.instance.client,
                                    );

                                final repo = StreamMessageRepositoryImpl(
                                  remote,
                                );

                                return StreamAnalysisBloc(
                                  watchMessagesUseCase: WatchMessagesUseCase(
                                    repo,
                                  ),
                                  sendAlertMessageUseCase:
                                      SendAlertMessageUseCase(repo),
                                  sendRegularMessageUseCase:
                                      SendRegularMessageUseCase(repo),
                                  replyToMessageUseCase: ReplyToMessageUseCase(
                                    repo,
                                  ),
                                  getRepliesUseCase: GetRepliesUseCase(repo),
                                  supabaseClient: Supabase.instance.client,
                                )..add(const WatchMessagesEvent());
                              },
                              child: const StreamMessagesScreen(
                                isEngineer: true,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 2

                      // 3
                      buildDashboardCard(
                        context: context,
                        title: "Photo Analysis",
                        subtitle: "",
                        icon: Icons.photo_camera_back,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => FollowProductionPage()),
                        ),
                      ),
                      // 4
                      buildDashboardCard(
                        context: context,
                        title: "Training",
                        subtitle: "",
                        icon: Icons.school,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TrainingPage()),
                        ),
                      ),
                      // 5
                      /*buildDashboardCard(
                        context: context,
                        title: "DashBoard",
                        subtitle: "",
                        icon: Icons.dashboard_rounded,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EngineerPortalScreen(),
                          ),
                        ),
                      ),
                      // 6
                      buildDashboardCard(
                        context: context,
                        title: "Report",
                        subtitle: "",
                        icon: Icons.assignment,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportsArchiveScreen(),
                          ),
                        ),
                      ),*/
                    ],
                  ),

                  /////////////////////////////////////////////////////////////////////////////////
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ميثود بتصمم الكارت الموحد عشان متكررش الكود
  Widget buildDashboardCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon, // استخدمت IconData أسهل من الصور حالياً
    required VoidCallback onTap,
  }) {
    // تحديد حالة الدارك مود داخل الميثود
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          // الكارت يقلب رمادي غامق في الدارك وأبيض في اللايت
          color: isDark ? Theme.of(context).cardColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // لون الأيقونة يتغير حسب المود[cite: 3]
            Icon(
              icon,
              size: 45,
              color: isDark
                  ? Theme.of(context).primaryColor
                  : const Color(0xFF35424A),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  // لون الخط يتغير تلقائياً[cite: 3]
                  color: isDark ? Colors.white : const Color(0xFF35424A),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white60 : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ///////////////////////////////////////////////////////////////////////////////////
}
