import "package:flutter/material.dart";
import"package:advanced_todo_app/View/todo_app_ui.dart";

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const ToDoApp(),
    );
  }
}
