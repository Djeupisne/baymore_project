import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../components/app_feedback.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/product_service.dart';
import '../theme/app_colors.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _service = ProductService();
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchAll();
  }

  Future<void> _reload() async {
    // Actualisation automatique de la liste après chaque action.
    setState(() => _future = _service.fetchAll());
    try {
      await _future;
    } on ApiException catch (e) {
      if (mounted) showAppError(context, 'Actualisation impossible : ${e.message}');
    } catch (_) {
      if (mounted) showAppError(context, 'Actualisation impossible. Vérifiez votre connexion.');
    }
  }

  Future<void> _confirmDelete(Product p) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Supprimer l\'article',
      message: 'Êtes-vous sûr de vouloir supprimer « ${p.name} » ? Cette action est irréversible.',
      icon: Icons.delete_outline_rounded,
      confirmLabel: 'Supprimer',
    );
    if (!ok) return;
    try {
      await _service.delete(p.id);
      if (!mounted) return;
      showAppConfirmation(context, message: 'Article « ${p.name} » supprimé.', icon: Icons.delete_forever_rounded, color: AppColors.danger);
      _reload();
    } on ApiException catch (e) {
      if (mounted) showAppError(context, 'Suppression impossible : ${e.message}');
    } catch (_) {
      if (mounted) showAppError(context, 'Suppression impossible. Réessayez.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.ink,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un article'),
        onPressed: () async {
          final saved = await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductFormScreen()));
          if (saved == true) {
            _reload();
            if (mounted) showAppConfirmation(context, message: 'Liste des articles actualisée.');
          }
        },
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Product>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final products = snap.data!;
            if (products.isEmpty) {
              return const Center(child: Text('Aucun article. Ajoutez le premier avec le bouton ci-dessous.', style: TextStyle(color: AppColors.muted)));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return Card(
                  // Material ancestor for the ListTile ink effects.
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.line)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 48, height: 48,
                        child: p.images.isNotEmpty
                            ? CachedNetworkImage(imageUrl: p.images.first, fit: BoxFit.cover)
                            : Container(color: AppColors.line),
                      ),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p.category} · ${p.subCategory} · Stock: ${p.stock}', style: const TextStyle(fontSize: 11)),
                        Text('${p.price.toStringAsFixed(0)} F', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold)),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(existing: p)))
                              .then((saved) {
                            if (saved == true) {
                              _reload();
                              if (mounted) showAppConfirmation(context, message: 'Liste des articles actualisée.');
                            }
                          });
                        } else if (value == 'delete') {
                          _confirmDelete(p);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])),
                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: AppColors.danger), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: AppColors.danger))])),
                      ],
                    ),
                    onTap: () async {
                      final saved = await Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(existing: p)));
                      if (saved == true) {
                        _reload();
                        if (mounted) showAppConfirmation(context, message: 'Liste des articles actualisée.');
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
