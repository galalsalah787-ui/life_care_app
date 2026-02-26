import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ───────────────────────────────────────────────────────────────
// 2) شاشة السجل — PressureScreen
// ───────────────────────────────────────────────────────────────
class PressureScreen extends StatelessWidget {
  final bool isArabic;
  const PressureScreen({super.key, required this.isArabic});

  Color _bpColor(int sys, int dia) {
    if (sys < 120 && dia < 85) return Colors.green;
    if (sys < 130 && dia < 80) return const Color.fromARGB(255, 183, 34, 11);
    if (sys < 90 && dia < 60) {
      return const Color.fromARGB(255, 232, 236, 9); // ✅ || → &&
    }
    return Colors.red;
  }

  String _bpLabel(int sys, int dia) {
    if (sys < 120 && dia < 80) {
      return isArabic ? 'طبيعي' : 'Normal';
    }
    if (sys < 130 && dia < 80) {
      return isArabic ? 'مرتفع قليلاً' : 'Elevated';
    }
    if (sys < 140 && dia < 90) {
      // ✅ || → && + أضفت {}
      return isArabic ? 'ضغط مرتفع 1' : 'High BP Stage 1';
    }
    return isArabic ? 'ضغط مرتفع 2' : 'High BP Stage 2';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E90FF),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            isArabic ? 'سجل قياسات الضغط' : 'Blood Pressure History',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: uid.isEmpty
            ? Center(
                child: Text(
                  isArabic ? 'يرجى تسجيل الدخول أولاً' : 'Please login first',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('blood_pressure')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1E90FF),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 72,
                            color: const Color(
                              0xFF1E90FF,
                            ).withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isArabic
                                ? 'لا توجد قياسات بعد'
                                : 'No measurements yet',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      final sys = (data['systolic'] as int?) ?? 0;
                      final dia = (data['diastolic'] as int?) ?? 0;
                      final ts = data['time'] as Timestamp?;
                      final dt = ts?.toDate() ?? DateTime.now();

                      final h = dt.hour == 0
                          ? 12
                          : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
                      final min = dt.minute.toString().padLeft(2, '0');
                      final period = dt.hour >= 12
                          ? (isArabic ? 'م' : 'PM')
                          : (isArabic ? 'ص' : 'AM');
                      final timeStr = '$h:$min $period';
                      final dateStr = '${dt.day}/${dt.month}/${dt.year}';
                      final color = _bpColor(sys, dia);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: color.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color.withValues(alpha: 0.08),
                                border: Border.all(color: color, width: 2),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$sys',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                  Container(height: 1, width: 30, color: color),
                                  Text(
                                    '$dia',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$sys / $dia mmHg',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _bpLabel(sys, dia),
                                      style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  timeStr,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  dateStr,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text(
                                      isArabic ? 'حذف القياس؟' : 'Delete?',
                                    ),
                                    content: Text(
                                      isArabic
                                          ? 'هل تريد حذف هذا القياس؟'
                                          : 'Are you sure?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: Text(
                                          isArabic ? 'إلغاء' : 'Cancel',
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: Text(
                                          isArabic ? 'حذف' : 'Delete',
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(uid)
                                      .collection('blood_pressure')
                                      .doc(docs[i].id)
                                      .delete();
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────
// 1) شاشة الإدخال — PressureScreen2
// ✅ تم إضافة scheduledTime و language كـ parameters اختيارية
// ───────────────────────────────────────────────────────────────
class PressureScreen2 extends StatefulWidget {
  final TimeOfDay? scheduledTime;
  final String? language;

  const PressureScreen2({super.key, this.scheduledTime, this.language});

  @override
  State<PressureScreen2> createState() => _PressureScreen2State();
}

class _PressureScreen2State extends State<PressureScreen2> {
  late bool _isArabic;
  late TimeOfDay _selectedTime;
  int _systolic = 120;
  int _diastolic = 85;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isArabic = (widget.language == 'ar');
    _selectedTime = widget.scheduledTime ?? TimeOfDay.now();
  }

  String get _title => _isArabic ? 'قياس الضغط' : 'Blood Pressure';
  String get _enterMeasurement =>
      _isArabic ? 'ادخل قياسك' : 'Enter your measurement';
  String get _saveLabel => _isArabic ? 'حفظ' : 'Save';

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am
        ? (_isArabic ? 'ص' : 'AM')
        : (_isArabic ? 'م' : 'PM');
    return '$hour:$minute $period';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _showBPPicker() async {
    int tempSys = _systolic;
    int tempDia = _diastolic;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            _isArabic ? 'اختر القياس' : 'Select Measurement',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildWheel(
                label: _isArabic ? 'الانقباضي' : 'Systolic',
                min: 60,
                count: 141,
                initial: tempSys - 60,
                onChanged: (i) => setS(() => tempSys = 60 + i),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '/',
                  style: TextStyle(
                    fontSize: 30,
                    color: Colors.grey[400],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildWheel(
                label: _isArabic ? 'الانبساطي' : 'Diastolic',
                min: 40,
                count: 101,
                initial: tempDia - 40,
                onChanged: (i) => setS(() => tempDia = 40 + i),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                _isArabic ? 'إلغاء' : 'Cancel',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E90FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                setState(() {
                  _systolic = tempSys;
                  _diastolic = tempDia;
                });
                Navigator.pop(ctx);
              },
              child: Text(
                _isArabic ? 'تأكيد' : 'Confirm',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWheel({
    required String label,
    required int min,
    required int count,
    required int initial,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        SizedBox(
          height: 160,
          width: 80,
          child: ListWheelScrollView.useDelegate(
            itemExtent: 42,
            perspective: 0.003,
            diameterRatio: 1.4,
            physics: const FixedExtentScrollPhysics(),
            controller: FixedExtentScrollController(initialItem: initial),
            onSelectedItemChanged: onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: count,
              builder: (ctx, i) => Center(
                child: Text(
                  '${min + i}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
      final now = DateTime.now();
      final measurementTime = DateTime(
        now.year,
        now.month,
        now.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('blood_pressure')
          .add({
            'systolic': _systolic,
            'diastolic': _diastolic,
            'time': Timestamp.fromDate(measurementTime),
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PressureScreen(isArabic: _isArabic)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isArabic
                ? 'خطأ أثناء الحفظ، حاول مجدداً'
                : 'Error saving, please try again',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E90FF),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            GestureDetector(
              onTap: () => setState(() => _isArabic = !_isArabic),
              child: Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/pressure_screen2.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.language,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _isArabic ? 'EN' : 'AR',
                          style: const TextStyle(
                            color: Color(0xFF1E90FF),
                            fontSize: 8,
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
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _enterMeasurement,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E90FF),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF1E90FF,
                            ).withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        _formatTime(_selectedTime),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: _showBPPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '$_systolic / $_diastolic',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E90FF),
                    disabledBackgroundColor: const Color(
                      0xFF1E90FF,
                    ).withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                    shadowColor: const Color(0xFF1E90FF).withValues(alpha: 0.4),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          _saveLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
