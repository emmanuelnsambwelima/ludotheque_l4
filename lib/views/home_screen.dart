import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/item_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/item_model.dart';
import 'details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Fonction utilitaire pour afficher un feedback visuel (Exigence Canevas point 5)
  void _showFeedback(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingBar(BuildContext context, ItemModel item, String uid, ItemProvider provider) {
    return Row(
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () async {
            await provider.updateBookRating(uid, item.id, (index + 1).toDouble());
            _showFeedback(context, "Note mise à jour !");
          },
          child: Icon(
            index < item.rating ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 20,
          ),
        );
      }),
    );
  }

  Widget _buildBookImage(String url, {double width = 50, double height = 75}) {
    if (url.isEmpty) return Container(width: width, height: height, color: Colors.grey[200], child: const Icon(Icons.book));
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width, height: height, color: Colors.grey[300],
        child: const Icon(Icons.broken_image, color: Colors.grey, size: 20),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String uid, ItemModel item, ItemProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Supprimer ?"),
        content: Text("Retirer '${item.title}' de votre collection ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: StadiumBorder()),
            onPressed: () async {
              await provider.removeFromLibrary(uid, item.id);
              Navigator.pop(context);
              _showFeedback(context, "Livre supprimé", isError: true);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final TextEditingController searchController = TextEditingController();
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.grey[100], 
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text("Ma Bibliothèque", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => authService.signOut()),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARRE DE RECHERCHE (API REST EXTERNE - Point 6)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Rechercher un nouveau livre...",
                  prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send, color: Colors.deepPurple),
                    onPressed: () {
                       if(searchController.text.isNotEmpty) {
                         itemProvider.searchBooks(searchController.text);
                       }
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<ItemModel>>(
                stream: DatabaseService(uid: user!.uid).myItems,
                builder: (context, snapshot) {
                  final myBooks = snapshot.data ?? [];
                  final int finishedCount = myBooks.where((b) => b.isFinished).length;
                  final int totalCount = myBooks.length;
                  final double progress = totalCount > 0 ? finishedCount / totalCount : 0.0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // RESULTATS DE L'API (Horizontal)
                      if (itemProvider.searchResults.isNotEmpty || itemProvider.isLoading) ...[
                        const Text("Résultats de recherche", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 160,
                          child: itemProvider.isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: itemProvider.searchResults.length,
                                  itemBuilder: (context, index) {
                                    final book = itemProvider.searchResults[index];
                                    return Container(
                                      width: 110,
                                      margin: const EdgeInsets.only(right: 10),
                                      child: Card(
                                        elevation: 2,
                                        child: Column(
                                          children: [
                                            Expanded(child: _buildBookImage(book.imageUrl, width: double.infinity)),
                                            IconButton(
                                              icon: const Icon(Icons.add_circle, color: Colors.green, size: 24),
                                              onPressed: () async {
                                                await itemProvider.addToLibrary(user.uid, book);
                                                _showFeedback(context, "Ajouté à votre collection !");
                                              },
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const Divider(height: 30),
                      ],
                      
                      // STATISTIQUES
                      Row(
                        children: [
                          _buildStatCard("LIVRES", totalCount.toString(), Colors.deepPurple),
                          _buildStatCard("LUS", finishedCount.toString(), Colors.green),
                          _buildStatCard("EN COURS", (totalCount - finishedCount).toString(), Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 15),
                      
                      // BARRE DE PROGRESSION (Exigence point 5 - Feedback visuel)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Progression de lecture", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                                Text("${(progress * 100).toInt()}%", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: Colors.grey[300],
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurple),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      
                      const Text("Ma Collection (Firestore)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      
                      // LISTE FIRESTORE (CRUD - Point 2)
                      Expanded(
                        child: myBooks.isEmpty 
                          ? const Center(child: Text("Aucun livre dans votre collection", style: TextStyle(color: Colors.grey)))
                          : ListView.builder(
                              itemCount: myBooks.length,
                              itemBuilder: (context, index) {
                                final item = myBooks[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  child: ListTile(
                                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailsScreen(item: item))),
                                    contentPadding: const EdgeInsets.all(10),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: _buildBookImage(item.imageUrl),
                                    ),
                                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.author, style: const TextStyle(fontSize: 12)),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            _buildRatingBar(context, item, user.uid, itemProvider),
                                            const Spacer(),
                                            GestureDetector(
                                              onTap: () {
                                                itemProvider.toggleStatus(user.uid, item.id, item.isFinished, item.rating);
                                                _showFeedback(context, item.isFinished ? "Marqué comme : En cours" : "Marqué comme : Terminé !");
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: item.isFinished ? Colors.green[100] : Colors.orange[100],
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  item.isFinished ? "Fini" : "En cours",
                                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: item.isFinished ? Colors.green[800] : Colors.orange[800]),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          icon: Icon(item.isFavorite ? Icons.favorite : Icons.favorite_border, color: item.isFavorite ? Colors.red : Colors.grey, size: 22),
                                          onPressed: () {
                                            itemProvider.toggleFavorite(user.uid, item.id, item.isFavorite);
                                            _showFeedback(context, item.isFavorite ? "Retiré des favoris" : "Ajouté aux favoris ❤️");
                                          },
                                        ),
                                        const SizedBox(height: 8),
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                          onPressed: () => _confirmDelete(context, user.uid, item, itemProvider),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}