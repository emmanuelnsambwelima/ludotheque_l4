import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/item_model.dart';
import '../providers/item_provider.dart';

class DetailsScreen extends StatelessWidget {
  final ItemModel item;

  const DetailsScreen({super.key, required this.item});

  // FONCTION DE MODIFICATION (Le "U" de CRUD - Exigence Canevas Point 2)
  void _showEditDialog(BuildContext context, ItemProvider provider, String uid) {
    final titleController = TextEditingController(text: item.title);
    final descController = TextEditingController(text: item.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Modifier les infos"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Titre du livre"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: "Résumé / Notes"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              // On utilise une méthode du provider pour mettre à jour Firestore
              await provider.updateBookDetails(
                uid, 
                item.id, 
                titleController.text, 
                descController.text
              );
              Navigator.pop(context);
              Navigator.pop(context); // Retour à l'accueil pour rafraîchir visuellement
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Livre mis à jour !"), backgroundColor: Colors.green),
              );
            },
            child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails du livre", style: TextStyle(fontSize: 18)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          // Bouton Modifier
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditDialog(context, itemProvider, user.uid),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(color: Colors.grey[200]),
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                    )
                  : const Icon(Icons.book, size: 100, color: Colors.grey),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Par ${item.author}", style: TextStyle(fontSize: 18, color: Colors.grey[700], fontStyle: FontStyle.italic)),
                  const SizedBox(height: 20),
                  
                  // NOTE ET STATUT
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Ma note :", style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              if (user != null) {
                                itemProvider.updateBookRating(user.uid, item.id, (index + 1).toDouble());
                              }
                            },
                            child: Icon(
                              index < item.rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 30,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  const Divider(height: 40),
                  
                  // RÉSUMÉ
                  const Text("Résumé / Description", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.description.isNotEmpty ? item.description : "Aucune description disponible.",
                      style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}