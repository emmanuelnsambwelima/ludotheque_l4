class ItemModel {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final String description;
  bool isFinished;
  double rating;
  bool isFavorite; // <-- Nouveau : Pour les coups de cœur

  ItemModel({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.description,
    this.isFinished = false,
    this.rating = 0.0, // <-- Commence à 0 maintenant
    this.isFavorite = false, // <-- Pas favori par défaut
  });

  factory ItemModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ItemModel(
      id: documentId,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      description: map['description'] ?? '',
      isFinished: map['isFinished'] ?? false,
      rating: (map['rating'] ?? 0.0).toDouble(),
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
      'description': description,
      'isFinished': isFinished,
      'rating': rating,
      'isFavorite': isFavorite,
    };
  }
}