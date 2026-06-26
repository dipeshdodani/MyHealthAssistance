enum MessageRole { user, assistant, system }

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final bool isVoice;
  final String? imageBase64;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.isVoice = false,
    this.imageBase64,
  });

  Map<String, dynamic> toApiMap({bool includeImage = false}) {
    if (imageBase64 != null && includeImage) {
      return {
        'role': role.name,
        'content': [
          {'type': 'text', 'text': content},
          {
            'type': 'image_url',
            'image_url': {'url': 'data:image/jpeg;base64,$imageBase64'},
          },
        ],
      };
    }
    return {'role': role.name, 'content': content};
  }
}
