import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class ItemProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<ItemModel> _searchResults = [];
  bool _isLoading = false;

  List<ItemModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;

  // --- RECHERCHE API ---
  Future<void> searchBooks(String query) async {
    _isLoading = true;
    notifyListeners();
    try {
      _searchResults = await _apiService.searchItems(query);
    } catch (e) {
      debugPrint("Erreur recherche: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- CRUD : CREATE (Ajout) ---
  Future<void> addToLibrary(String userId, ItemModel item) async {
    await DatabaseService(uid: userId).addItem(item);
  }

  // --- CRUD : DELETE (Suppression) ---
  Future<void> removeFromLibrary(String userId, String itemId) async {
    await DatabaseService(uid: userId).deleteItem(itemId);
  }

  // --- CRUD : UPDATE (Modification des détails - EXIGENCE CANEVAS) ---
  Future<void> updateBookDetails(String userId, String bookId, String newTitle, String newDesc) async {
    try {
      await FirebaseFirestore.instance
          .collection('user_collections') // On garde le même nom de collection que tes autres fonctions
          .doc(userId)
          .collection('my_items')
          .doc(bookId)
          .update({
        'title': newTitle,
        'description': newDesc,
      });
      notifyListeners();
    } catch (e) {
      debugPrint("Erreur lors de la modification des détails : $e");
    }
  }

  // --- CRUD : UPDATE (Note) ---
  Future<void> updateBookRating(String userId, String bookId, double newRating) async {
    try {
      await FirebaseFirestore.instance
          .collection('user_collections')
          .doc(userId)
          .collection('my_items')
          .doc(bookId)
          .update({'rating': newRating});
    } catch (e) {
      debugPrint("Erreur note : $e");
    }
  }

  // --- CRUD : UPDATE (Favoris) ---
  Future<void> toggleFavorite(String userId, String itemId, bool currentStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('user_collections')
          .doc(userId)
          .collection('my_items')
          .doc(itemId)
          .update({'isFavorite': !currentStatus});
    } catch (e) {
      debugPrint("Erreur favori : $e");
    }
  }

  // --- CRUD : UPDATE (Statut Lu/En cours) ---
  Future<void> toggleStatus(String userId, String itemId, bool currentStatus, double rating) async {
    await DatabaseService(uid: userId).updateItemStatus(itemId, !currentStatus, rating);
  }
}