import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/home/home_page.dart';
import '../features/listings/listing_detail_page.dart';
import '../features/listings/my_listings_page.dart';
import '../features/listings/search_page.dart';
import '../features/post/post_listing_page.dart';
import '../shared/theme/colors.dart';

/// App router — public home, search, detail; auth-only for post & my-listings.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Uri.base.path.isEmpty ? '/' : Uri.base.path,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const HomePage(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: '/recherche',
        builder: (_, __) => const SearchPage(),
      ),
      GoRoute(
        path: '/deposer',
        builder: (_, __) => const PostListingPage(),
      ),
      GoRoute(
        path: '/mes-annonces',
        builder: (_, __) => const MyListingsPage(),
      ),
      GoRoute(
        path: '/annonce/:id',
        builder: (_, s) => ListingDetailPage(id: s.pathParameters['id']!),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Page introuvable : ${state.uri}',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ),
    ),

  );
});
