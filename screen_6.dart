import 'package:flutter/material.dart';
import 'user_selection_screen.dart'; // 👇 (1) هنا ربطناها بشاشة اختيار المستخدم

class Screen6 extends StatelessWidget {
  const Screen6({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl, // عشان العربي
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // === الجزء العلوي: زرار Skip ===
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(), // مسافة فاضية عشان الزرار يروح شمال
                    TextButton.icon(
                      onPressed: () {
                        // 👇 (2) لما ندوس Skip يروح لشاشة "المستخدم"
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UserSelectionScreen(),
                          ),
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
                  ],
                ),

                const Spacer(flex: 1),

                // === الجزء الأوسط: النصوص ===
                const Text(
                  "رعاية شخصية،",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D6DA9), // الأزرق
                    fontFamily: 'Arial',
                  ),
                ),
                const Text(
                  "في كل خطوة على الطريق!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D6DA9), // الأزرق
                    fontFamily: 'Arial',
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "نحن هنا لدعمك وتوفير الرعاية التي تستحقها.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFF597E9E),
                    height: 1.5,
                  ),
                ),

                const Spacer(flex: 2),

                // === الجزء السفلي: الصورة ===
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEBF2FA), // خلفية فاتحة
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      // 👇 (3) الصورة باسمها screen_6.jpg في فولدر images
                      child: Image.asset(
                        'images/screen_6.jpg',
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
