import 'package:flutter/material.dart';
import 'partners_screen.dart';
import 'qr_scanner_screen.dart';
import 'favorites_screen.dart';

class AppScaffold extends StatelessWidget {
  final String pseudo;
  final int points;
  final Widget body;

  const AppScaffold({
    super.key,
    required this.pseudo,
    required this.points,
    required this.body,
  });

  void _openPartners(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PartnersScreen()),
    );
  }

  void _openScanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );
  }

  void _openFavorites(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Profil utilisateur
            Row(
              children: [
                const Icon(Icons.person, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  pseudo,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            // Points + cadeau
            Row(
              children: [
                const Icon(Icons.card_giftcard, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  "$points pts",
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
      body: body,
      bottomNavigationBar: SizedBox(
        height: 80,
        child: Stack(
          alignment: Alignment.center,
          children: [
            BottomAppBar(
              shape: const CircularNotchedRectangle(),
              notchMargin: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Bouton partenaires
                  IconButton(
                    icon: const Icon(Icons.store),
                    onPressed: () => _openPartners(context),
                  ),
                  const SizedBox(width: 40),
                  // Bouton scanner
                  IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () => _openScanner(context),
                  ),
                ],
              ),
            ),
            // Bouton favoris
            Positioned(
              right: 40,
              bottom: 60,
              child: IconButton(
                icon: const Icon(Icons.star, color: Colors.amber, size: 28),
                onPressed: () => _openFavorites(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
