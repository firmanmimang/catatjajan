import 'package:catat_jajan/core/theme_data_custom.dart';
import 'package:catat_jajan/pages/main_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainPage(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: ThemeDataCustom.primary),
        fontFamily: 'Montserrat',
      ),
    );
  }
}
