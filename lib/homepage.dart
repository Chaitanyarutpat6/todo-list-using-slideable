import 'dart:developer';
import 'package:advanced_todo_list/database.dart';
import 'package:advanced_todo_list/todo_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ToDoDatabase db = ToDoDatabase();
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  List<ToDoModel> todoCardList = [];
  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    List<Map<String, dynamic>> cardList = await db.getTODOitems();
    log("CARD LIST:$cardList");
    todoCardList = cardList.map((item) => ToDoModel.fromMap(item)).toList();
    // ADD THESE LOGS
    log("--- DATA REFRESHED ---");
    log("Raw items fetched from DB: $cardList");
    log("Current todoCardList state has ${todoCardList.length} items.");
    setState(() {});
  }

  void clearController() {
    titleController.clear();
    descriptionController.clear();
    dateController.clear();
  }

  void submit(BuildContext context, bool doEdit, [ToDoModel? obj]) {
    if (titleController.text.isNotEmpty &&
        descriptionController.text.isNotEmpty &&
        dateController.text.isNotEmpty) {
      if (doEdit) {
        obj!.title = titleController.text;
        obj.date = dateController.text;
        obj.description = descriptionController.text;
        db.updateTODOitem(obj.toTodoMap());
      } else {
        todoCardList.add(
          ToDoModel(
            title: titleController.text,
            date: dateController.text,
            description: descriptionController.text,
          ),
        );
        ToDoModel newTODO = ToDoModel(
          title: titleController.text,
          date: dateController.text,
          description: descriptionController.text,
        );
        db.addTODOitems(newTODO.toMapWithoutId());
        log("Sending this object to DB to be added: ${newTODO.toTodoMap()}");
      }
      clearController();
      Navigator.of(context).pop();
      getData();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(106, 90, 224, 1),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildCreateBar(),
                SizedBox(height: 40),
                _buildMainContent(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  _showCreateTodoSheet(BuildContext context, bool doEdit, [ToDoModel? obj]) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext builderContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(builderContext).viewInsets.bottom,
            left: 22,
            right: 12,
            top: 22,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  doEdit ? "Edit To Do Task" : "Create To-Do",
                  style: GoogleFonts.quicksand(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  "Title",
                  style: GoogleFonts.quicksand(
                    color: Color.fromRGBO(89, 57, 241, 1),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Color.fromRGBO(89, 57, 241, 1),
                      ),
                    ),
                    filled: true,
                    fillColor: Color.fromRGBO(248, 248, 248, 1),
                    hintText: "Enter Title",
                    hintStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    labelText: "Title",
                    labelStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  "Description",
                  style: GoogleFonts.quicksand(
                    color: Color.fromRGBO(89, 57, 241, 1),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Color.fromRGBO(89, 57, 241, 1),
                      ),
                    ),
                    filled: true,
                    fillColor: Color.fromRGBO(248, 248, 248, 1),
                    hintText: "Enter Description",
                    hintStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    labelText: "Description",
                    labelStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  "Date",
                  style: GoogleFonts.quicksand(
                    color: Color.fromRGBO(89, 57, 241, 1),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      initialDate: DateTime.now(),
                      context: context,
                      firstDate: DateTime(2021),
                      lastDate: DateTime(2027),
                    );
                    if (pickedDate != null) {
                      String strDate = DateFormat.yMMMMd().format(pickedDate);
                      dateController.text = strDate;
                    }
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Color.fromRGBO(89, 57, 241, 1),
                      ),
                    ),
                    filled: true,
                    fillColor: Color.fromRGBO(248, 248, 248, 1),
                    hintText: "Select Date",
                    hintStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    labelText: "Date",
                    labelStyle: GoogleFonts.quicksand(
                      color: Color.fromRGBO(89, 57, 241, 1),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    suffixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                ),
                SizedBox(height: 15),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (doEdit) {
                        submit(builderContext, true, obj);
                      } else {
                        submit(builderContext, false);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(89, 57, 241, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      doEdit ? "Update" : "Submit",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 80, left: 30, right: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Good morning",
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            "Pathum",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(top: 100),
      padding: EdgeInsets.only(bottom: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        itemCount: todoCardList.length,
        itemBuilder: (context, index) {
          return _buildTaskCard(index);
        },
        separatorBuilder: (context, index) => const SizedBox(height: 20),
      ),
    );
  }

  Widget _buildCreateBar() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      height: 100,
      decoration: const BoxDecoration(
        color: Color.fromRGBO(217, 217, 217, 1),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 18.0),
          child: Text(
            "CREATE TO DO LIST",
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.w500,
              fontSize: 18,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(int index) {
    return Container(
      child: Slidable(
        key: UniqueKey(),
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.25,
          children: [
            CustomSlidableAction(
              backgroundColor: Colors.transparent,
              flex: 1,
              onPressed: (_) {},
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Color.fromRGBO(230, 230, 230, 1),
                      width: 1.2,
                    ),
                  ),
                ),
                padding: const EdgeInsets.only(left: 16.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCircleActionIcon(Icons.edit_outlined, () {
                        titleController.text = todoCardList[index].title;
                        dateController.text = todoCardList[index].date;
                        descriptionController.text =
                            todoCardList[index].description;
                        _showCreateTodoSheet(
                          context,
                          true,
                          todoCardList[index],
                        );
                      }),
                      //const SizedBox(height: 8),
                      _buildCircleActionIcon(Icons.delete_outlined, () {
                        int id = todoCardList[index].id;
                        todoCardList.removeAt(index);
                        db.deleteTODOitems(id);
                        // ADD THIS LOG FOR DELETING
                        log("--- DELETING ITEM ---");
                        log("Telling DB to delete item with ID: $id");
                        setState(() {});
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        child: Container(
          padding: EdgeInsets.only(bottom: 15, top: 15),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(
                color: Color.fromRGBO(230, 230, 230, 1),
                width: 1.2,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.image_outlined, color: Colors.grey),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todoCardList[index].title,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w500,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      todoCardList[index].description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        color: Color.fromRGBO(0, 0, 0, 0.7),
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      todoCardList[index].date,
                      style: GoogleFonts.inter(
                        color: Color.fromRGBO(0, 0, 0, 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircleActionIcon(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 45,
        height: 45,
        decoration: const BoxDecoration(
          color: Color.fromRGBO(89, 57, 241, 1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        clearController();
        _showCreateTodoSheet(context, false);
      },
      backgroundColor: const Color.fromRGBO(89, 57, 241, 1),
      shape: const CircleBorder(),
      child: const Icon(Icons.add, color: Colors.white, size: 30),
    );
  }
}
