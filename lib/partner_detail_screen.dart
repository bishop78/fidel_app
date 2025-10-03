import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PartnerDetailScreen extends StatelessWidget {
  final String partnerId;

  const PartnerDetailScreen({super.key, required this.partnerId});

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
      appBar: AppBar(title: const Text("Détails partenaire")),
      body: FutureBuilder<DocumentSnapshot>(
        future: partnersCollection.doc(partnerId).get(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Erreur de chargement"));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final partner = snapshot.data!.data() as Map<String, dynamic>;
          final imageName = partner['imageName'] ?? 'default.jpg';
          final reductions = partner['reductions'] ?? [];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image locale avec fallback
                Image.asset(
                  'assets/images/partners/$imageName',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/partners/default.jpg',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    );
                  },
                ),

                // Nom + catégorie
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(getCategoryIcon(partner['category']),
                          color: Colors.blue, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          partner['name'] ?? 'Nom partenaire',
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    partner['description'] ?? '',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 20),

                // Liste des réductions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: const Text(
                    "Réductions disponibles",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: reductions.length,
                  itemBuilder: (context, index) {
                    final reduction = reductions[index];
                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        leading:
                        const Icon(Icons.local_offer, color: Colors.orange),
                        title: Text(reduction['title'] ?? ''),
                        subtitle: Text(reduction['description'] ?? ''),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
