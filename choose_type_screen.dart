import 'package:flutter/material.dart';
import 'blood_glucose_screen.dart';
import 'pressure_measurement.dart';

class ChooseTypeScreen extends StatefulWidget {
  final bool isArabic;
  const ChooseTypeScreen({super.key, this.isArabic = true});

  @override
  State<ChooseTypeScreen> createState() => _ChooseTypeScreenState();
}

class _ChooseTypeScreenState extends State<ChooseTypeScreen>
    with SingleTickerProviderStateMixin {
  late bool _isArabic;
  late AnimationController _animController;
  late Animation<double> _rotateAnim;

  String get _title => _isArabic ? 'إدخال القياس' : 'Enter Measurement';
  String get _subtitle => _isArabic
      ? 'الرجاء تحديد نوع القياسات'
      : 'Please select measurement type';
  String get _sugarBtn => _isArabic ? 'قياسات السكر' : 'Sugar Measurements';
  String get _pressureBtn =>
      _isArabic ? 'قياسات الضغط' : 'Pressure Measurements';

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleLanguage() {
    _animController.forward(from: 0);
    setState(() => _isArabic = !_isArabic);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // ===== Blue Header =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 50,
                bottom: 24,
                left: 16,
                right: 16,
              ),
              color: const Color(0xFF1A8FE3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── يسار: سهم رجوع + كوكب ──
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(51),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _toggleLanguage,
                        child: AnimatedBuilder(
                          animation: _rotateAnim,
                          builder: (_, child) => Transform.rotate(
                            angle: _rotateAnim.value * 2 * 3.14159,
                            child: child,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(51),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.language,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ── وسط: العنوان ──
                  Text(
                    _title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // ── يمين: لوجو من images ──
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(40),
                      border: Border.all(
                        color: Colors.white.withAlpha(100),
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'images/choose_type_screen.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.health_and_safety,
                            color: Colors.white,
                            size: 26,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== Body =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _subtitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 48),

                    _buildButton(
                      label: _sugarBtn,
                      isActive: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BloodGlucoseScreen(isArabic: _isArabic),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    _buildButton(
                      label: _pressureBtn,
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PressureMeasurementScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A8FE3) : const Color(0xFFB0BEC5),
          borderRadius: BorderRadius.circular(32),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
