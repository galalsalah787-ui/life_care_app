import 'package:flutter/material.dart';
// 👇 دي الأسماء الصح بناءً على صورة ملفاتك
import 'patient_login_screen.dart';
import 'companion_login_screen.dart';
import 'doctor_login_screen.dart';

class UserSelectionScreen extends StatelessWidget {
  const UserSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // اللوجو
                  Image.asset(
                    'images/user_selection_screen.jpg',
                    height: 180,
                    fit: BoxFit.cover,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "نحن نهتم بك",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0),
                      fontFamily: 'Arial',
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "انضم إلينا....",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // زرار مريض
                  _buildSelectionButton(
                    context: context,
                    label: "مريض",
                    onTap: () {
                      // 👇 هنا بننادي على كلاس PatientScreen
                      // تأكدي إن الكود اللي جوه ملف patient_login_screen.dart اسم الكلاس فيه PatientScreen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PatientScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // زرار رفيق
                  _buildSelectionButton(
                    context: context,
                    label: "رفيق",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CompanionScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // زرار طبيب
                  _buildSelectionButton(
                    context: context,
                    label: "طبيب",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DoctorScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionButton({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 3,
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
