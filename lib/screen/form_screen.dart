import 'package:flutter/material.dart';
import 'package:todo_list_app/database/database_helper.dart';
import 'package:todo_list_app/main.dart';
import 'package:todo_list_app/model/todo.dart';

import '../utilts/helper.dart';

class FormScreen extends StatefulWidget {
  final Todo? updateTodo;

  const FormScreen({super.key, this.updateTodo});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  String? title;
  String? selectedCategory;
  String? selectedPriority;
  List<String> selectedDays = [];
  bool isCompleted = false;

  List<String> categories = ["Pekerjaan", "Pribadi", "Lainnya"];
  List<String> priorities = ["Tinggi", "Sedang", "Rendah"];
  List<String> days = [
    "Senin",
    "Selasa",
    "Rabu",
    "Kamis",
    "Jumat",
    "Sabtu",
    "Minggu",
  ];

  final formKey = GlobalKey<FormState>();

  late DatabaseHelper dbHelper;

  @override
  void initState() {
    super.initState();

    dbHelper = DatabaseHelper();

    if (widget.updateTodo != null) {
      title = widget.updateTodo?.title;
      selectedCategory = widget.updateTodo?.category;
      selectedPriority = widget.updateTodo?.priority;
      selectedDays = widget.updateTodo?.days.split(",") ?? [];
      isCompleted = widget.updateTodo?.isCompleted ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.updateTodo != null ? "Update Todo" : "Insert Todo"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Judul"),
                TextFormField(
                  initialValue: title,
                  decoration: InputDecoration(hintText: "Masukkan judul"),
                  onChanged: (value) {
                    title = value;
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Judul tidak boleh kosong";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8),
                Text("Kategori"),
                DropdownButtonFormField(
                  initialValue: selectedCategory,
                  hint: Text("Pilih kategori"),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (onSelected) {
                    setState(() {
                      selectedCategory = onSelected;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return "Kategori belum dipilih";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 8),
                Text("Prioritas"),
                Row(
                  children: priorities.map((priority) {
                    return Flexible(
                      child: RadioMenuButton(
                        value: priority,
                        groupValue: selectedPriority,
                        onChanged: (onSelected) {
                          setState(() {
                            selectedPriority = onSelected;
                          });
                        },
                        child: Text(priority),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 8),
                Text("Hari"),
                Wrap(
                  children: days.map((day) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CheckboxMenuButton(
                          value: selectedDays.contains(day),
                          onChanged: (isSelected) {
                            setState(() {
                              if (isSelected == true) {
                                selectedDays.add(day);
                              } else {
                                selectedDays.remove(day);
                              }
                            });
                          },
                          child: Text(day),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                SizedBox(height: 8),
                Text("Sudah Selesai"),
                Switch(
                  value: isCompleted,
                  onChanged: (value) {
                    setState(() {
                      isCompleted = value;
                    });
                  },
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (formKey.currentState!.validate() &&
                          selectedPriority != null &&
                          selectedDays.isNotEmpty) {
                        widget.updateTodo != null
                            ? actionUpdate()
                            : actionInsert();
                      } else {
                        Helper.showSnackBar(
                          context,
                          "Ada yang belum diisi, silahkan lengkapi",
                          color: Colors.grey.shade800,
                        );
                      }
                    },
                    child: Text("Submit"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> actionInsert() async {
    final todo = Todo(
      title: title!,
      category: selectedCategory!,
      priority: selectedPriority!,
      days: selectedDays.join(","),
      isCompleted: isCompleted,
      createdTime: DateTime.now(),
    );

    try {
      await dbHelper.insertTodo(todo);
      Helper.showSnackBar(
        context,
        "Insert Data Completed",
        color: Colors.green,
      );

      Navigator.pop(context, Helper.NEED_REFRESH);
    } catch (exc) {
      Helper.showSnackBar(context, "Insert data gagal, $exc");
    }
  }

  void actionUpdate() async {
    final todo = Todo(
      id: widget.updateTodo?.id,
      title: title!,
      category: selectedCategory!,
      priority: selectedPriority!,
      days: selectedDays.join(","),
      isCompleted: isCompleted,
      createdTime: DateTime.now(),
    );

    try {
      await dbHelper.updateTodo(todo);
      Helper.showSnackBar(
        context,
        "Update data berhasil",
        color: Colors.green,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MyHomePage()),
        (route) => false
      );
    } catch (exc) {
      Helper.showSnackBar(context, "Update data gagal, $exc");
    }
  }
}
