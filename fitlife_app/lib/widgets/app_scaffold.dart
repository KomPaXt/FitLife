import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget child;

  const AppScaffold({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),

      appBar: AppBar(
        title: Text(title),
        centerTitle: false,
        backgroundColor: const Color(0xFFF8F5FF),
      ),

      body: SafeArea(
        child: child,
      ),
    );
  }
}