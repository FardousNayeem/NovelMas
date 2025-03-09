import 'package:flutter/material.dart';
import 'package:INovel/home.dart';
void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'INovel',
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}


