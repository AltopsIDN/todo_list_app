import 'package:flutter/material.dart';
import 'package:todo_list_app/database/database_helper.dart';
import 'package:todo_list_app/screen/detail.screen.dart';
import 'package:todo_list_app/screen/form_screen.dart';
import 'package:todo_list_app/utilts/helper.dart';

import 'model/todo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late DatabaseHelper dbHelper;
  bool isLoading = false;
  List<Todo> listTodo = [];

  @override
  void initState() {
    super.initState();

    dbHelper = DatabaseHelper();
    getListTodo();
  }

  void getListTodo() async {
    isLoading = true;
    await dbHelper
        .getAllTodo()
        .then((value) {
          listTodo = value;
        })
        .catchError((error) {
          Helper.showSnackBar(context, "Error saat menampilkan data, $error");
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
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Todo List App"),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : listTodo.isEmpty
          ? Center(child: Text("Belum ada data"))
          : ListView.builder(
              itemCount: listTodo.length,
              itemBuilder: (context, index) {
                final todo = listTodo[index];
                return cardTodo(todo);
              },
            ),
      floatingActionButton: FloatingActionButton(
          onPressed: (){
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FormScreen())
            ).then((value){
              if (value == Helper.NEED_REFRESH){
                getListTodo();
              }
            });
          },
          child: Icon(Icons.add),
      ),
    );
  }
  Widget cardTodo(Todo todo){
    return GestureDetector(
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailScreen(id: todo.id ?? 0)),
        ).then((value){
          if (value == Helper.NEED_REFRESH){
            getListTodo();
          }
        });
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      todo.title,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  todo.isCompleted
                      ? Icon(Icons.check_circle, color: Colors.green)
                      : Icon(
                    Icons.do_not_disturb_on_rounded,
                    color: Colors.orange,
                  ),
                ],
              ),
              Text("Kategori: ${todo.category}", style: TextStyle(fontSize: 20)),
              Text("Prioritas: ${todo.priority}", style: TextStyle(fontSize: 20)),
              Text("Hari: ${todo.days}", style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

}
