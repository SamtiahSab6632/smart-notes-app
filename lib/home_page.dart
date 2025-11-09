import 'package:database_management/Data/db_helper.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();

  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }

  ///  Get All Notes
  void getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState(() {});
  }

  ///  Add or Edit Note Modal
  void showNoteBottomSheet({Map<String, dynamic>? note}) {
    if (note != null) {
      titleController.text = note[DBHelper.COLUMN_NOTE_TITLE];
      descController.text = note[DBHelper.COLUMN_NOTE_DESC];
    } else {
      titleController.clear();
      descController.clear();
    }

    String errorMsg = "";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 15,
            right: 15,
            top: 15,
            bottom: MediaQuery.of(context).viewInsets.bottom + 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                note == null ? "Add Note" : "Edit Note",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "*Title",
                  hintText: "Enter title here",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              TextField(
                maxLines: 5,
                controller: descController,
                decoration: InputDecoration(
                  labelText: "Desc*",
                  hintText: "Enter description here",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(width: 1, color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      onPressed: () async {
                        var title = titleController.text.trim();
                        var desc = descController.text.trim();

                        if (title.isNotEmpty && desc.isNotEmpty) {
                          bool check = false;

                          if (note == null) {
                            /// Add new
                            check = await dbRef!.addNote(mTitle: title, mDesc: desc);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Note Added Successfully!")),
                            );
                          } else {
                            /// Update existing
                            check = await dbRef!.updateNote(
                              sno: note[DBHelper.COLUMN_NOTE_SNO],
                              mTitle: title,
                              mDesc: desc,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Note Updated Successfully!")),
                            );
                          }

                          if (check) {
                            getNotes();
                            Navigator.pop(context);
                          }
                        } else {
                          errorMsg = "*Please fill all required fields!";
                          setState(() {});
                        }
                      },
                      child: Text(note == null ? "Add Note" : "Update Note"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(width: 1, color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(errorMsg, style: const TextStyle(color: Colors.red)),
            ],
          ),
        );
      },
    );
  }

  /// 🧩 Main UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes")),
      body: allNotes.isNotEmpty
          ? ListView.builder(
        itemCount: allNotes.length,
        itemBuilder: (_, index) {
          var note = allNotes[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(
                child: Text('${note[DBHelper.COLUMN_NOTE_SNO]}'),
              ),
              title: Text(note[DBHelper.COLUMN_NOTE_TITLE]),
              subtitle: Text(note[DBHelper.COLUMN_NOTE_DESC]),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      showNoteBottomSheet(note: note);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      bool deleted = await dbRef!.deleteNote(
                        sno: note[DBHelper.COLUMN_NOTE_SNO],
                      );
                      if (deleted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Note Deleted Successfully!")),
                        );
                        getNotes();
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      )
          : const Center(child: Text("No Notes Yet")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showNoteBottomSheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
