import 'package:flutter/material.dart';
import 'package:todo_list_app/screen/form_screen.dart';

import '../database/database_helper.dart';
import '../model/todo.dart';
import '../utilts/helper.dart';

class DetailScreen extends StatefulWidget {
  final int id;

  const DetailScreen({super.key, required this.id});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late DatabaseHelper dbHelper;
  bool isLoading = false;
  Todo? detailTodo;

  @override
  void initState() {
    super.initState();

    dbHelper = DatabaseHelper();
    getDetailTodo();
  }

  void getDetailTodo() async {
    isLoading = true;
    await dbHelper
        .getTodoById(widget.id)
        .then((value) {
          detailTodo = value;
        })
        .catchError((error) {
          Helper.showSnackBar(
            context,
            "Error saat menampilkan detail data, $error",
          );
        })
        .whenComplete(() {
          setState(() {
            isLoading = false;
          });
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Todo"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FormScreen(updateTodo: detailTodo)),
              );
            },
            icon: Icon(Icons.edit),
          ),
          IconButton(onPressed: showAlertConfirm, icon: Icon(Icons.delete)),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          detailTodo?.title ?? "no title",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      detailTodo?.isCompleted == true
                          ? Icon(Icons.check_circle, color: Colors.green)
                          : Icon(
                              Icons.do_not_disturb_on_rounded,
                              color: Colors.orange,
                            ),
                    ],
                  ),
                  Text(
                    "Kategori: ${detailTodo?.category}",
                    style: TextStyle(fontSize: 20),
                  ),
                  Text(
                    "Prioritas: ${detailTodo?.priority}",
                    style: TextStyle(fontSize: 20),
                  ),
                  Text(
                    "Hari: ${detailTodo?.days}",
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
            ),
    );
  }

  void showAlertConfirm() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (alertContext) {
        return AlertDialog(
          title: Text("Konfirmasi"),
          content: Text("Apakah anda yakin untuk menghapus data ini?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(alertContext);
              },
              child: Text("Batal"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(alertContext);
                actionDelete();
              },
              child: Text("Hapus"),
            ),
          ],
        );
      },
    );
  }

  void actionDelete() async {
    try {
      await dbHelper.deleteTodo(widget.id);
      Helper.showSnackBar(
        context,
        "Data berhasil dihapus",
        color: Colors.green,
      );

      Navigator.pop(context, Helper.NEED_REFRESH);
    } catch (exc) {
      Helper.showSnackBar(context, "Data gagal dihapus, $exc");
    }
  }
}
