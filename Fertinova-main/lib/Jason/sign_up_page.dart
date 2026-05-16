import 'package:fertinova/Jason/Others/Colors.dart';
import 'package:fertinova/Jason/log-in.dart';
import 'package:flutter/material.dart';
//import 'package:fertinova/Others/Colors.dart';
import 'package:fertinova/Jason/Worker/Pages/navigation_bar.dart';
//import 'package:fertinova/Worker/Register/sign%20in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final supabase = Supabase.instance.client;

  // الكنترولرز الأساسية
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // المتغيرات الخاصة بالاختيار (من فايل 1)
  String? selectedShift;
  String? selectedRole;

  final List<String> shifts = ['morning', 'night', 'flexible'];
  final List<String> roles = ['operator', 'engineer', 'inspector', 'manager'];

  bool _isObscured = true;
  bool isLoading = false;

  // ── منطق الـ Backend الكامل (بدون Confirm Password) ──
  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (selectedShift == null ||
        selectedRole == null ||
        nameController.text.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      showSnack("Please fill all fields and select Shift/Role");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // رفع البيانات للداتابيز
        await supabase.from('workers').insert({
          'id': response.user!.id,
          'name': nameController.text.trim(),
          'shift': selectedShift,
          'role': selectedRole,
          'phone': phoneController.text.trim(),
          'email': email,
        });

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Navigation_Bar()),
        );
      }
    } on AuthException catch (e) {
      showSnack(e.message);
    } catch (e) {
      showSnack("Error: $e");
    }

    if (mounted) setState(() => isLoading = false);
  }

  void showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          // الخلفية (ديزاين فايل 3)
          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.45,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                const SizedBox(height: 80),
                Image.asset("images/fertinova4.png", width: 100),
                const Text(
                  "Create your account",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),

                // حقول النصوص
                customInput(
                  "Full Name",
                  Icons.person_2_outlined,
                  nameController,
                ),
                const SizedBox(height: 15),
                customInput("Phone", Icons.phone_outlined, phoneController),
                const SizedBox(height: 15),

                // الـ Shift Selection
                buildDropdown(
                  "Select Shift",
                  Icons.timer_outlined,
                  shifts,
                  selectedShift,
                  (val) {
                    setState(() => selectedShift = val);
                  },
                ),
                const SizedBox(height: 15),

                // الـ Role Selection
                buildDropdown(
                  "Select Role",
                  Icons.work_outline,
                  roles,
                  selectedRole,
                  (val) {
                    setState(() => selectedRole = val);
                  },
                ),
                const SizedBox(height: 15),

                customInput("Email", Icons.email_outlined, emailController),
                const SizedBox(height: 15),

                // كلمة السر (حقل واحد فقط)
                TextField(
                  controller: passwordController,
                  obscureText: _isObscured,
                  decoration: passwordDecoration("Password"),
                ),

                const SizedBox(height: 30),
                //
                ElevatedButton(
                  onPressed: isLoading ? null : register,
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
                          'Create account',
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? "),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Sign_in()),
                        );
                      },
                      child: const Text(
                        "Sign in",
                        style: TextStyle(
                          color: Color.fromARGB(255, 133, 176, 133),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ميثود الـ Dropdown
  Widget buildDropdown(
    String hint,
    IconData icon,
    List<String> items,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Container(
      width: 350, // العرض الثابت للـ Container
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white, // الخلفية البيضاء ثابتة دايماً
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          isExpanded:
              true, // السطر اللي طلبته عشان يفرش الـ Dropdown بكامل العرض
          dropdownColor: Colors.white, // خلفية القائمة لما تفتح تفضل بيضاء
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
          ), // لون النص المختار بره
          iconEnabledColor: const Color.fromARGB(255, 63, 73, 84),

          hint: Row(
            children: [
              Icon(icon, color: const Color.fromARGB(255, 63, 73, 84)),
              const SizedBox(width: 10),
              Text(
                hint,
                style: const TextStyle(color: Colors.grey), // لون الـ Hint
              ),
            ],
          ),

          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(
                  color: Colors
                      .black, // إجبار الكلام جوه القائمة يبقى أسود وميختفيش
                ),
              ),
            );
          }).toList(),

          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget customInput(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        color: Colors.black, // الخط هيفضل أسود دايمًا مهما حصل
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color.fromARGB(255, 63, 73, 84)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  InputDecoration passwordDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey), // تثبيت لون التلميح
      prefixIcon: const Icon(
        Icons.lock_outline,
        color: Color.fromARGB(255, 63, 73, 84),
      ),
      suffixIcon: IconButton(
        icon: Icon(
          _isObscured ? Icons.visibility_off : Icons.visibility,
          color: const Color.fromARGB(255, 63, 73, 84), // تثبيت لون العين
        ),
        onPressed: () => setState(() => _isObscured = !_isObscured),
      ),
      filled: true,
      fillColor: Colors.white, // خلفية بيضاء ثابتة
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      // إطار خفيف عشان يحدد الخانة
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }
}
