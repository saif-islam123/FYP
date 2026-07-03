import 'package:flutter/material.dart';

class AdviceCard extends StatelessWidget {
  final String advice;

  const AdviceCard({required this.advice});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text(advice, style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
