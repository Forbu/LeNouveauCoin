import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/centered_content.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';
import 'listing_card.dart';
import 'listings_repository.dart';

class MyListingsPage extends ConsumerWidget {
  const MyListingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myListingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Mes annonces',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nouvelle annonce',
            onPressed: () => context.push('/deposer'),
          ),
        ],
      ),
      body: SafeArea(
        child: mine.when(
          loading: () => const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary),
            ),
          ),
          error: (e, _) => CenteredContent(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Erreur : $e',
                  style: const TextStyle(color: AppColors.error)),
            ),
          ),
          data: (list) {
            if (list.isEmpty) {
              return Center(
                child: CenteredContent(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.inbox_outlined,
                            size: 48, color: AppColors.mutedSoft),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          "Tu n'as pas encore publié d'annonce.",
                          style: TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ElevatedButton.icon(
                          onPressed: () => context.push('/deposer'),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Déposer une annonce'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: CenteredContent(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: list.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) {
                    final l = list[i];
                    return Dismissible(
                      key: ValueKey(l.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: const Text('SUPPRIMER',
                            style: TextStyle(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.12 * 10)),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                backgroundColor: AppColors.bgSurface,
                                shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(AppRadius.lg))),
                                title: const Text('Supprimer cette annonce ?'),
                                content: Text(l.title),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Annuler'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Supprimer',
                                        style: TextStyle(
                                            color: AppColors.error)),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) async {
                        try {
                          await ref
                              .read(listingsRepositoryProvider)
                              .delete(l.id);
                          ref.invalidate(myListingsProvider);
                          ref.invalidate(listingsResultsProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Annonce supprimée.')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Échec : $e')),
                            );
                          }
                          ref.invalidate(myListingsProvider);
                        }
                      },
                      child: ListingCard(listing: l),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
