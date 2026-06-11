import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/dio_client.dart';
import '../../core/widgets/centered_content.dart';
import '../../shared/models/listing.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';
import 'listings_repository.dart';

final listingByIdProvider =
    FutureProvider.family<Listing, String>((ref, id) async {
  return ref.watch(listingsRepositoryProvider).getById(id);
});

class ListingDetailPage extends ConsumerWidget {
  const ListingDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingAsync = ref.watch(listingByIdProvider(id));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: listingAsync.when(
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
        data: (l) {
          final priceFmt = NumberFormat.currency(
            locale: 'fr_FR',
            symbol: '',
            decimalDigits: 0,
          );
          final cover = l.coverImage == null ? null : _absUrl(l.coverImage!);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Photo (full-bleed up to a max)
                CenteredContent(
                  maxWidth: AppSpacing.wideMaxWidth,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        0, AppSpacing.md, 0, AppSpacing.lg),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          color: AppColors.bgTint,
                          child: cover == null
                              ? const Center(
                                  child: Icon(Icons.image_outlined,
                                      color: AppColors.mutedSoft, size: 56),
                                )
                              : CachedNetworkImage(
                                  imageUrl: cover,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => const Center(
                                    child: Icon(Icons.broken_image_outlined,
                                        color: AppColors.mutedSoft, size: 56),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),

                CenteredContent(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (l.category != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              l.category!.name.toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.12 * 10,
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(l.title,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(color: AppColors.ink)),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${priceFmt.format(l.price)} ${l.currency}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w500,
                            color: AppColors.ink,
                            fontFamily: 'serif',
                            letterSpacing: -0.01,
                            height: 1.1,
                          ),
                        ),
                        if (l.city != null && l.city!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              const Icon(Icons.place_outlined,
                                  size: 14, color: AppColors.muted),
                              const SizedBox(width: 4),
                              Text(l.city!,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.muted)),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        const Divider(height: 1),
                        const SizedBox(height: AppSpacing.lg),
                        const Text('DESCRIPTION',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.12 * 11,
                            )),
                        const SizedBox(height: AppSpacing.sm),
                        Text(l.description,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.7,
                                color: AppColors.body)),
                        const SizedBox(height: AppSpacing.xl),
                        const Divider(height: 1),
                        const SizedBox(height: AppSpacing.lg),
                        if (l.user != null) ...[
                          const Text('VENDEUR',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.12 * 11,
                              )),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.bgTint,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  border: Border.all(
                                      color: AppColors.borderSubtle, width: 1),
                                ),
                                child: const Center(
                                  child: Icon(Icons.person_outline,
                                      size: 18, color: AppColors.body),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(l.user!.name,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.ink)),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _absUrl(String url) {
    if (url.startsWith('http')) return url;
    return ApiConfig.baseUrl + url;
  }
}
