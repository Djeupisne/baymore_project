import 'package:flutter/material.dart';
import '../components/app_feedback.dart';
import '../models/catalog.dart';
import '../services/api_client.dart';
import '../services/catalog_service.dart';
import '../theme/app_colors.dart';
import 'catalog_form_screen.dart';

class CatalogsScreen extends StatefulWidget {
  const CatalogsScreen({super.key});

  @override
  State<CatalogsScreen> createState() => _CatalogsScreenState();
}

class _CatalogsScreenState extends State<CatalogsScreen> {
  final _service = CatalogService();
  late Future<List<Catalog>> _future;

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

  void _afterFormSaved(bool? saved, String entityLabel) {
    if (saved == true) {
      _reload();
      if (mounted) showAppConfirmation(context, message: 'Liste des $entityLabel actualisée.');
    }
  }

  void _confirmDelete(BuildContext context, Catalog catalog) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Supprimer le catalogue',
      message: 'Êtes-vous sûr de vouloir supprimer « ${catalog.name} » ?',
      icon: Icons.delete_outline_rounded,
      confirmLabel: 'Supprimer',
    );
    if (!ok) return;
    try {
      await _service.delete(catalog.id);
      if (!mounted) return;
      showAppConfirmation(context, message: 'Catalogue « ${catalog.name} » supprimé.', icon: Icons.delete_forever_rounded, color: AppColors.danger);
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
        label: const Text('Nouveau catalogue'),
        onPressed: () async {
          final saved = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogFormScreen()));
          _afterFormSaved(saved, 'catalogues');
        },
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Catalog>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final catalogs = snap.data!;
            if (catalogs.isEmpty) {
              return const Center(child: Text('Aucun catalogue. Créez le premier avec le bouton ci-dessous.', style: TextStyle(color: AppColors.muted)));
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: catalogs.length,
              itemBuilder: (context, i) {
                final c = catalogs[i];
                return Card(
                  // Material ancestor guarantees ListTile/InkWell ink effects
                  // render correctly (fixes "No Material widget found").
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.line)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: c.image != null
                            ? Image.network(c.image!, fit: BoxFit.cover)
                            : Container(color: AppColors.ivory, child: const Icon(Icons.collections_outlined, color: AppColors.muted)),
                      ),
                    ),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${c.productIds.length} articles · ${c.isActive ? "Actif" : "Inactif"}', style: const TextStyle(fontSize: 11)),
                        if (c.description.isNotEmpty)
                          Text(c.description, style: const TextStyle(fontSize: 10, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => CatalogFormScreen(existing: c)))
                              .then((saved) => _afterFormSaved(saved, 'catalogues'));
                        } else if (value == 'delete') {
                          _confirmDelete(context, c);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])),
                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: AppColors.danger), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: AppColors.danger))])),
                      ],
                    ),
                    onTap: () async {
                      final saved = await Navigator.push(context, MaterialPageRoute(builder: (_) => CatalogFormScreen(existing: c)));
                      _afterFormSaved(saved, 'catalogues');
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
