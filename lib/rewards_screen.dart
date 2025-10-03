import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_scaffold.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Aucun utilisateur connecté")),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text("Utilisateur introuvable")),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        final pseudo = data?['pseudo'] ?? "Utilisateur";
        final points = data?['points'] ?? 0;

        // Exemple de récompenses
        final rewards = [
          {'title': '10% sur vélo', 'description': 'Réduction sur tout achat vélo'},
          {'title': 'Entrée cinéma', 'description': 'Réduction 50% sur ticket'},
          {'title': 'Coiffeur', 'description': '1 shampoing offert'},
        ];

        return AppScaffold(
          pseudo: pseudo,
          points: points,
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rewards.length,
            itemBuilder: (context, index) {
              final reward = rewards[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.star, color: Colors.orange, size: 32),
                  title: Text(reward['title']!,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(reward['description']!),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.red),
                    onPressed: () {
                      // TODO: ajouter aux favoris
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
