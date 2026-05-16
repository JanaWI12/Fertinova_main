import 'package:flutter/material.dart';

void main() {
  runApp(const FollowProductionApp());
}

class FollowProductionApp extends StatelessWidget {
  const FollowProductionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text("متابعة الإنتاج"),
          centerTitle: true,
          backgroundColor: Colors.blueAccent,
        ),
        body: Center(
          child: Container(
            width: 350,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.blueAccent, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // العنوان العلوي
                const Text(
                  "Follow production",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 30),

                // شريط الخطوات (Stepper Dots)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(5, (index) {
                    return Row(
                      children: [
                        _buildStepCircle((index + 1).toString()),
                        if (index < 4) // رسم الخط بين الدوائر
                          Container(
                            width: 20,
                            height: 2,
                            color: Colors.blueAccent,
                          ),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: 50),

                // زر الرفع (Upload)
                _buildActionButton(
                  label: "Upload",
                  onPressed: () => print("Upload Clicked"),
                ),
                const SizedBox(height: 20),

                // زر التحليل (Analysis)
                _buildActionButton(
                  label: "Analysis",
                  onPressed: () => print("Analysis Clicked"),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ودجت مخصصة للدائرة التي تحتوي على رقم الخطوة
  Widget _buildStepCircle(String text) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blueAccent, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  // ودجت مخصصة للأزرار (Upload & Analysis)
  Widget _buildActionButton({required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.black87, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            color: Colors.black87,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}