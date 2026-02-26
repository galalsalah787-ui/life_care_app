import 'package:flutter/material.dart';
import 'screen_6.dart'; // 👇 (1) ربطناها بشاشة 6 زي ما طلبتي

class Screen5 extends StatelessWidget {
  const Screen5({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl, // عشان العربي يظهر مظبوط
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // === الجزء العلوي: زرار Skip ===
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // زرار التخطي (Skip)
                    TextButton.icon(
                      onPressed: () {
                        // 👇 (2) هنا الكود اللي بيروح لشاشة 6
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Screen6(),
                          ),
                        );
                      },
                      label: const Text(
                        "skip",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(), // مسافة فاضية عشان الزرار يروح شمال
                  ],
                ),

                const Spacer(flex: 1), // مسافة مرنة
                // === الجزء الأوسط: النصوص ===
                const Text(
                  "لا تفوت أي جرعة.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D6DA9), // اللون الأزرق
                    fontFamily: 'Arial',
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "نظّم أدويتك واحصل على تذكيرات في الوقت المناسب للبقاء على المسار الصحيح.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFF597E9E), // لون رمادي مزرق
                    height: 1.5,
                  ),
                ),

                const Spacer(flex: 2), // مسافة مرنة أكبر
                // === الجزء السفلي: الصورة ===
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEBF2FA), // خلفية سماوي فاتحة تحت الصورة
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      // 👇 (3) الصورة باسمها الجديد في فولدر images
                      child: Image.asset(
                        'images/screen_5.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
