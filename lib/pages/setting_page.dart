import 'package:catat_jajan/pages/category_page.dart';
import 'package:flutter/material.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 10,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CategoryPage()),
                ),
                child: ListTile(
                  title: Text('Category', style: TextStyle(fontSize: 16)),
                  trailing: Icon(Icons.arrow_outward),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
