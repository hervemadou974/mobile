import 'package:flutter/material.dart';
import 'widgets/top_portion.dart';
import 'widgets/social_buttons.dart';
import 'widgets/profil_infos.dart';
import 'widgets/action_buttons.dart';
import 'widgets/galerie_grid.dart';
import 'widgets/bottom_nav.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // fond blanc propre
      body: SingleChildScrollView(
        child: Column(
          children: const [
            TopPortion(),
            SizedBox(height: 60), // laisse la place pour l'avatar
            Text(
              "Hervé MADOU",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "UI/UX Designer",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            SizedBox(height: 20),
            SocialButtons(),
            SizedBox(height: 20),
            ProfileInfoRow(),
            SizedBox(height: 20),
            ActionButtons(),
            SizedBox(height: 20),
            GalleryGrid(),
            SizedBox(height: 80), // marge pour le bottom nav
          ],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}
