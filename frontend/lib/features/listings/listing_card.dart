import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/dio_client.dart';
import '../../shared/models/listing.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';

/// ListingCard — ThreadWeave + AA style: white card, soft border + shadow,
/// serif price, more breathing room than the dark version.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing});
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final priceFmt = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '',
      decimalDigits: 0,
    );
    final cover = listing.coverImage;
    final fullUrl = cover == null ? null : _absUrl(cover);

    return Material(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/annonce/${listing.id}'),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderSubtle, width: 1),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 6,
                offset: Offset(0, 1),
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.bgTint,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                clipBehavior: Clip.antiAlias,
                child: fullUrl == null
                    ? const Center(
                        child: Icon(Icons.image_outlined,
                            color: AppColors.mutedSoft, size: 28),
                      )
                    : CachedNetworkImage(
                        imageUrl: fullUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const Center(
                            child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary))),
                        errorWidget: (_, __, ___) => const Center(
                          child: Icon(Icons.broken_image_outlined,
                              color: AppColors.mutedSoft, size: 28),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Title + meta + price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (listing.category != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          listing.category!.name.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.12 * 10,
                          ),
                        ),
                      ),
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (listing.city != null && listing.city!.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.place_outlined,
                              size: 13, color: AppColors.muted),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              listing.city!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const Spacer(),
                    Text(
                      '${priceFmt.format(listing.price)} ${listing.currency}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                        letterSpacing: -0.01,
                        fontFamily: 'serif',
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _absUrl(String url) {
    if (url.startsWith('http')) return url;
    return ApiConfig.baseUrl + url;
  }
}
