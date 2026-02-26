import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MeasurementDetailsScreen extends StatefulWidget {
  const MeasurementDetailsScreen({super.key});

  @override
  State<MeasurementDetailsScreen> createState() =>
      _MeasurementDetailsScreenState();
}

class _MeasurementDetailsScreenState extends State<MeasurementDetailsScreen>
    with SingleTickerProviderStateMixin {
  // ── Controllers ───────────────────────────────────────────────────────
  final TextEditingController _firstController = TextEditingController();
  final TextEditingController _secondController = TextEditingController();

  // ── State ─────────────────────────────────────────────────────────────
  bool _isArabic = true;
  bool _isLoading = false;
  String _statusMsg = '';
  bool _showStatus = false;

  // Globe spin animation
  late AnimationController _spinCtrl;
  late Animation<double> _spinAnim;

  // Times shown on chips
  final String _firstTime = '3:09 pm';
  final String _secondTime = '2:09 pm';

  // ── Firebase uid — يُجلب تلقائياً مثل BloodGlucoseScreen ─────────────
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'unknown';

  // ── Translations ──────────────────────────────────────────────────────
  Map<String, String> get _t => _isArabic
      ? {
          'title': 'تفاصيل القياسات',
          'section': 'القياسات الأولى',
          'info': 'تم إدخال: لم يتم إدخال أي قياس بعد',
          'ph': 'أدخل القياس',
          'btn1': 'حفظ الاول',
          'btn2': 'حفظ الثاني',
          'ok1': 'تم حفظ القياس الأول بنجاح',
          'ok2': 'تم حفظ القياس الثاني بنجاح',
          'err1': 'من فضلك أدخل القياس الأول',
          'err2': 'من فضلك أدخل القياس الثاني',
          'langLbl': 'EN',
        }
      : {
          'title': 'Measurement Details',
          'section': 'First Measurements',
          'info': 'Input: No measurement entered yet',
          'ph': 'Enter measurement',
          'btn1': 'Save First',
          'btn2': 'Save Second',
          'ok1': 'First measurement saved successfully',
          'ok2': 'Second measurement saved successfully',
          'err1': 'Please enter the first measurement',
          'err2': 'Please enter the second measurement',
          'langLbl': 'ع',
        };

  // ── Lifecycle ─────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _spinAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _spinCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  // ── Toggle language ───────────────────────────────────────────────────
  void _toggleLang() {
    _spinCtrl.forward(from: 0);
    setState(() {
      _isArabic = !_isArabic;
      _showStatus = false;
    });
  }

  // ── Firebase: حفظ القياس ─────────────────────────────────────────────
  //  المسار:  users/{uid}/measurements/{auto-id}
  //  نفس الـ uid اللي بيستخدمه BloodGlucoseScreen في glucose_reminders
  Future<void> _saveToFirebase({
    required String type,
    required String value,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('measurements')
        .add({
          'uid': _uid,
          'type': type, // 'first' | 'second'
          'value': value,
          'language': _isArabic ? 'ar' : 'en',
          'timestamp': FieldValue.serverTimestamp(),
        });
  }

  Future<void> _save({required String type, required String value}) async {
    setState(() => _isLoading = true);
    try {
      await _saveToFirebase(type: type, value: value);
      setState(() {
        _showStatus = true;
        _statusMsg = type == 'first' ? _t['ok1']! : _t['ok2']!;
      });
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _saveFirst() {
    final v = _firstController.text.trim();
    if (v.isEmpty) {
      _showSnack(_t['err1']!);
      return;
    }
    _save(type: 'first', value: v);
  }

  void _saveSecond() {
    final v = _secondController.text.trim();
    if (v.isEmpty) {
      _showSnack(_t['err2']!);
      return;
    }
    _save(type: 'second', value: v);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textAlign: TextAlign.center),
        backgroundColor: const Color(0xFF1A8FE3),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _t['section']!,
                      textAlign: _isArabic ? TextAlign.right : TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildMeasurementRow(
                      time: _firstTime,
                      controller: _firstController,
                      hint: _t['ph']!,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _t['info']!,
                        textAlign: _isArabic ? TextAlign.right : TextAlign.left,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildMeasurementRow(
                      time: _secondTime,
                      controller: _secondController,
                      hint: _t['ph']!,
                    ),

                    const SizedBox(height: 30),

                    _buildSaveButton(label: _t['btn1']!, onTap: _saveFirst),
                    const SizedBox(height: 12),
                    _buildSaveButton(label: _t['btn2']!, onTap: _saveSecond),

                    const SizedBox(height: 24),

                    if (_isLoading)
                      const Center(child: CircularProgressIndicator()),

                    if (_showStatus && !_isLoading)
                      AnimatedOpacity(
                        opacity: 1.0,
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            _statusMsg,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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

  // ── Header — نفس تصميم BloodGlucoseScreen تماماً ─────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1A8FE3),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // يسار: سهم رجوع + كوكب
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
                    onTap: _toggleLang,
                    child: AnimatedBuilder(
                      animation: _spinAnim,
                      builder: (_, child) => Transform.rotate(
                        angle: _spinAnim.value * 2 * 3.14159,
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

              // وسط: عنوان
              Text(
                _t['title']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // يمين: لوجو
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
                    'images/measurement_details_screen.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.health_and_safety,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Measurement row ───────────────────────────────────────────────────
  Widget _buildMeasurementRow({
    required String time,
    required TextEditingController controller,
    required String hint,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFFE0E0E0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A8FE3),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            time,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  // ── Save button ───────────────────────────────────────────────────────
  Widget _buildSaveButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A8FE3),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A8FE3).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
