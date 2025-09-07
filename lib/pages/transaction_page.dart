import 'package:catat_jajan/utils/helper.dart';
import 'package:catat_jajan/utils/formater.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:catat_jajan/models/database.dart';
// import your ThousandsFormatter + intParse helpers

class TransactionPage extends StatefulWidget {
  final int? id; // if not null => edit
  const TransactionPage({super.key, this.id});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final AppDb database = AppDb.instance;

  bool isExpense = true;
  late int type; // 1 income, 2 expense

  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final detailController = TextEditingController();
  Category? selectedCategory;

  bool _loading = false;
  bool get _editing => widget.id != null;

  @override
  void initState() {
    super.initState();
    type = 2; // default to Expense
    if (_editing) {
      _loadForEdit(widget.id!);
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    dateController.dispose();
    detailController.dispose();
    super.dispose();
  }

  Future<void> _loadForEdit(int id) async {
    setState(() => _loading = true);

    // Get transaction row
    final tx = await (database.select(
      database.transactions,
    )..where((t) => t.id.equals(id))).getSingle();

    // Get its category to know type (1 income / 2 expense)
    final cat = await (database.select(
      database.categories,
    )..where((c) => c.id.equals(tx.categoryId))).getSingle();

    // Prefill controllers
    detailController.text = tx.name;

    // format amount with thousands (simple: let formatter reformat it by assigning digits only)
    amountController.text = tx.amount.toString();

    // date
    dateController.text = DateFormat('yyyy-MM-dd').format(tx.transactionDate);

    // set type & switch position
    isExpense = (cat.type == 2);
    type = cat.type;

    // set selected category
    selectedCategory = cat;

    setState(() => _loading = false);
  }

  Future<List<Category>> _getAllCategory(int type) =>
      database.getAllCategoryRepo(type);

  Future<void> _insert(
    int amount,
    DateTime date,
    String nameDetail,
    int categoryId,
  ) async {
    final now = DateTime.now();
    await database
        .into(database.transactions)
        .insertReturning(
          TransactionsCompanion.insert(
            name: nameDetail,
            categoryId: categoryId,
            transactionDate: date,
            amount: amount,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> _update(
    int id,
    int amount,
    DateTime date,
    String nameDetail,
    int categoryId,
  ) async {
    await (database.update(
      database.transactions,
    )..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        name: Value(nameDetail),
        categoryId: Value(categoryId),
        amount: Value(amount),
        transactionDate: Value(date),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  void _unfocus() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    final title = _editing ? 'Edit Transaction' : 'Add Transaction';

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _unfocus,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: SafeArea(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // type switch
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            spacing: 10,
                            children: [
                              Switch(
                                value: isExpense,
                                onChanged: (bool value) {
                                  setState(() {
                                    isExpense = value;
                                    type = value ? 2 : 1;
                                    selectedCategory = null; // force re-pick
                                  });
                                },
                                inactiveTrackColor: Colors.green[200],
                                inactiveThumbColor: Colors.green,
                                activeThumbColor: Colors.red,
                              ),
                              Text(
                                isExpense ? "Expense" : "Income",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // amount
                        FormField(
                          initialValue: amountController.text,
                          validator: (value) => (value?.isEmpty ?? true)
                              ? 'Amount is required!'
                              : null,
                          builder: (field) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextFormField(
                              onChanged: (v) => field.didChange(v),
                              forceErrorText: field.errorText,
                              controller: amountController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                ThousandsFormatter(allowNegative: false),
                              ],
                              decoration: const InputDecoration(
                                border: UnderlineInputBorder(),
                                labelText: "Amount",
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // category
                        FutureBuilder<List<Category>>(
                          future: _getAllCategory(type),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            final items = snapshot.data ?? const <Category>[];
                            if (items.isEmpty) {
                              return const Center(child: Text("No categories"));
                            }

                            // Ensure selectedCategory is part of current list; otherwise pick first.
                            final selected =
                                items
                                    .where((e) => e.id == selectedCategory?.id)
                                    .isNotEmpty
                                ? selectedCategory
                                : items.first;
                            selectedCategory = selected;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: DropdownButtonFormField<Category>(
                                isExpanded: true,
                                value: selected,
                                icon: const Icon(Icons.arrow_downward),
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                  border: UnderlineInputBorder(),
                                ),
                                items: [
                                  for (final item in items)
                                    DropdownMenuItem<Category>(
                                      value: item,
                                      child: Text(item.name),
                                    ),
                                ],
                                onChanged: (Category? value) {
                                  setState(() => selectedCategory = value);
                                },
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // date
                        FormField(
                          initialValue: dateController.text,
                          validator: (value) => (value?.isEmpty ?? true)
                              ? 'Date is required!'
                              : null,
                          builder: (field) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextFormField(
                              forceErrorText: field.errorText,
                              readOnly: true,
                              controller: dateController,
                              decoration: const InputDecoration(
                                labelText: "Enter Date",
                              ),
                              onTap: () async {
                                final initial =
                                    DateTime.tryParse(dateController.text) ??
                                    DateTime.now();
                                final pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: initial,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (pickedDate != null) {
                                  final formatted = DateFormat(
                                    "yyyy-MM-dd",
                                  ).format(pickedDate);
                                  dateController.text = formatted;
                                  field.didChange(formatted);
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // detail
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextFormField(
                            controller: detailController,
                            decoration: const InputDecoration(
                              border: UnderlineInputBorder(),
                              labelText: "Detail",
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // save/update
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (!_formKey.currentState!.validate()) return;
                                final amount =
                                    intParse(amountController.text) ?? 0;
                                final date = DateTime.parse(
                                  dateController.text,
                                );
                                final name = detailController.text;
                                final catId = selectedCategory!.id;

                                if (_editing) {
                                  await _update(
                                    widget.id!,
                                    amount,
                                    date,
                                    name,
                                    catId,
                                  );
                                } else {
                                  await _insert(amount, date, name, catId);
                                }
                                if (!mounted) return;
                                Navigator.pop(context, true);
                              },
                              child: Text(_editing ? "Update" : "Save"),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
