import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_practice/model_class.dart';
import 'package:material_ui/material_ui.dart';

class ProviderClass extends ChangeNotifier {
  //create collection name on firestore
  final CollectionReference _collectionReference = FirebaseFirestore.instance
      .collection('Students');

  //create bool veriable
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  //create a stream for data origanization in decending and acending order
  Stream<List<ModelClass>> get studentStream {
    return _collectionReference
        .orderBy('createdAt', descending: true)
        .snapshots() //snapshot create realtime connection with firebase;
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ModelClass.fromFirestore(doc))
              .toList(),
        );
  }

  //create function for upload data
  Future<void> addStudents(ModelClass student) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _collectionReference.add(student.toMap());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //create update Students
  Future<void> updateStudents(ModelClass student) async {
    await _collectionReference.doc(student.id).update({
      'name': student.name,
      'email': student.email,
      'phoneNumber': student.phoneNumber,
      'className': student.className,
    });
  }
}
