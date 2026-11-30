import 'package:cloud_firestore/cloud_firestore.dart';

class ModelClass {
  final String id;
  final String name;
  final String email;
  final int phoneNumber;
  final String className;

  ModelClass({
    this.id = '',
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.className,
  });

  factory ModelClass.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ModelClass(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: (data['phoneNumber'] ?? 0) as int,
      className: data['className'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'className': className,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
