import 'package:flutter/material.dart';
import 'screen_4.dart'; // 👇 (1) عشان لما نعمل skip تروح لشاشة 4

class Screen3 extends StatelessWidget {
  const Screen3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl, // اتجاه عربي
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // === الجزء العلوي: زرار Skip ===
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(),
                    TextButton.icon(
                      onPressed: () {
                        // 👇 (2) الانتقال لشاشة 4
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Screen4(),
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
                  "تتبع علاماتك الحيوية",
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
                  "تراقب ضغط دمك بشكل يومي ومستويات السكر لديك مع خدمتنا",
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
                      color: Color(0xFFEBF2FA),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      // 👇 (3) الصورة في فولدر images (صلحت الامتداد لـ jpg)
                      child: Image.asset(
                        'images/screen_3.jpg',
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
