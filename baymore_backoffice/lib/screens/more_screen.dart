import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'catalog_form_screen.dart';
import 'catalogs_screen.dart';
import 'product_form_screen.dart';
import 'products_screen.dart';
import 'promo_code_form_screen.dart';
import 'promo_codes_screen.dart';
import 'returns_screen.dart';
import 'reviews_screen.dart';
import 'contact_screen.dart';

/// Onglet « Plus » (⋮) : regroupe toutes les fonctions de gestion —
/// catalogue, promotions, retours, avis et support — pour garder le
/// tableau de bord léger et sans doublons.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('CATALOGUE'),
        _tile(context, Icons.add_shopping_cart_rounded, 'Nouvel article', 'Créer un article et l\'ajouter à la boutique', const ProductFormScreen()),
        _tile(context, Icons.inventory_2_outlined, 'Articles', 'Parcourir, modifier ou supprimer vos articles', const ProductsScreen()),
        _tile(context, Icons.auto_stories_outlined, 'Nouveau catalogue', 'Créer une nouvelle collection', const CatalogFormScreen()),
        _tile(context, Icons.collections_bookmark_outlined, 'Catalogues', 'Gérer vos catalogues existants', const CatalogsScreen()),
        const SizedBox(height: 8),
        _sectionTitle('PROMOTIONS'),
        _tile(context, Icons.local_offer_outlined, 'Nouveau code promo', 'Créer une offre avec réduction', const PromoCodeFormScreen()),
        _tile(context, Icons.confirmation_number_outlined, 'Codes promo', 'Consulter et désactiver vos offres', const PromoCodesScreen()),
        const SizedBox(height: 8),
        _sectionTitle('CLIENTS'),
        _tile(context, Icons.assignment_return_outlined, 'Retours & remboursements', 'Traiter les demandes des clients', const ReturnsScreen()),
        _tile(context, Icons.reviews_outlined, 'Avis clients', 'Modérer les avis publiés', const ReviewsScreen()),
        const SizedBox(height: 8),
        _sectionTitle('SUPPORT'),
        _tile(context, Icons.support_agent_outlined, 'Contact & Support', 'Contacter l\'équipe technique', const ContactScreen()),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String subtitle, Widget screen) {
    return Card(
      // Material ancestor for the ListTile ink effects.
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.line)),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: AppColors.ink.withOpacity(.06), shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.ink, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      ),
    );
  }
}
