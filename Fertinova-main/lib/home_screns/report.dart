import 'package:flutter/material.dart';

class Report extends StatelessWidget {
  const Report({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: const Color.fromARGB(255, 255, 255, 255)),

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

        const SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                SizedBox(height: 400),

                Text(
                  "Report Page",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 53, 66, 74),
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
