import 'package:flutter/material.dart';
import 'login.dart'; // عشان يروح لصفحة الدخول
import 'signup.dart'; // عشان يروح لصفحة التسجيل

class DoctorScreen extends StatelessWidget {
  const DoctorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        // 👇 هنا غيرنا العنوان لـ "طبيب"
        title: const Text(
          "طبيب",
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Arial',
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.pop(context); // زرار الرجوع
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ============ صورة الطبيب ============
                // ⚠️ مهم: حطي صورة الدكتور في فولدر images وسميها الاسم ده
                Image.asset(
                  'images/doctor_login_screen.jpg', // اتأكدي من الاسم والامتداد (jpg أو png)
                  height: 250,
                  fit: BoxFit.cover,
                ),

                const SizedBox(height: 50),

                // ============ زرار تسجيل دخول (اللون البرتقالي الغامق) ============
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      // يروح لصفحة تسجيل الدخول
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      // 👇 اخترت لون برتقالي غامق زي الصورة
                      backgroundColor: const Color(0xFFF57C00),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "تسجيل دخول",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ============ زرار تسجيل حساب جديد (اللون الأصفر/البرتقالي الفاتح) ============
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      // يروح لصفحة إنشاء حساب
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignUpPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      // 👇 اخترت لون أصفر مايل للبرتقالي زي الصورة
                      backgroundColor: const Color(0xFFFFA000),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "تسجيل حساب جديد",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
