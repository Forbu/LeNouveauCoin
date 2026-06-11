/// ChatSuggestion — a chip shown under an assistant reply.
class ChatSuggestion {
  const ChatSuggestion({required this.label, required this.kind, required this.value});
  final String label;
  final String kind; // "search" | "category" | "post"
  final String value;

  factory ChatSuggestion.fromJson(Map<String, dynamic> j) => ChatSuggestion(
        label: j['label'] as String,
        kind: j['kind'] as String? ?? 'search',
        value: j['value'] as String? ?? '',
      );
}

/// ChatResponse — reply + suggestions.
class ChatResponse {
  const ChatResponse({required this.reply, required this.suggestions});
  final String reply;
  final List<ChatSuggestion> suggestions;

  factory ChatResponse.fromJson(Map<String, dynamic> j) => ChatResponse(
        reply: j['reply'] as String,
        suggestions: (j['suggestions'] as List<dynamic>? ?? [])
            .map((e) => ChatSuggestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
