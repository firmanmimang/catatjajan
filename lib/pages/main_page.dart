import 'package:calendar_appbar/calendar_appbar.dart';
import 'package:catat_jajan/core/theme_data_custom.dart';
import 'package:catat_jajan/pages/setting_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:catat_jajan/pages/home_page.dart';
import 'package:catat_jajan/pages/transaction_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late DateTime selectedDate;
  late List<Widget> _children;
  late int _currentIndex;

  @override
  void initState() {
    updateView(0, DateTime.now());
    super.initState();
  }

  void updateView(int index, DateTime? date) {
    setState(() {
      if (date != null) {
        selectedDate = DateTime.parse(DateFormat('yyyy-MM-dd').format(date));
      }
      _currentIndex = index;
      _children = [HomePage(selectedDate: selectedDate), SettingPage()];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (_currentIndex == 0)
          ? CalendarAppBar(
              accent: ThemeDataCustom.accentDarker,
              locale: 'id',
              backButton: false,
              firstDate: DateTime.now().subtract(Duration(days: 140)),
              lastDate: DateTime.now(),
              onDateChanged: (value) {
                setState(() {
                  selectedDate = value;
                  updateView(0, selectedDate);
                });
              },
            )
          : PreferredSize(
              preferredSize: Size.fromHeight(100),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 36,
                ),
                child: Text(
                  "Setting",
                  style: GoogleFonts.montserrat(fontSize: 20),
                ),
              ),
            ),
      body: _children[_currentIndex],
      floatingActionButton: Visibility(
        visible: true,
        child: FloatingActionButton(
          onPressed: () {
            Navigator.of(context)
                .push(
                  MaterialPageRoute(builder: (context) => TransactionPage()),
                )
                .then((value) {
                  setState(() {});
                });
          },
          backgroundColor: ThemeDataCustom.primary,
          child: Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: () {
                updateView(0, DateTime.now());
              },
              icon: _currentIndex == 0
                  ? Icon(Icons.home)
                  : Icon(Icons.home_outlined),
            ),
            SizedBox(width: 20),
            IconButton(
              onPressed: () {
                updateView(1, null);
              },
              icon: _currentIndex == 1
                  ? Icon(Icons.settings)
                  : Icon(Icons.settings_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
