import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService{

  final CollectionReference notes = FirebaseFirestore.instance.collection('notes');
  final CollectionReference labels = FirebaseFirestore.instance.collection('labels');

  // Get current user's UID
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // === Notes CRUD ===

  //create new note
  Future<void> addNote(String title, String content, String? labelId) {
    return notes.add({
      'title': title,
      'content': content,
      'labelId': labelId,
      'userId': _uid,
      'createdAt': Timestamp.now(),
    });
  }

  //fetch notes for current user only
  Stream<QuerySnapshot> getNotes() {
    return notes
        .where('userId', isEqualTo: _uid)
        .snapshots();
  }

  //update notes
  Future<void> updateNote(String id, String title, String content, String? labelId) {
    return notes.doc(id).update({
      'title': title,
      'content': content,
      'labelId': labelId,
      'createdAt': Timestamp.now(),
    });
  }

  //delete notes
  Future<void> deleteNote(String id) {
    return notes.doc(id).delete();
  }

  // === Labels CRUD ===

  //create new label
  Future<void> addLabel(String name, int colorValue) {
    return labels.add({
      'name': name,
      'color': colorValue,
      'userId': _uid,
      'createdAt': Timestamp.now(),
    });
  }

  //fetch labels for current user only
  Stream<QuerySnapshot> getLabels() {
    return labels
        .where('userId', isEqualTo: _uid)
        .snapshots();
  }

  //update label
  Future<void> updateLabel(String id, String name, int colorValue) {
    return labels.doc(id).update({
      'name': name,
      'color': colorValue,
    });
  }

  //delete label
  Future<void> deleteLabel(String id) {
    return labels.doc(id).delete();
  }

}