import 'package:fertinova/Jason/log-in.dart';
import 'package:flutter/material.dart';
import 'package:fertinova/Jason/Others/Colors.dart';
//import 'package:fertinova/Others/who%20are%20you.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // قائمة البيانات (تأكد من مطابقة أسماء الصور للموجود عندك)
  final List data = [
    {
      "title": "Track Your Farm",
      "desc": "Monitor your farm's health and fertility in real-time.",
      "image": "images/image9.png",
    },
    {
      "title": "Smart Reports",
      "desc": "Get detailed analysis & reports for better decision making.",
      "image": "images/image10.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    // تحديد إذا كان الوضع داكن أم لا
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        // الخلفية المتدرجة الهادية - معدلة لتناسب المود
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isDark
                  ? const Color(0xFF121816)
                  : AppColors.background.withOpacity(0.15),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Stack(
          children: [
            // 1. الجزء العلوي المتحرك (PageView)
            PageView.builder(
              controller: _controller,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: data.length,
              itemBuilder: (context, index) {
                return Column(
                  mainAxisAlignment:
                      MainAxisAlignment.start, // يبدأ الرص من فوق خالص
                  children: [
                    // 1. شلنا الـ SizedBox اللي كان واخد مساحة كبيرة
                    // وحطينا الصورة علطول جوه الـ Column
                    Container(
                      // حددنا طول المنطقة دي عشان ندي مساحة للكلام تحت
                      height: MediaQuery.of(context).size.height * 0.45,
                      width: double.infinity,
                      color: Colors
                          .transparent, // عشان يبان الـ Gradient اللي في الخلفية
                      alignment: Alignment
                          .topCenter, // لزقنا المحتوى في سقف الـ Container
                      child: Stack(
                        alignment: Alignment.topCenter, // نأكد إن كل حاجة فوق
                        children: [
                          // 2. الصورة هنا هتبدأ من السقف
                          Positioned(
                            top: 0, // لزقناها في السقف تماماً
                            left: 0,
                            right: 0,
                            bottom: 0, // عشان تاخد مساحة الـ Container كله
                            child: Image.asset(
                              data[index]["image"],
                              // ✨ الحل السحري: fitWidth بتخلي عرض الصورة على قد الشاشة بالظبط
                              // وطول الصورة بيتظبط تلقائياً عشان متتمطش
                              fit: BoxFit.fitWidth,

                              // أو جرب BoxFit.contain لو لسه حاسس إنها مقصوصة
                              alignment: Alignment
                                  .topCenter, // عشان "رأس" البنت أو الروبوت هي اللي تبان
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 3. مسافة بسيطة جداً بعد الصورة قبل الكلام
                    const SizedBox(height: 10),

                    // النصوص (العنوان والوصف)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 20,
                      ),
                      child: Column(
                        children: [
                          Text(
                            data[index]["title"],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              // اللون يتبع الـ primaryColor أو الأبيض في الدارك
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF2D4739),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            data[index]["desc"],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              // لون الوصف يصبح فاتحاً في الدارك مود
                              color: isDark
                                  ? Colors.white70
                                  : Colors.grey.shade600,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            // 2. زرار Skip (ثابت فوق)
            Positioned(
              top: 50,
              right: 20,
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => Sign_in()),
                  );
                },
                child: Text(
                  "Skip",
                  style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // 3. الجزء السفلي (النقط والزرار)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // مؤشر النقط (Dots)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      data.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Theme.of(context)
                                    .primaryColor // يستخدم اللون الأساسي من الثيم
                              : (isDark
                                    ? Colors.white24
                                    : Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // زرار Next/Get Started
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor,
                            isDark ? const Color(0xFF4A6D61) : AppColors.accent,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: MaterialButton(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        onPressed: () {
                          if (_currentPage < data.length - 1) {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => Sign_in()),
                            );
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == data.length - 1
                                  ? "Get Started"
                                  : "Next",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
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
