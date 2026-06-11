import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/api_exception.dart';
import '../../core/widgets/centered_content.dart';
import '../../shared/models/category.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';
import '../listings/listings_repository.dart';

class PostListingPage extends ConsumerStatefulWidget {
  const PostListingPage({super.key});

  @override
  ConsumerState<PostListingPage> createState() => _PostListingPageState();
}

class _PostListingPageState extends ConsumerState<PostListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _city = TextEditingController();
  final _postalCode = TextEditingController();
  String? _categoryId;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _city.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      setState(() => _error = "Choisis une catégorie.");
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final l = await ref.read(listingsRepositoryProvider).create(
            categoryId: _categoryId!,
            title: _title.text.trim(),
            description: _description.text.trim(),
            price: double.tryParse(_price.text.replaceAll(',', '.')) ?? 0,
            city: _city.text.trim().isEmpty ? null : _city.text.trim(),
            postalCode: _postalCode.text.trim().isEmpty
                ? null
                : _postalCode.text.trim(),
          );
      ref.invalidate(listingsResultsProvider);
      ref.invalidate(myListingsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce publiée.')),
      );
      context.go('/mes-annonces');
      context.push('/annonce/${l.id}');
    } on ApiException catch (e) {
      setState(() => _error = switch (e.kind) {
            ApiErrorKind.unauthorized => "Connecte-toi pour publier.",
            ApiErrorKind.validation => "Vérifie les champs saisis.",
            _ => "Erreur : ${e.message ?? 'inconnue'}",
          });
    } catch (e) {
      setState(() => _error = "Erreur inattendue : $e");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Nouvelle annonce',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      ),
      body: SafeArea(
        child: CenteredContent(
          maxWidth: AppSpacing.formMaxWidth,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              children: [
                Text('Publie ton annonce',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  "Plus c'est précis, plus ça vend vite.",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                categories.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.primary),
                      ),
                    ),
                  ),
                  error: (e, _) => Text('Catégories indisponibles : $e',
                      style: const TextStyle(color: AppColors.error)),
                  data: (cats) => _CategoryDropdown(
                    categories: cats,
                    value: _categoryId,
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Titre'),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Au moins 2 caractères'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                  minLines: 5,
                  maxLines: 10,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Au moins 2 caractères'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _price,
                  decoration: const InputDecoration(
                    labelText: 'Prix',
                    suffixText: 'EUR',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    final n = double.tryParse(v.replaceAll(',', '.'));
                    if (n == null || n < 0) return 'Prix invalide';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _city,
                        decoration: const InputDecoration(labelText: 'Ville'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: TextFormField(
                        controller: _postalCode,
                        decoration: const InputDecoration(labelText: 'CP'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),

                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(_error!,
                      style: const TextStyle(
                          color: AppColors.error, fontSize: 13)),
                ],
                const SizedBox(height: AppSpacing.xl),

                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.onPrimary),
                        )
                      : const Text('Publier mon annonce'),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  "Les photos seront disponibles dans une prochaine mise à jour.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      dropdownColor: AppColors.bgElevated,
      iconEnabledColor: AppColors.muted,
      decoration: const InputDecoration(labelText: 'Catégorie'),
      items: categories
          .map((c) => DropdownMenuItem<String>(
                value: c.id,
                child: Text(c.name,
                    style: const TextStyle(color: AppColors.ink)),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}
