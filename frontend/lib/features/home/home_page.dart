import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/centered_content.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';
import '../auth/auth_controller.dart';
import '../chat/chat_sheet.dart';
import '../listings/listing_card.dart';
import '../listings/listings_repository.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final listingsAsync = ref.watch(listingsResultsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Top nav (wide column) ───────────────────────────
            SliverToBoxAdapter(child: _TopNav(user: user, ref: ref)),

            // ── Hero — centered, serif headline, generous padding
            const SliverToBoxAdapter(
              child: CenteredContent(
                maxWidth: AppSpacing.wideMaxWidth,
                child: Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xxl, bottom: AppSpacing.xl),
                  child: _HeroBlock(),
                ),
              ),
            ),

            // ── Search bar (centered) ───────────────────────────
            const SliverToBoxAdapter(
              child: CenteredContent(
                maxWidth: AppSpacing.wideMaxWidth,
                child: Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: _SearchPill(),
                ),
              ),
            ),

            // ── Chat bar (centered) ─────────────────────────────
            const SliverToBoxAdapter(
              child: CenteredContent(
                maxWidth: AppSpacing.wideMaxWidth,
                child: Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.xl),
                  child: _ChatPill(),
                ),
              ),
            ),

            // ── Section: Catégories (wide column) ───────────────
            const SliverToBoxAdapter(
              child: CenteredContent(
                maxWidth: AppSpacing.wideMaxWidth,
                child: _SectionHeader(label: 'Catégories'),
              ),
            ),
            categoriesAsync.when(
              loading: () => const SliverToBoxAdapter(child: _LoadingRow()),
              error: (e, _) => SliverToBoxAdapter(
                child: CenteredContent(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text('Impossible de charger les catégories : $e',
                        style: const TextStyle(color: AppColors.error)),
                  ),
                ),
              ),
              data: (cats) => SliverToBoxAdapter(
                child: CenteredContent(
                  maxWidth: AppSpacing.wideMaxWidth,
                  child: SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      itemCount: cats.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        final c = cats[i];
                        return _CategoryTile(
                          name: c.name,
                          icon: _iconFor(c.icon),
                          onTap: () {
                            ref
                                .read(listingsQueryProvider.notifier)
                                .update((q) => q.copyWith(categorySlug: c.slug));
                            context.go('/recherche');
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // ── Section: Annonces récentes (centered column) ────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxl),
                child: CenteredContent(
                  maxWidth: AppSpacing.wideMaxWidth,
                  child: _SectionHeader(
                    label: 'Annonces récentes',
                    trailing: TextButton(
                      onPressed: () => context.go('/recherche'),
                      child: const Text('Tout voir'),
                    ),
                  ),
                ),
              ),
            ),

            // Listings — the editorial column (880px)
            listingsAsync.when(
              loading: () => const SliverToBoxAdapter(child: _LoadingRow()),
              error: (e, _) => SliverToBoxAdapter(
                child: CenteredContent(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text('Erreur : $e',
                        style: const TextStyle(color: AppColors.error)),
                  ),
                ),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: CenteredContent(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          "Aucune annonce pour l'instant.\nSois le premier à déposer la tienne.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, height: 1.6),
                        ),
                      ),
                    ),
                  );
                }
                return SliverToBoxAdapter(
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

            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),

      floatingActionButton: _PostAdFab(user: user),
    );
  }

  IconData _iconFor(String? name) {
    switch (name) {
      case 'directions_car':
        return Icons.directions_car;
      case 'home':
        return Icons.home;
      case 'checkroom':
        return Icons.checkroom;
      case 'chair':
        return Icons.chair;
      case 'smartphone':
        return Icons.smartphone;
      case 'sports_esports':
        return Icons.sports_esports;
      case 'pets':
        return Icons.pets;
      case 'work':
        return Icons.work;
      case 'handyman':
        return Icons.handyman;
      default:
        return Icons.category;
    }
  }
}

// ────────────────────────────────────────────────────────────────
//  Top nav (wide column, centered)
// ────────────────────────────────────────────────────────────────

class _TopNav extends ConsumerWidget {
  const _TopNav({required this.user, required this.ref});
  final dynamic user;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: CenteredContent(
        maxWidth: AppSpacing.wideMaxWidth,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // Wordmark
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text('L',
                          style: TextStyle(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          )),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Text('LeNouveauCoin',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.01,
                      )),
                ],
              ),
              const Spacer(),
              if (user != null) ...[
                _IconButton(
                  icon: Icons.list_alt_outlined,
                  tooltip: 'Mes annonces',
                  onTap: () => context.push('/mes-annonces'),
                ),
                const SizedBox(width: AppSpacing.xs),
                _IconButton(
                  icon: Icons.logout,
                  tooltip: 'Déconnexion',
                  onTap: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) context.go('/');
                  },
                ),
              ] else
                OutlinedButton(
                  onPressed: () => context.push('/login'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  child: const Text('Se connecter'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton(
      {required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: Icon(icon, color: AppColors.ink, size: 18),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  Hero — serif headline (editorial voice)
// ────────────────────────────────────────────────────────────────

class _HeroBlock extends StatelessWidget {
  const _HeroBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PETITES ANNONCES',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Le bon coin,\nnouvelle formule.',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Une marketplace française, légère, sans intermédiaire,\npour vendre et acheter entre particuliers.',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.body,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  Search & chat pills (white, subtle border, larger touch target)
// ────────────────────────────────────────────────────────────────

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/recherche'),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.borderDefault, width: 1),
        ),
        child: Row(
          children: const [
            Icon(Icons.search, color: AppColors.muted, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Que cherches-tu ?',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Icon(Icons.tune, color: AppColors.ink, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ChatPill extends StatelessWidget {
  const _ChatPill();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.bgSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => const ChatSheet(),
      ),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.borderDefault, width: 1),
        ),
        child: Row(
          children: const [
            Icon(Icons.auto_awesome_outlined,
                color: AppColors.primary, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Demande à l'assistant…",
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            _MOCKBadge(),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward, color: AppColors.ink, size: 18),
          ],
        ),
      ),
    );
  }
}

class _MOCKBadge extends StatelessWidget {
  const _MOCKBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: const Text(
        'MOCK',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.12 * 10,
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  Section header
// ────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.trailing});
  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.12 * 11,
            ),
          ),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  Category tile — white card, soft shadow, indigo on hover
// ────────────────────────────────────────────────────────────────

class _CategoryTile extends StatefulWidget {
  const _CategoryTile(
      {required this.name, required this.icon, required this.onTap});
  final String name;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 116,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _hover ? AppColors.primary : AppColors.borderSubtle,
              width: 1,
            ),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: AppColors.primaryGlow,
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    )
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _hover ? AppColors.primary : AppColors.bgTint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: _hover ? AppColors.onPrimary : AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  FAB — indigo, generous, with soft shadow
// ────────────────────────────────────────────────────────────────

class _PostAdFab extends StatelessWidget {
  const _PostAdFab({required this.user});
  final dynamic user;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGlow,
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          if (user == null) {
            context.push('/login');
          } else {
            context.push('/deposer');
          }
        },
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Déposer une annonce'),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
//  Inline loading
// ────────────────────────────────────────────────────────────────

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
