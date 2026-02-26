import 'package:flutter/material.dart';

class MedicationReminderScreen extends StatelessWidget {
  const MedicationReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A8FE3),
        foregroundColor: Colors.white,
        title: const Text('تذكير الدواء'),
      ),
      body: const Center(
        child: Text('قريباً...'),
      ),
    );
  }
}