// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:catat_jajan/models/database.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  bool isExpense = true;

  int type = 2;

  TextEditingController categoryNameController = TextEditingController();

  final AppDb database = AppDb.instance;
  Future insert(String name, int type) async {
    DateTime now = DateTime.now();
    final row = await database
        .into(database.categories)
        .insertReturning(
          CategoriesCompanion.insert(
            name: name,
            type: type,
            createdAt: now,
            updatedAt: now,
          ),
        );
    print(row);
  }

  Future<List<Category>> getAllCategory(int type) async {
    return await database.getAllCategoryRepo(type);
  }

  Future update(int categoryId, String newName) async {
    return await database.updateCategoryRepo(categoryId, newName);
  }

  void openDialog(Category? category) {
    if (category != null) {
      categoryNameController.text = category.name;
    }

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SingleChildScrollView(
            child: Center(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      (isExpense)
                          ? (category != null ? "Edit Expense" : "Add Expense")
                          : (category != null ? "Edit Income" : "Add Income"),
                      style: TextStyle(
                        fontSize: 18,
                        color: (isExpense) ? Colors.red : Colors.green,
                      ),
                    ),
                    SizedBox(height: 10),
                    FormField(
                      initialValue: categoryNameController.text,
                      validator: (value) {
                        if (value?.isEmpty == true) {
                          return 'Name is required!';
                        }
                        return null;
                      },
                      builder: (field) => TextFormField(
                        onChanged: (value) => field.didChange(value),
                        forceErrorText: field.errorText,
                        controller: categoryNameController,
                        decoration: InputDecoration(
                          border: UnderlineInputBorder(),
                          hintText: "Name",
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          if (category == null) {
                            insert(
                              categoryNameController.text,
                              isExpense ? 2 : 1,
                            );
                          } else {
                            update(category.id, categoryNameController.text);
                          }
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pop('dialog');
                          setState(() {});
                          categoryNameController.clear();
                        }
                      },
                      child: Text("Save"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDelete(Category category) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'This will remove “${category.name}”. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.all<Color>(Colors.red),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Categories'), centerTitle: false),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Switch(
                    value: isExpense,
                    onChanged: (bool value) {
                      setState(() {
                        isExpense = value;
                        type = value ? 2 : 1;
                      });
                    },
                    inactiveTrackColor: Colors.green[200],
                    inactiveThumbColor: Colors.green,
                    activeThumbColor: Colors.red,
                  ),
                  IconButton(
                    onPressed: () {
                      openDialog(null);
                    },
                    icon: Icon(Icons.add),
                  ),
                ],
              ),
            ),
            FutureBuilder<List<Category>>(
              future: getAllCategory(type),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else {
                  if (snapshot.hasData) {
                    if (snapshot.data!.isNotEmpty) {
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: snapshot.data?.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Card(
                              elevation: 10,
                              child: ListTile(
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () async {
                                        final cat = snapshot.data![index];
                                        final ok = await _confirmDelete(cat);
                                        if (!ok) return;

                                        try {
                                          await database.deleteCategoryRepo(
                                            cat.id,
                                          );
                                          if (mounted) {
                                            setState(() {}); // refresh list
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Deleted "${cat.name}".',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          if (mounted) {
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
                                        }
                                      },
                                    ),
                                    SizedBox(width: 10),
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () {
                                        openDialog(snapshot.data![index]);
                                      },
                                    ),
                                  ],
                                ),
                                leading: Container(
                                  padding: EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: (isExpense)
                                      ? Icon(
                                          Icons.upload,
                                          color: Colors.redAccent[400],
                                        )
                                      : Icon(
                                          Icons.download,
                                          color: Colors.greenAccent[400],
                                        ),
                                ),
                                title: Text(snapshot.data![index].name),
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return Center(child: Text("No data"));
                    }
                  } else {
                    return Center(child: Text("No data"));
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
