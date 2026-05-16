import 'package:fertinova/Jason/Others/Colors.dart';
import 'package:fertinova/Jason/Worker/Pages/navigation_bar.dart';
import 'package:fertinova/Jason/engineer/Pages/navigation_bar_E.dart';
import 'package:fertinova/Jason/sign_up_page.dart';
//import 'package:fertinova/sign_up_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Sign_in extends StatefulWidget {
  @override
  State<Sign_in> createState() => _Sign_inState();
}

class _Sign_inState extends State<Sign_in> {
  // ── الباك إند (تم توحيد الأسماء) ──
  final supabase = Supabase.instance.client;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    // التأكد من تسجيل الخروج عند فتح صفحة تسجيل الدخول لضمان عدم وجود جلسة معلقة
    _ensureCleanState();
  }

  Future<void> _ensureCleanState() async {
    try {
      await supabase.auth.signOut();
    } catch (_) {}
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showSnack("Please fill all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) throw Exception("Login failed");

      // 2. GET WORKER DATA
      final worker = await supabase
          .from('workers')
          .select()
          .eq('id', user.id)
          .single();
      final role = worker['role'];
      if (!mounted) return;

      showSnack("Welcome back, ${worker['name']}!");

      // 3. NAVIGATE WITH WORKER DATA
      if (role == 'engineer') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Navigation_Bar_E()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Navigation_Bar(worker: worker)),
        );
      }
    } on AuthException catch (e) {
      String message = e.message;
      if (message.contains("Invalid login credentials")) {
        message = "Incorrect email or password";
      }
      showSnack(message);
    } catch (e) {
      if (e.toString().contains("JSON object requested, but 0 rows were returned")) {
        showSnack("User data not found in workers table. Please contact support.");
      } else {
        showSnack("Connection error: Please check your internet.");
      }
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── الفرونت إند (تصميم الملف رقم 1) ──
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),
          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.45,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.3,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 125),
                  Image.asset("images/fertinova4.png", width: 150),
                  const SizedBox(height: 50),
                  const Text(
                    "Welcome",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w300,
                      color: Color.fromARGB(255, 133, 176, 133),
                    ),
                  ),
                  const Text(
                    "Sign in your account",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w300,
                      color: Color.fromARGB(255, 53, 66, 74),
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Email
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: emailController,
                      // هنثبت اللون هنا "بإيدنا" عشان ميسلمش نفسه للسيستم
                      style: const TextStyle(
                        color: Colors.black, // الخط هيفضل أسود دايمًا مهما حصل
                      ),
                      decoration: InputDecoration(
                        labelText: "Email",
                        labelStyle: const TextStyle(
                          color: Colors.grey,
                        ), // لون كلمة Email
                        filled: true,
                        fillColor: Colors.white, // الخلفية بيضاء دايمًا
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Color.fromARGB(255, 63, 73, 84),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Password
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: passwordController, // الربط بالباك
                      obscureText: _isObscured,
                      style: const TextStyle(
                        color: Colors.black, // الخط هيفضل أسود دايمًا مهما حصل
                      ),
                      decoration: InputDecoration(
                        labelText: "Password",
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: Color.fromARGB(255, 63, 73, 84),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscured
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _isObscured = !_isObscured),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Button
                  ElevatedButton(
                    onPressed: isLoading ? null : login, // الربط بالباك
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(250, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Sign in',
                            style: TextStyle(fontSize: 20, color: Colors.white),
                          ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignUpPage(),
                            ),
                          );
                        },
                        child: Text(
                          "Sign Up",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
