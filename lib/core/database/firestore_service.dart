import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference _docRef(
      String collection,
      String docId,
      ) {
    return _firestore.collection(collection).doc(docId);
  }

  Stream streamDocument(
      String collection,
      String docId,
      ) {
    return _docRef(collection, docId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return snapshot.data();
    });
  }

  Future getDocument(
      String collection,
      String docId,
      ) async {
    final snapshot = await _docRef(collection, docId).get();
    if (!snapshot.exists) return null;
    return snapshot.data();
  }

  Future<void> updateDocument(
      String collection,
      String docId,
      Map<String, dynamic> data,
      ) {
    return _docRef(collection, docId).set(
      data,
      SetOptions(merge: true),
    );
  }
}