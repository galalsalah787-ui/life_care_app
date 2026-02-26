import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'pressure_screen2.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {},
  );
}

Future<void> scheduleBloodPressureAlarm({
  required TimeOfDay time,
  required String language,
}) async {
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

  await FirebaseFirestore.instance.collection('pressure_reminders').add({
    'hour': time.hour,
    'minute': time.minute,
    'scheduledAt': Timestamp.fromDate(scheduledDate),
    'language': language,
    'createdAt': FieldValue.serverTimestamp(),
  });

  await flutterLocalNotificationsPlugin.periodicallyShow(
    0,
    language == 'ar' ? '⏰ قياس الضغط' : '⏰ Blood Pressure Check',
    language == 'ar'
        ? 'حان وقت قياس ضغط الدم!'
        : 'Time to measure your blood pressure!',
    RepeatInterval.daily,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'blood_pressure_channel',
        'Blood Pressure Reminder',
        channelDescription: 'Blood pressure measurement reminders',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  );
}

class PressureMeasurementScreen extends StatefulWidget {
  const PressureMeasurementScreen({super.key});

  @override
  State<PressureMeasurementScreen> createState() =>
      _PressureMeasurementScreenState();
}

class _PressureMeasurementScreenState extends State<PressureMeasurementScreen>
    with SingleTickerProviderStateMixin {
  String _language = 'ar';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 7, minute: 0);

  String _t(String ar, String en) => _language == 'ar' ? ar : en;

  void _toggleLanguage() {
    setState(() {
      _language = _language == 'ar' ? 'en' : 'ar';
    });
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Directionality(
          textDirection: _language == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF3A7BF7),
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Color(0xFF2C2C54),
              ),
              timePickerTheme: TimePickerThemeData(
                backgroundColor: Colors.white,
                hourMinuteShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                dayPeriodBorderSide: const BorderSide(color: Color(0xFF3A7BF7)),
                dayPeriodColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? const Color(0xFF3A7BF7)
                      : Colors.transparent,
                ),
                dayPeriodTextColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? Colors.white
                      : const Color(0xFF3A7BF7),
                ),
                dialHandColor: const Color(0xFF3A7BF7),
                dialBackgroundColor: const Color(0xFFF0F4FF),
                hourMinuteColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? const Color(0xFFE8EEFF)
                      : const Color(0xFFF5F5F5),
                ),
                hourMinuteTextColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? const Color(0xFF3A7BF7)
                      : const Color(0xFF2C2C54),
                ),
                entryModeIconColor: const Color(0xFF3A7BF7),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _onConfirm() async {
    try {
      await scheduleBloodPressureAlarm(
        time: _selectedTime,
        language: _language,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              '✅ تم جدولة منبه الضغط على ${_selectedTime.format(context)}',
              '✅ Blood pressure alarm set for ${_selectedTime.format(context)}',
            ),
          ),
          backgroundColor: const Color(0xFF3A7BF7),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          // ✅ صح
          builder: (_) => PressureScreen2(
            scheduledTime: _selectedTime,
            language: _language,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('حدث خطأ: $e', 'Error: $e')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Image.asset(
                        'images/pressure_measurement.jpg',
                        height: 110,
                        width: 110,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 110,
                            width: 110,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE8EEFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.monitor_heart,
                              color: Color(0xFF3A7BF7),
                              size: 55,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildTimeCard(),
                    const SizedBox(height: 32),
                    _buildActionButtons(),
                    const SizedBox(height: 24),
                    _buildInfoCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 20,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3A7BF7), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: _language == 'ar' ? null : 0,
            left: _language == 'ar' ? 0 : null,
            child: IconButton(
              icon: Icon(
                _language == 'ar'
                    ? Icons.arrow_forward_ios
                    : Icons.arrow_back_ios,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Text(
            _t('قياس الضغط', 'Blood Pressure'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          Positioned(
            left: _language == 'ar' ? null : 0,
            right: _language == 'ar' ? 0 : null,
            child: GestureDetector(
              onTap: _toggleLanguage,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Container(
                  key: ValueKey(_language),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _language == 'ar' ? '🌍' : '🌎',
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FF),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A7BF7).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('اختر الوقت', 'Select time'),
            style: const TextStyle(
              color: Color(0xFF8891A4),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickTime,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EEFF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _selectedTime.hour.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: Color(0xFF3A7BF7),
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    ':',
                    style: TextStyle(
                      color: Color(0xFF2C2C54),
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _selectedTime.minute.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: Color(0xFF2C2C54),
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  children: [
                    _buildAmPmButton(
                      'AM',
                      _selectedTime.period == DayPeriod.am,
                    ),
                    const SizedBox(height: 4),
                    _buildAmPmButton(
                      'PM',
                      _selectedTime.period == DayPeriod.pm,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time_rounded, size: 18),
              label: Text(_t('تعديل الوقت', 'Edit Time')),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF3A7BF7),
                side: const BorderSide(color: Color(0xFF3A7BF7)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmPmButton(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        final hour = _selectedTime.hour;
        int newHour;
        if (label == 'AM' && hour >= 12) {
          newHour = hour - 12;
        } else if (label == 'PM' && hour < 12) {
          newHour = hour + 12;
        } else {
          return;
        }
        setState(() {
          _selectedTime = TimeOfDay(
            hour: newHour,
            minute: _selectedTime.minute,
          );
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 38,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3A7BF7) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF3A7BF7), width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF3A7BF7),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF3A7BF7),
              side: const BorderSide(color: Color(0xFF3A7BF7), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _t('إلغاء', 'Cancel'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3A7BF7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _t('تأكيد', 'OK'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3A7BF7).withValues(alpha: 0.08),
            const Color(0xFF2563EB).withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF3A7BF7).withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF3A7BF7).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF3A7BF7),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('تذكير يومي', 'Daily Reminder'),
                  style: const TextStyle(
                    color: Color(0xFF2C2C54),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _t(
                    'سيتم تنبيهك يومياً في الوقت المحدد لقياس ضغط الدم',
                    'You will be reminded daily at the set time to measure your blood pressure',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF8891A4),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
