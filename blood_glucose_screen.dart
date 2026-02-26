import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'measurement_details_screen.dart';

class BloodGlucoseScreen extends StatefulWidget {
  final bool isArabic;
  const BloodGlucoseScreen({super.key, this.isArabic = true});

  @override
  State<BloodGlucoseScreen> createState() => _BloodGlucoseScreenState();
}

class _BloodGlucoseScreenState extends State<BloodGlucoseScreen>
    with SingleTickerProviderStateMixin {
  TimeOfDay? _firstMeasurementTime;
  TimeOfDay? _secondMeasurementTime;
  late bool _isArabic;
  late AnimationController _animController;
  late Animation<double> _rotateAnim;

  String get _title => _isArabic ? 'قياسات السكر' : 'Blood Glucose';
  String get _enterTime =>
      _isArabic ? 'أدخل وقت إدخال القياسات' : 'Enter measurement time';
  String get _firstLabel => _isArabic ? 'القياسات الأولى' : 'First Measurement';
  String get _secondLabel =>
      _isArabic ? 'القياسات الثانية' : 'Second Measurement';
  String get _saveBtn => _isArabic ? 'حفظ' : 'Save';
  String get _snackMsg => _isArabic
      ? 'تم حفظ المواعيد وضبط التنبيهات بنجاح ✓'
      : 'Appointments saved and notifications set ✓';

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _isArabic = widget.isArabic;
    _firstMeasurementTime = const TimeOfDay(hour: 13, minute: 8);
    _secondMeasurementTime = const TimeOfDay(hour: 14, minute: 9);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _initNotifications();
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

  Future<void> _initNotifications() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {},
    );
  }

  Future<void> _scheduleNotification(
    TimeOfDay time,
    int id,
    String title,
    String body,
  ) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'blood_glucose_channel',
          'قياسات السكر',
          channelDescription: 'تنبيهات مواعيد قياس السكر',
          importance: Importance.max,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _pickTime(bool isFirst) async {
    final initial = isFirst ? _firstMeasurementTime! : _secondMeasurementTime!;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isFirst) {
          _firstMeasurementTime = picked;
        } else {
          _secondMeasurementTime = picked;
        }
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'am' : 'pm';
    return '$hour:$minute $period';
  }

  Future<void> _saveToFirebase(TimeOfDay time, String label) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final uid = user?.uid ?? 'unknown';

      await FirebaseFirestore.instance.collection('glucose_reminders').add({
        'uid': uid,
        'label': label,
        'hour': time.hour,
        'minute': time.minute,
        'language': _isArabic ? 'ar' : 'en',
        'scheduledTime':
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firebase save error: $e');
    }
  }

  Future<void> _saveAndSchedule() async {
    if (_firstMeasurementTime == null || _secondMeasurementTime == null) return;

    // ── حفظ في Firebase ──
    await _saveToFirebase(
      _firstMeasurementTime!,
      _isArabic ? 'القياس الأول' : 'First Measurement',
    );
    await _saveToFirebase(
      _secondMeasurementTime!,
      _isArabic ? 'القياس الثاني' : 'Second Measurement',
    );

    // ── ضبط المنبهات ──
    await _scheduleNotification(
      _firstMeasurementTime!,
      1,
      _isArabic ? 'تنبيه قياس السكر' : 'Blood Glucose Reminder',
      _isArabic
          ? 'حان وقت قياس السكر - القياس الأول'
          : 'Time for first blood glucose measurement',
    );

    await _scheduleNotification(
      _secondMeasurementTime!,
      2,
      _isArabic ? 'تنبيه قياس السكر' : 'Blood Glucose Reminder',
      _isArabic
          ? 'حان وقت قياس السكر - القياس الثاني'
          : 'Time for second blood glucose measurement',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _snackMsg,
            textAlign: TextAlign.center,
            textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          ),
          backgroundColor: const Color(0xFF1A8FE3),
          duration: const Duration(seconds: 2),
        ),
      );

      // ── الانتقال لشاشة تفاصيل القياسات ──
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MeasurementDetailsScreen()),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // ===== Header =====
            Container(
              width: double.infinity,
              color: const Color(0xFF1A8FE3),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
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

                      // وسط: عنوان
                      Text(
                        _title,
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
                            'images/blood_glucose_screen.jpg',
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
              ),
            ),

            // ===== Body =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 80),

                    Text(
                      _enterTime,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),

                    const SizedBox(height: 40),

                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        _firstLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF444444),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TimeButton(
                      time: _firstMeasurementTime != null
                          ? _formatTime(_firstMeasurementTime!)
                          : '--:-- --',
                      isActive: true,
                      onTap: () => _pickTime(true),
                    ),

                    const SizedBox(height: 14),

                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        _secondLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF444444),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TimeButton(
                      time: _secondMeasurementTime != null
                          ? _formatTime(_secondMeasurementTime!)
                          : '--:-- --',
                      isActive: false,
                      onTap: () => _pickTime(false),
                    ),

                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saveAndSchedule,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A8FE3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _saveBtn,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Widget زر الوقت ───
class _TimeButton extends StatelessWidget {
  final String time;
  final bool isActive;
  final VoidCallback onTap;

  const _TimeButton({
    required this.time,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A8FE3) : const Color(0xFFD0D0D0),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              time,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF555555),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.alarm,
              color: isActive ? Colors.white : const Color(0xFF555555),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
