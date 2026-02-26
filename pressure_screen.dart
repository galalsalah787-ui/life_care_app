import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PressureScreen extends StatefulWidget {
  const PressureScreen({super.key});

  @override
  State<PressureScreen> createState() => _PressureScreenState();
}

class _PressureScreenState extends State<PressureScreen>
    with SingleTickerProviderStateMixin {
  bool _isArabic = true;
  bool _showSuccessDialog = false;
  bool _isLoading = false;

  late AnimationController _planetController;
  late Animation<double> _planetRotation;

  // ── Firebase uid تلقائي ───────────────────────────────────────────────
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'unknown';

  // ── Translations ──────────────────────────────────────────────────────
  String get title => _isArabic ? 'قياس الضغط' : 'Blood Pressure';
  String get sendSuccess =>
      _isArabic ? 'تم إرسال القياس بنجاح' : 'Measurement Sent Successfully';
  String get confirm => _isArabic ? 'موافق' : 'OK';
  String get measureNow => _isArabic ? 'قياس الآن' : 'Measure Now';
  String get systolic => _isArabic ? 'الانقباضي' : 'Systolic';
  String get diastolic => _isArabic ? 'الانبساطي' : 'Diastolic';
  String get pulse => _isArabic ? 'النبض' : 'Pulse';
  String get errMsg => _isArabic ? 'حدث خطأ أثناء الحفظ' : 'Error while saving';

  // ── قيم القياس (تقدري تربطيها بـ TextEditingController لو حبيتي) ────
  final String _systolicVal = '120';
  final String _diastolicVal = '80';
  final String _pulseVal = '72';

  // ── Lifecycle ─────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _planetController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _planetRotation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_planetController);
  }

  @override
  void dispose() {
    _planetController.dispose();
    super.dispose();
  }

  void _toggleLanguage() => setState(() => _isArabic = !_isArabic);

  void _closeDialog() => setState(() => _showSuccessDialog = false);

  // ── Firebase: حفظ القياس ─────────────────────────────────────────────
  // المسار: users/{uid}/pressure_readings/{auto-id}
  // نفس نمط BloodGlucoseScreen و MeasurementDetailsScreen
  Future<void> _saveToFirebase() async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('pressure_readings')
        .add({
          'uid': _uid,
          'systolic': _systolicVal, // الانقباضي
          'diastolic': _diastolicVal, // الانبساطي
          'pulse': _pulseVal, // النبض
          'language': _isArabic ? 'ar' : 'en',
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  Future<void> _sendMeasurement() async {
    setState(() => _isLoading = true);
    try {
      await _saveToFirebase();
      setState(() => _showSuccessDialog = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$errMsg: $e',
              textAlign: TextAlign.center,
              textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Column(
              children: [
                // ── Header ──────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 10,
                    bottom: 16,
                    left: 16,
                    right: 16,
                  ),
                  decoration: const BoxDecoration(color: Color(0xFF1E90FF)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back arrow
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),

                      // Title
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),

                      // Planet language toggle
                      GestureDetector(
                        onTap: _toggleLanguage,
                        child: AnimatedBuilder(
                          animation: _planetRotation,
                          builder: (context, child) {
                            return Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.15),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  width: 1.5,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Planet body
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const RadialGradient(
                                        center: Alignment(-0.3, -0.3),
                                        colors: [
                                          Color(0xFF87CEEB),
                                          Color(0xFF1E90FF),
                                          Color(0xFF003580),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.3,
                                          ),
                                          blurRadius: 4,
                                          offset: const Offset(2, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Planet ring
                                  Transform.rotate(
                                    angle: _planetRotation.value * 2 * 3.14159,
                                    child: Container(
                                      width: 42,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                  // Lang label
                                  Text(
                                    _isArabic ? 'EN' : 'ع',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Logo ─────────────────────────────────────────────────
                const SizedBox(height: 24),
                Image.asset(
                  'images/pressure_screen.png',
                  width: 90,
                  height: 90,
                  errorBuilder: (_, __, ___) => Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1E90FF).withValues(alpha: 0.1),
                      border: Border.all(
                        color: const Color(0xFF1E90FF),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Color(0xFF1E90FF),
                      size: 40,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Measurement Card ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Readings
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildReadingColumn(
                              systolic,
                              _systolicVal,
                              'قياس الضغط',
                            ),
                            Container(
                              width: 1,
                              height: 60,
                              color: Colors.grey.shade300,
                            ),
                            _buildReadingColumn(
                              diastolic,
                              _diastolicVal,
                              'قياس الضغط',
                            ),
                            Container(
                              width: 1,
                              height: 60,
                              color: Colors.grey.shade300,
                            ),
                            _buildReadingColumn(pulse, _pulseVal, 'bpm'),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Scroll columns (decorative)
                        SizedBox(
                          height: 90,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildScrollColumn(['6', '7', '8', '9', '10']),
                              const SizedBox(width: 4),
                              _buildScrollColumn([
                                '57',
                                '58',
                                '59',
                                '00',
                                '01',
                              ]),
                              const SizedBox(width: 8),
                              _buildScrollColumn([
                                'AM',
                                'AM',
                                'AM',
                                'PM',
                                'PM',
                              ]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ── Measure Button ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 60),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _sendMeasurement,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E90FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 4,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              measureNow,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Success Dialog ────────────────────────────────────────────
            if (_showSuccessDialog)
              GestureDetector(
                onTap: _closeDialog,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.4),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 40),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Success icon
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(
                                  0xFF1E90FF,
                                ).withValues(alpha: 0.1),
                              ),
                              child: const Icon(
                                Icons.check_circle,
                                color: Color(0xFF1E90FF),
                                size: 36,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              sendSuccess,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                                color: Color(0xFF333333),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                onPressed: _closeDialog,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E90FF),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  elevation: 2,
                                ),
                                child: Text(
                                  confirm,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Widgets ───────────────────────────────────────────────────────────
  Widget _buildReadingColumn(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontFamily: 'Cairo',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E90FF),
          ),
        ),
        Text(unit, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _buildScrollColumn(List<String> items) {
    return SizedBox(
      width: 36,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: items.asMap().entries.map((e) {
          final isCurrent = e.key == 2;
          return Text(
            e.value,
            style: TextStyle(
              fontSize: isCurrent ? 16 : 13,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? const Color(0xFF333333) : Colors.grey.shade400,
            ),
          );
        }).toList(),
      ),
    );
  }
}
