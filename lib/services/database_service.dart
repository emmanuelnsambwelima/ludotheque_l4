import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class DatabaseService {
  final String uid; 
  DatabaseService({required this.uid});

  final CollectionReference collectionRef = 
      FirebaseFirestore.instance.collection('user_collections');

  // AJOUTER
  Future addItem(ItemModel item) async {
    return await collectionRef.doc(uid).collection('my_items').doc(item.id).set(item.toMap());
  }

  // --- LIRE EN TEMPS RÉEL (AVEC TRI PAR STATUT) ---
  Stream<List<ItemModel>> get myItems {
    return collectionRef
        .doc(uid)
        .collection('my_items')
        .orderBy('isFinished', descending: false) // Trie : "En cours" d'abord
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>; 
        return ItemModel.fromMap(data, doc.id);
      }).toList();
    });
  }

  // METTRE À JOUR LE STATUT OU LA NOTE
  Future updateItemStatus(String itemId, bool isFinished, double rating) async {
    return await collectionRef.doc(uid).collection('my_items').doc(itemId).update({
      'isFinished': isFinished,
      'rating': rating,
    });
  }

  // SUPPRIMER
  Future deleteItem(String itemId) async {
    return await collectionRef.doc(uid).collection('my_items').doc(itemId).delete();
  }
}