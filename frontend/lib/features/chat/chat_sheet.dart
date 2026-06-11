import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/dio_client.dart';
import '../../core/errors/api_exception.dart';
import '../../shared/models/chat_message.dart';
import '../../shared/theme/colors.dart';
import '../../shared/theme/spacing.dart';

class ChatSheet extends ConsumerStatefulWidget {
  const ChatSheet({super.key});

  @override
  ConsumerState<ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends ConsumerState<ChatSheet> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_ChatBubble>[];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messages.add(_ChatBubble(
      role: _Role.assistant,
      text:
          "👋 Bonjour ! Je suis l'assistant LeNouveauCoin. Demande-moi ce que tu veux trouver, ou dis-moi que tu veux vendre.",
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(_ChatBubble(role: _Role.user, text: text));
      _controller.clear();
      _sending = true;
    });
    _scrollToBottom();

    try {
      final api = ref.read(apiClientProvider);
      final r = await api.post<Map<String, dynamic>>(
        '/api/chat',
        data: {'message': text},
      );
      if (r.statusCode == 200 && r.data != null) {
        final resp = ChatResponse.fromJson(r.data!);
        setState(() {
          _messages.add(_ChatBubble(
            role: _Role.assistant,
            text: resp.reply,
            suggestions: resp.suggestions,
          ));
        });
      } else {
        setState(() {
          _messages.add(_ChatBubble(
            role: _Role.assistant,
            text: "Oups, je n'ai pas pu répondre. Réessaie.",
          ));
        });
      }
    } on DioException catch (e) {
      setState(() {
        _messages.add(_ChatBubble(
          role: _Role.assistant,
          text:
              "Pas de connexion au serveur. (${mapDioError(e, status: e.response?.statusCode).kind.name})",
        ));
      });
    } catch (_) {
      setState(() {
        _messages.add(_ChatBubble(
          role: _Role.assistant,
          text: "Erreur inattendue.",
        ));
      });
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: AppColors.bgSurface,
            border: Border(
                top: BorderSide(color: AppColors.primary, width: 2)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.bgSurface,
                  border: Border(
                      bottom: BorderSide(
                          color: AppColors.borderSubtle, width: 1)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius:
                            BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(Icons.auto_awesome_outlined,
                          color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Assistant LeNouveauCoin',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              )),
                          Text('En ligne',
                              style: TextStyle(
                                color: AppColors.teal,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              )),
                        ],
                      ),
                    ),
                    const _MOCKBadge(),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      icon: const Icon(Icons.close,
                          color: AppColors.muted, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) => _messages[i],
                ),
              ),

              // Input
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: AppColors.bgPage,
                  border: Border(
                      top: BorderSide(
                          color: AppColors.borderSubtle, width: 1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _send(),
                        style: const TextStyle(
                            color: AppColors.ink, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Écris un message…',
                          hintStyle: const TextStyle(
                              color: AppColors.mutedSoft),
                          filled: true,
                          fillColor: AppColors.bgSurface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppRadius.pill),
                            borderSide: const BorderSide(
                                color: AppColors.borderDefault, width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppRadius.pill),
                            borderSide: const BorderSide(
                                color: AppColors.borderDefault, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                                AppRadius.pill),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.primaryGlow,
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _sending
                          ? const Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.onPrimary),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Icons.send,
                                  size: 18, color: AppColors.onPrimary),
                              onPressed: _send,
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

enum _Role { user, assistant }

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.role,
    required this.text,
    this.suggestions = const [],
  });

  final _Role role;
  final String text;
  final List<ChatSuggestion> suggestions;

  @override
  Widget build(BuildContext context) {
    final isUser = role == _Role.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : AppColors.bgSurface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppRadius.lg),
                topRight: const Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(isUser ? AppRadius.lg : 6),
                bottomRight: Radius.circular(isUser ? 6 : AppRadius.lg),
              ),
              border: isUser
                  ? null
                  : Border.all(color: AppColors.borderSubtle, width: 1),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.55,
                color: isUser ? AppColors.onPrimary : AppColors.body,
              ),
            ),
          ),
          if (suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: suggestions
                    .map((s) => InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                  color: AppColors.borderDefault, width: 1),
                            ),
                            child: Text(s.label,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink,
                                )),
                          ),
                        ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
