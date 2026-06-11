import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/centered_content.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';
import 'listing_card.dart';
import 'listings_repository.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final q = ref.read(listingsQueryProvider).q;
    if (q != null) _controller.text = q;
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(String value) {
    ref.read(listingsQueryProvider.notifier).update(
          (q) => q.copyWith(
              q: value.trim().isEmpty ? null : value.trim(), page: 1),
        );
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(listingsQueryProvider);
    final results = ref.watch(listingsResultsProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar with back + search field ───────────
            CenteredContent(
              maxWidth: AppSpacing.wideMaxWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back, size: 20),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _submit,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.ink,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Que cherches-tu ?',
                          hintStyle: const TextStyle(
                            color: AppColors.mutedSoft,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                          prefixIcon: const Icon(Icons.search,
                              color: AppColors.muted, size: 20),
                          suffixIcon: _controller.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close, size: 16),
                                  onPressed: () {
                                    _controller.clear();
                                    _submit('');
                                    setState(() {});
                                  },
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Category quick-pick (pill row, centered) ────
            categories.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (cats) => CenteredContent(
                maxWidth: AppSpacing.wideMaxWidth,
                child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: cats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = cats[i];
                      final selected = query.categorySlug == c.slug;
                      return InkWell(
                        onTap: () {
                          ref.read(listingsQueryProvider.notifier).update(
                                (q) => q.copyWith(
                                  categorySlug: selected ? null : c.slug,
                                  page: 1,
                                  clearCategory: selected,
                                ),
                              );
                        },
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.bgSurface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.borderDefault,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            c.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.ink,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 4),
            const Divider(height: 1),

            // ── Results (centered editorial column) ─────────
            Expanded(
              child: results.when(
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
                data: (page) {
                  if (page.items.isEmpty) {
                    return CenteredContent(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off,
                                size: 40, color: AppColors.mutedSoft),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              "Aucun résultat.\nEssaie d'autres mots-clés.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.muted, height: 1.6),
                            ),
                          ],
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
                        itemCount: page.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, i) =>
                            ListingCard(listing: page.items[i]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
