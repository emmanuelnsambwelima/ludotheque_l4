import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';

class ApiService {
  // URL de base de l'API Google Books
  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  // Fonction pour rechercher des livres par mot-clé
  Future<List<ItemModel>> searchItems(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl?q=$query'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List items = data['items'] ?? [];

      return items.map((item) {
        final info = item['volumeInfo'];
        return ItemModel(
          id: item['id'],
          title: info['title'] ?? 'Titre inconnu',
          author: (info['authors'] as List?)?.join(', ') ?? 'Auteur inconnu',
          imageUrl: info['imageLinks']?['thumbnail'] ?? 'https://via.placeholder.com/150',
          description: info['description'] ?? 'Aucune description disponible.',
        );
      }).toList();
    } else {
      throw Exception('Erreur lors de la récupération des données');
    }
  }
}