import 'package:flutter/material.dart';
import 'home_page.dart';


void main() {
  runApp(const GradeCalculatorApp());
}


class GradeCalculatorApp extends StatelessWidget {
  const GradeCalculatorApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Final Grade Calculator',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const GradeHomePage(),
    );
  }
}

