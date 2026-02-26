import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BloodScreen extends StatelessWidget {
  const BloodScreen({super.key});

  // ── تحديد حالة السكر ──
  Map<String, dynamic> _getStatus(double value) {
    if (value < 70) {
      return {
        'label_ar': 'سكرك واطي ⚠️',
        'label_en': 'Low Blood Sugar ⚠️',
        'color': Colors.red,
        'bg': const Color(0xFFFFEBEE),
        'icon': Icons.arrow_downward_rounded,
        'range': '< 70 mg/dL',
      };
    } else if (value <= 126) {
      return {
        'label_ar': 'سكرك طبيعي ✅',
        'label_en': 'Normal Blood Sugar ✅',
        'color': Colors.green,
        'bg': const Color(0xFFE8F5E9),
        'icon': Icons.check_circle_outline_rounded,
        'range': '70 - 126 mg/dL',
      };
    } else {
      return {
        'label_ar': 'سكرك عالي ⚠️',
        'label_en': 'High Blood Sugar ⚠️',
        'color': Colors.orange,
        'bg': const Color(0xFFFFFDE7),
        'icon': Icons.arrow_upward_rounded,
        'range': '> 126 mg/dL',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ الحل: نعرفهم جوه build مش كـ fields
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final String uid = auth.currentUser?.uid ?? "unknown_user";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'حالة السكر',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(
              "images/measurement_details_screen.jpg",
              width: 40,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.favorite, color: Colors.white, size: 30),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('users')
            .doc(uid)
            .collection('measurements')
            .orderBy('timestamp', descending: true)
            .limit(1)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.blue),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'لم يتم إدخال أي قياس بعد',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
          final double value = double.tryParse(data['value'].toString()) ?? 0.0;
          final String time = data['time'] ?? '';
          final status = _getStatus(value);

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── المربع الملون ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 40,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      color: status['bg'],
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: status['color'], width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: (status['color'] as Color).withValues(
                            alpha: 0.2,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(status['icon'], size: 64, color: status['color']),
                        const SizedBox(height: 16),
                        Text(
                          '${value.toStringAsFixed(0)} mg/dL',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: status['color'],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          status['label_ar'],
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: status['color'],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          status['range'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'آخر قياس: $time',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── جدول المستويات ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مستويات السكر:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _levelRow(Colors.green, 'طبيعي', '70 - 126 mg/dL'),
                        const SizedBox(height: 6),
                        _levelRow(Colors.red, 'واطي', '< 70 mg/dL'),
                        const SizedBox(height: 6),
                        _levelRow(Colors.orange, 'عالي', '> 126 mg/dL'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _levelRow(Color color, String label, String range) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(width: 8),
        Text(range, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}
