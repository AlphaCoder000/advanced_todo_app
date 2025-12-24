import "dart:developer";

import "package:flutter/material.dart";
import "package:advanced_todo_app/Model/todo_model.dart";
import "package:advanced_todo_app/Model/database.dart";
import "package:flutter_svg/svg.dart";
import "package:google_fonts/google_fonts.dart";
import "package:intl/intl.dart";

class ToDoApp extends StatefulWidget {
  const ToDoApp({super.key});

  @override
  State createState() => ToDoAppState();
}

class ToDoAppState extends State {
  //controllers
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  //cards list
  List<ToDoModel> todoCardsList = [];

  //color list
  List<Color> colorList = [
    Color.fromRGBO(250, 232, 232, 1),
    Color.fromRGBO(232, 237, 250, 1),
    Color.fromRGBO(250, 249, 232, 1),
    Color.fromRGBO(250, 232, 249, 1),
  ];

  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    List<Map> cardList = await ToDoDatabase().getToDoItems();
    log("CARD LIST: $cardList");
    for (var element in cardList) {
      todoCardsList.add(
        ToDoModel(
          date: element['date'],
          description: element['description'],
          title: element['title'],
          id: element['id'],
        ),
      );
    }
    setState(() {});
    //log("TODO LIST: $todoCardsList");
    //log("TODO LIST LENGTH: ${todoCardsList.length}");
  }

  void clearController() {
    titleController.clear();
    descriptionController.clear();
    dateController.clear();
  }

  void submit(bool doEdit, [ToDoModel? obj]) {
    if (titleController.text.isNotEmpty &&
        descriptionController.text.isNotEmpty &&
        dateController.text.isNotEmpty) {
      if (doEdit) {
        ///EDIT
        obj!.title = titleController.text;
        obj.description = descriptionController.text;
        obj.date = dateController.text;

        Map<String, dynamic> mapObj = {
          'title': obj.title,
          'description': obj.description,
          'date': obj.date,
          'id': obj.id,
        };
        ToDoDatabase().updateToDoItem(mapObj);
      } else {
        //ADD
        todoCardsList.add(
          ToDoModel(
            date: dateController.text,
            title: titleController.text,
            description: descriptionController.text,
          ),
        );

        Map<String, dynamic> dataMap = {
          'title': titleController.text,
          'description': descriptionController.text,
          'date': dateController.text,
        };

        ToDoDatabase().insertToDoItem(dataMap);
      }
      clearController();
      Navigator.of(context).pop();
      setState(() {});
    }
  }

  void showBottomSheet(bool doEdit, [ToDoModel? obj]) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Create To-Do Task",
                  style: GoogleFonts.quicksand(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),

            Text(
              "Title",
              style: GoogleFonts.quicksand(
                fontSize: 18,
                color: Color.fromRGBO(2, 167, 177, 1),
              ),
            ),
            //Title
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Color.fromRGBO(2, 167, 177, 1)),
                ),
              ),
            ),
            SizedBox(height: 10),

            Text(
              "Description",
              style: GoogleFonts.quicksand(
                fontSize: 18,
                color: Color.fromRGBO(2, 167, 177, 1),
              ),
            ),
            //Description
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Color.fromRGBO(2, 167, 177, 1)),
                ),
              ),
            ),
            SizedBox(height: 10),

            Text(
              "Date",
              style: GoogleFonts.quicksand(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color.fromRGBO(132, 132, 132, 1),
              ),
            ),
            //Date
            TextField(
              controller: dateController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Color.fromRGBO(2, 167, 177, 1)),
                ),
                hintText: "Select Date",
                suffixIcon: Icon(Icons.calendar_month_outlined),
              ),
              onTap: () async {
                //FocusScope.of(context).requestFocus(FocusNode());
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2026),
                );
                String strData =
                    dateController.text = DateFormat.yMMMd().format(
                      pickedDate!,
                    );
                dateController.text = strData;
              },
            ),
            SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (doEdit == true) {
                      //Edit
                      submit(doEdit, obj);
                    } else {
                      //ADD
                      submit(doEdit);
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(
                      Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                  child: Text(
                    "Submit",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        leading: Container(
          margin: EdgeInsets.only(bottom: 8, left: 8, top: 8),
          child: SvgPicture.asset(
            "assets/images/ToDoListIcon.svg",
            height: 32,
            width: 32,
          ),
        ),
        title: Text(
          "To-do list",
          style: GoogleFonts.quicksand(
            fontSize: 35,
            fontWeight: FontWeight.w700,
            color: Color.fromRGBO(255, 255, 255, 1),
          ),
        ),
        backgroundColor: Color.fromRGBO(2, 167, 177, 1),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView.builder(
          itemCount: todoCardsList.length,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: colorList[index % colorList.length],
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    children: [
                      //LOGO
                      Container(
                        width: 70,
                        height: 70,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: SvgPicture.asset(
                            "assets/images/CardIcon.svg",
                            fit: BoxFit.none,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),

                      //CONTENT
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              todoCardsList[index].title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              todoCardsList[index].description,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      Text(
                        todoCardsList[index].date,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),

                      Spacer(),

                      GestureDetector(
                        onTap: () {
                          titleController.text = todoCardsList[index].title;
                          descriptionController.text =
                              todoCardsList[index].description;
                          dateController.text = todoCardsList[index].date;

                          showBottomSheet(true, todoCardsList[index]);
                        },
                        child: Icon(
                          Icons.edit,
                          color: Color.fromRGBO(2, 167, 177, 1),
                        ),
                      ),
                      SizedBox(width: 10),

                      GestureDetector(
                        onTap: () {
                          int id = todoCardsList[index].id;

                          todoCardsList.removeAt(index);
                          ToDoDatabase().deleteToDoItem(id);
                          setState(() {});
                        },
                        child: Icon(
                          Icons.delete,
                          color: Color.fromRGBO(2, 167, 177, 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      
      
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showBottomSheet(false);
        },
        backgroundColor: Color.fromRGBO(12, 167, 177, 1),
        child: Icon(Icons.add, color: Colors.white, size:40),
      ),
      
    );
  }
}
