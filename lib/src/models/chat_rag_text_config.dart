import 'dart:convert';

/// A single RAG document entry.
class RagDocument {
  /// Document title.
  final String title;

  /// Document content.
  final String content;

  const RagDocument({
    required this.title,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'content': content,
      };

  @override
  String toString() => 'RagDocument(title: $title)';
}

/// Configuration for sending a RAG (Retrieval-Augmented Generation) query.
///
/// Corresponds to the ChatRAGText client event in the API documentation.
///
/// The model will summarize and rephrase the provided documents into
/// spoken audio output.
///
/// Example:
/// ```dart
/// final config = ChatRagTextConfig(
///   documents: [
///     RagDocument(
///       title: 'Dialog语音SDK',
///       content: 'Dialog语音对话SDK是基于豆包端到端实时语音大模型...',
///     ),
///   ],
/// );
/// ```
class ChatRagTextConfig {
  /// List of RAG documents to provide as context.
  final List<RagDocument> documents;

  const ChatRagTextConfig({
    required this.documents,
  });

  /// Converts to JSON string for native SDK.
  String toJsonString() {
    final List<Map<String, dynamic>> ragList =
        documents.map((d) => d.toJson()).toList();
    return jsonEncode({
      'external_rag': jsonEncode(ragList),
    });
  }

  @override
  String toString() => 'ChatRagTextConfig(documents: ${documents.length})';
}
