import 'package:cloud_firestore/cloud_firestore.dart';

/// נקודת גישה אחת לאוסף cards ב-Firestore.
class CardsDb {
  CardsDb._();

  static final CollectionReference<Map<String, dynamic>> cards =
      FirebaseFirestore.instance.collection('cards');
}
