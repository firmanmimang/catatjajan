// ignore_for_file: use_build_context_synchronously

import 'package:catat_jajan/models/cycle_totals.dart';
import 'package:catat_jajan/pages/transaction_page.dart';
import 'package:catat_jajan/utils/helper.dart';
import 'package:catat_jajan/widgets/modal.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:catat_jajan/models/database.dart';
import 'package:catat_jajan/models/transaction_with_category.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  final DateTime selectedDate;
  const HomePage({super.key, required this.selectedDate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _db = AppDb.instance;
  final _rp = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp. ',
    decimalDigits: 0,
  );

  Widget incomeExpenseCard() {
    return StreamBuilder<CutOff?>(
      stream: _db.watchCutOff(),
      builder: (context, cutSnap) {
        final cutDay = (cutSnap.data?.day ?? 1);
        final range = currentCycle(cutDay, DateTime.now());

        return StreamBuilder<CycleTotals>(
          stream: _db.watchCycleTotals(range.start, range.endExclusive),
          builder: (context, totSnap) {
            final income = totSnap.data?.income ?? 0;
            final expense = totSnap.data?.expense ?? 0;
            final remaining = income - expense;
            final remainingColor = remaining >= 0
                ? Colors.green
                : Colors.redAccent;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---- Income & Expense (original row) ----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Income
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.download,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Income',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _rp.format(income),
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Expense
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.upload,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Expense',
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _rp.format(expense),
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // ---- Divider ----
                    const SizedBox(height: 16),
                    Divider(color: Colors.white.withOpacity(0.2), height: 1),
                    const SizedBox(height: 12),

                    // ---- Cash Remaining ----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet,
                                color: remainingColor,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Text(
                              'Cash Remaining',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _rp.format(remaining),
                          style: GoogleFonts.montserrat(
                            color: remainingColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // INCOME OUTCOME
            incomeExpenseCard(),
            // TEXT TRANSACTION
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                "Transactions",
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // LIST TRANSACTION
            StreamBuilder<List<TransactionWithCategory>>(
              stream: _db.getTransactionByDateRepo(widget.selectedDate),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else {
                  if (snapshot.hasData) {
                    if (snapshot.data!.isNotEmpty) {
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Card(
                              elevation: 10,
                              child: ListTile(
                                contentPadding: EdgeInsets.only(
                                  left: 16,
                                  right: 8,
                                ),
                                leading: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child:
                                      snapshot.data![index].category.type == 1
                                      ? const Icon(
                                          Icons.download,
                                          color: Colors.green,
                                        )
                                      : const Icon(
                                          Icons.upload,
                                          color: Colors.red,
                                        ),
                                ),
                                title: Text(
                                  _rp.format(
                                    snapshot.data![index].transaction.amount,
                                  ),
                                ),
                                subtitle: Text(
                                  "${snapshot.data![index].category.name} (${snapshot.data![index].transaction.name})",
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      padding: EdgeInsets.all(0),
                                      icon: Icon(Icons.delete),
                                      onPressed: () async {
                                        // optional confirm
                                        final ok = await confirmDelete(
                                          context,
                                          snapshot
                                              .data![index]
                                              .transaction
                                              .name,
                                        );
                                        if (!ok) return;

                                        try {
                                          await _db.deleteTransactionRepo(
                                            snapshot
                                                .data![index]
                                                .transaction
                                                .id,
                                          );
                                          if (!mounted) return;
                                          setState(() {});
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Transaction deleted',
                                              ),
                                            ),
                                          );
                                        } catch (e) {
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Failed to delete: $e',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      padding: EdgeInsets.all(0),
                                      icon: Icon(Icons.edit),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TransactionPage(
                                                  id: snapshot
                                                      .data![index]
                                                      .transaction
                                                      .id,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return Center(child: Text("Data transaksi masih kosong"));
                    }
                  } else {
                    return Center(child: Text("Tidak ada data"));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
