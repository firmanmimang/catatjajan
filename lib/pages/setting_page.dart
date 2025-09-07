import 'package:catat_jajan/models/database.dart';
import 'package:catat_jajan/pages/category_page.dart';
import 'package:flutter/material.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final _db = AppDb.instance;
  int? _selectedCutOff; // local, to show immediate UI feedback

  int _daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lastDay = _daysInMonth(now);
    final days = List<int>.generate(lastDay, (i) => i + 1);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 10,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryPage()),
                ),
                child: const ListTile(
                  title: Text('Category', style: TextStyle(fontSize: 16)),
                  trailing: Icon(Icons.arrow_outward),
                ),
              ),
            ),

            // ---- Cut-off day dropdown ----
            Card(
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: StreamBuilder<CutOff?>(
                  stream: _db.watchCutOff(),
                  builder: (context, snapshot) {
                    // Current stored value
                    final stored = snapshot.data?.day;

                    // Clamp to this month’s last day if needed (e.g. 31 on Feb)
                    final effectiveStored = (stored == null)
                        ? null
                        : (stored > lastDay ? lastDay : stored);

                    // Effective selection (prefer local pending change)
                    final value = _selectedCutOff ?? effectiveStored ?? 1;

                    return DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue: days.contains(value) ? value : null,
                      decoration: const InputDecoration(
                        labelText: 'Cut-off day',
                        border: UnderlineInputBorder(),
                      ),
                      items: [
                        for (final d in days)
                          DropdownMenuItem<int>(
                            value: d,
                            child: Text(d.toString()),
                          ),
                      ],
                      onChanged: (v) async {
                        if (v == null) return;
                        setState(() => _selectedCutOff = v);
                        await _db.upsertCutOff(v); // insert or update id=1
                        // Optional feedback:
                        // ScaffoldMessenger.of(context).showSnackBar(
                        //   SnackBar(content: Text('Saved cut-off: $v')),
                        // );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
