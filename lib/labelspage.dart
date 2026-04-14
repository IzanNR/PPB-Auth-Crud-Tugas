import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore.dart';

class LabelsPage extends StatefulWidget {
  const LabelsPage({super.key});

  @override
  State<LabelsPage> createState() => _LabelsPageState();
}

class _LabelsPageState extends State<LabelsPage> {
  final nameTextController = TextEditingController();
  final FirestoreService firestoreService = FirestoreService();

  static const List<Color> labelColors = [
    Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
    Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
    Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
    Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
    Colors.brown, Colors.grey,
  ];

  void openLabelBox({String? docId, String? existingName, int? existingColor}) {
    if (docId != null) {
      nameTextController.text = existingName ?? '';
    } else {
      nameTextController.clear();
    }

    Color selectedColor = existingColor != null ? Color(existingColor) : Colors.blue;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(docId == null ? "Create new Label" : "Edit Label"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: "Name"),
                    controller: nameTextController,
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
                    if (docId == null) {
                      firestoreService.addLabel(
                        nameTextController.text,
                        selectedColor.value,
                      );
                    } else {
                      firestoreService.updateLabel(
                        docId,
                        nameTextController.text,
                        selectedColor.value,
                      );
                    }
                    nameTextController.clear();
                    Navigator.pop(context);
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
        onPressed: openLabelBox,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getLabels(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List labelsList = snapshot.data!.docs;

            return ListView.builder(
              itemCount: labelsList.length,
              itemBuilder: (context, index) {
                DocumentSnapshot document = labelsList[index];
                String docId = document.id;

                Map<String, dynamic> data =
                    document.data() as Map<String, dynamic>;
                String labelName = data['name'] ?? '';
                int labelColor = data['color'] ?? Colors.grey.value;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(labelColor),
                  ),
                  title: Text(labelName),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          openLabelBox(
                            docId: docId,
                            existingName: labelName,
                            existingColor: labelColor,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          firestoreService.deleteLabel(docId);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return const Text("No data");
          }
        },
      ),
    );
  }
}
