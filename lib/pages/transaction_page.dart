import 'package:catat_jajan/core/theme_data_custom.dart';
import 'package:catat_jajan/utils/helper.dart';
import 'package:catat_jajan/utils/formater.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:catat_jajan/models/database.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final AppDb database = AppDb.instance;

  bool isExpense = true;
  late int type;

  List<String> list = ["Makan dan Jajan", "transportasi", "nonton film"];

  late String dropDownValue = list.first;

  TextEditingController amountController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController detailController = TextEditingController();
  Category? selectedCategory;

  Future<List<Category>> getAllCategory(int type) async {
    return await database.getAllCategoryRepo(type);
  }

  Future insert(
    int amount,
    DateTime date,
    String nameDetail,
    int categoryId,
  ) async {
    DateTime now = DateTime.now();
    final row = await database
        .into(database.transactions)
        .insertReturning(
          TransactionsCompanion.insert(
            name: nameDetail,
            categoryId: categoryId,
            transactionDate: date,
            amount: amount,
            createdAt: now,
            updatedAt: now,
          ),
        );
    print(row.toString());
  }

  @override
  void initState() {
    super.initState();
    type = 2;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior:
          HitTestBehavior.translucent, // let taps pass through to children
      onTap: unfocus,
      child: Scaffold(
        appBar: AppBar(title: Text("Add Transaction")),
        body: SingleChildScrollView(
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                              type = (isExpense) ? 2 : 1;
                              selectedCategory = null;
                            });
                          },
                          inactiveTrackColor: Colors.green[200],
                          inactiveThumbColor: Colors.green,
                          activeThumbColor: Colors.red,
                        ),
                        Text(
                          isExpense ? "Expense" : "Income",
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  FormField(
                    initialValue: amountController.text,
                    validator: (value) {
                      if (value?.isEmpty == true) {
                        return 'Amount is required!';
                      }
                      return null;
                    },
                    builder: (field) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextFormField(
                        onChanged: (value) => field.didChange(value),
                        forceErrorText: field.errorText,
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          ThousandsFormatter(allowNegative: false),
                        ],
                        decoration: InputDecoration(
                          border: UnderlineInputBorder(),
                          labelText: "Amount",
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  FutureBuilder(
                    future: getAllCategory(type),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else {
                        if (snapshot.hasData) {
                          if (snapshot.data!.isNotEmpty) {
                            selectedCategory = (selectedCategory == null)
                                ? snapshot.data!.first
                                : selectedCategory;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: DropdownButtonFormField<Category>(
                                isExpanded: true,
                                initialValue: (selectedCategory == null)
                                    ? snapshot.data!.first
                                    : selectedCategory,
                                icon: Icon(Icons.arrow_downward),
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                  border: UnderlineInputBorder(),
                                ),
                                items: snapshot.data!.map((Category item) {
                                  return DropdownMenuItem<Category>(
                                    value: item,
                                    child: Text(item.name),
                                  );
                                }).toList(),
                                onChanged: (Category? value) {
                                  setState(() {
                                    selectedCategory = value;
                                  });
                                },
                              ),
                            );
                          } else {
                            return Center(child: Text("Data kosong"));
                          }
                        } else {
                          return Center(child: Text("Tidak ada data"));
                        }
                      }
                    },
                  ),
                  SizedBox(height: 20),
                  FormField(
                    initialValue: dateController.text,
                    validator: (value) {
                      if (value?.isEmpty == true) {
                        return 'Date is required!';
                      }
                      return null;
                    },
                    builder: (field) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextFormField(
                        forceErrorText: field.errorText,
                        readOnly: true,
                        controller: dateController,
                        decoration: InputDecoration(labelText: "Enter Date"),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate:
                                DateTime.tryParse(dateController.text) ??
                                DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );

                          if (pickedDate != null) {
                            String formattedDate = DateFormat(
                              "yyyy-MM-dd",
                            ).format(pickedDate);
                            dateController.text = formattedDate;
                            field.didChange(formattedDate);
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextFormField(
                      controller: detailController,
                      decoration: InputDecoration(
                        border: UnderlineInputBorder(),
                        labelText: "Detail",
                      ),
                    ),
                  ),
                  SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith((
                            states,
                          ) {
                            return ThemeDataCustom.primary;
                          }),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            insert(
                              intParse(amountController.text) ?? 0,
                              DateTime.parse(dateController.text),
                              detailController.text,
                              selectedCategory!.id,
                            );
                            Navigator.pop(context, true);
                          }
                        },
                        child: Text("Save"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
