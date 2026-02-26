import 'package:flutter/material.dart';

class PharmacyScreen extends StatelessWidget {
  const PharmacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE74C3C),
        foregroundColor: Colors.white,
        title: const Text('الصيدلية'),
      ),
      body: const Center(
        child: Text('قريباً...'),
      ),
    );
  }
}