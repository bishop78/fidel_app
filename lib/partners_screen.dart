import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'partner_detail_screen.dart';

class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  IconData getCategoryIcon(String? category) {
    switch (category) {
      case "restaurant":
        return Icons.restaurant;
      case "coiffeur":
        return Icons.content_cut;
      case "sport":
        return Icons.directions_bike;
      case "loisir":
        return Icons.sports_esports;
      default:
        return Icons.store;
    }
  }

  @override
  Widget build(BuildContext context) {
    final partnersCollection = FirebaseFirestore.instance.collection('partners');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Partenaires"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: partnersCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Erreur de chargement"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("Aucun partenaire disponible"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final partner = docs[index].data() as Map<String, dynamic>;
              final imageName = partner['imageName'] ?? 'default.jpg';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.symmetric(vertical: 12),
                elevation: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image locale avec fallback
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: Image.asset(
                        'assets/images/partners/$imageName',
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/partners/default.jpg',
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),

                    // Texte sous l'image
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(getCategoryIcon(partner['category']),
                              color: Colors.blue, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  partner['name'] ?? 'Nom partenaire',
                                  style: const TextStyle(
                                      fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  partner['description'] ?? '',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bouton voir détails
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PartnerDetailScreen(partnerId: docs[index].id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        label: const Text("Voir détails"),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
