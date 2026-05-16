import 'package:flutter/material.dart';

class Emergency extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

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
                const SizedBox(height: 400),

                Text(
                  "Emergency Page",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF35424A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
