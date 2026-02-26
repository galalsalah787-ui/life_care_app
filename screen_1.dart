import 'package:flutter/material.dart';
import 'screen_2.dart'; // 👇 (1) عشان لما نعمل skip تروح لشاشة 2

class Screen1 extends StatelessWidget {
  const Screen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl, // اتجاه عربي
          child: Stack(
            children: [
              // === 1. زرار Skip (فوق عاليمين/الشمال حسب اللغة) ===
              Positioned(
                top: 20,
                left: 20,
                child: TextButton.icon(
                  onPressed: () {
                    // 👇 (2) الانتقال لشاشة 2
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Screen2()),
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 16,
                    color: Colors.black,
                  ),
                  label: const Text(
                    "skip",
                    style: TextStyle(color: Colors.black, fontSize: 16),
                  ),
                ),
              ),

              // === 2. اللوجو في نص الشاشة ===
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 👇 (3) الصورة screen_1.jpg في فولدر images
                    Image.asset(
                      'images/screen_1.jpg',
                      height: 150, // حجم مناسب للوجو
                      fit: BoxFit.cover,
                    ),

                    const SizedBox(height: 30),

                    // مؤشر تحميل (Loading) زي الصورة اللي بعتيها
                    const CircularProgressIndicator(
                      color: Color(0xFF2D6DA9), // نفس اللون الأزرق بتاع التطبيق
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
