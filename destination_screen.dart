import 'package:flutter/material.dart';

class DestinationScreen extends StatelessWidget {
  final String title;
  final String description;

  const DestinationScreen({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.deepOrange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            description,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
