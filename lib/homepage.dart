import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final titleTextController = TextEditingController();
  final contentTextController = TextEditingController();

  final FirestoreService firestoreService = FirestoreService();

  static const List<Color> labelColors = [
    Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
    Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
    Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
    Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
    Colors.brown, Colors.grey,
  ];



  String _formatTimestamp(Timestamp timestamp) {
    DateTime date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _openNewLabelDialog() {
    final labelNameController = TextEditingController();
    Color selectedColor = Colors.blue;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Create new Label"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: "Name"),
                    controller: labelNameController,
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Pick a color:"),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: labelColors.map((color) {
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            selectedColor = color;
                          });
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: selectedColor.value == color.value
                                ? Border.all(color: Colors.black, width: 3)
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                MaterialButton(
                  onPressed: () {
                    firestoreService.addLabel(
                      labelNameController.text,
                      selectedColor.value,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("Create"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void openNoteBox({String? docId, String? existingTitle, String? existingNote, String? existingLabelId}) {
    if (docId != null) {
      titleTextController.text = existingTitle ?? '';
      contentTextController.text = existingNote ?? '';
    } else {
      titleTextController.clear();
      contentTextController.clear();
    }

    String? selectedLabelId = existingLabelId;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(docId == null ? "Create new Note" : "Edit Note"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(labelText: "Title"),
                      controller: titleTextController,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: const InputDecoration(labelText: "Content"),
                      controller: contentTextController,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: firestoreService.getLabels(),
                            builder: (context, snapshot) {
                              List<DropdownMenuItem<String?>> items = [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text("No Label"),
                                ),
                              ];

                              if (snapshot.hasData) {
                                for (var doc in snapshot.data!.docs) {
                                  Map<String, dynamic> data =
                                      doc.data() as Map<String, dynamic>;
                                  items.add(DropdownMenuItem<String?>(
                                    value: doc.id,
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 8,
                                          backgroundColor: Color(data['color']),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(child: Text(data['name'])),
                                      ],
                                    ),
                                  ));
                                }
                              }

                              // Validate selectedLabelId exists in items
                              String? dropdownValue = selectedLabelId;
                              if (dropdownValue != null &&
                                  !items.any((item) => item.value == dropdownValue)) {
                                dropdownValue = null;
                              }

                              return DropdownButton<String?>(
                                value: dropdownValue,
                                isExpanded: true,
                                items: items,
                                onChanged: (value) {
                                  setDialogState(() {
                                    selectedLabelId = value;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          tooltip: 'Add new label',
                          onPressed: _openNewLabelDialog,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                MaterialButton(
                  onPressed: () {
                    if (docId == null) {
                      firestoreService.addNote(
                        titleTextController.text,
                        contentTextController.text,
                        selectedLabelId,
                      );
                    } else {
                      firestoreService.updateNote(
                        docId,
                        titleTextController.text,
                        contentTextController.text,
                        selectedLabelId,
                      );
                    }
                    titleTextController.clear();
                    contentTextController.clear();

                    Navigator.pop(dialogContext);
                  },
                  child: Text(docId == null ? "Create" : "Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: openNoteBox,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getLabels(),
        builder: (context, labelsSnapshot) {
          // Build labels map for lookup
          Map<String, Map<String, dynamic>> labelsMap = {};
          if (labelsSnapshot.hasData) {
            for (var doc in labelsSnapshot.data!.docs) {
              labelsMap[doc.id] = doc.data() as Map<String, dynamic>;
            }
          }

          return StreamBuilder<QuerySnapshot>(
            stream: firestoreService.getNotes(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                List notesList = snapshot.data!.docs;

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: notesList.length,
                  itemBuilder: (context, index) {
                    DocumentSnapshot document = notesList[index];
                    String docId = document.id;

                    Map<String, dynamic> data =
                        document.data() as Map<String, dynamic>;
                    String noteTitle = data['title'] ?? '';
                    String noteContent = data['content'] ?? '';
                    String? noteLabelId = data['labelId'];
                    Timestamp? noteTimestamp = data['createdAt'];

                    // Look up label info
                    Map<String, dynamic>? labelData;
                    if (noteLabelId != null && labelsMap.containsKey(noteLabelId)) {
                      labelData = labelsMap[noteLabelId];
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              noteTitle,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Text(
                                noteContent,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (noteTimestamp != null)
                              Text(
                                _formatTimestamp(noteTimestamp),
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            if (labelData != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: Color(labelData['color'] ?? Colors.grey.value),
                                    radius: 6,
                                  ),
                                  label: Text(
                                    labelData['name'] ?? '',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  onPressed: () {
                                    openNoteBox(
                                      docId: docId,
                                      existingTitle: noteTitle,
                                      existingNote: noteContent,
                                      existingLabelId: noteLabelId,
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 20),
                                  onPressed: () {
                                    firestoreService.deleteNote(docId);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              } else {
                return const Text("No data");
              }
            },
          );
        },
      ),
    );
  }
}