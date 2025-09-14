class Message {
  final String id;
  final String message;
  final String sendBy; // Assuming '1' for user, others for bot/system
  final DateTime createdAt;

  Message({
    required this.id,
    required this.message,
    required this.sendBy,
    required this.createdAt,
  });

  @override
  String toString() {
    return 'Message(id: $id, message: "$message", sendBy: $sendBy, createdAt: $createdAt)';
  }
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? suggestions;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.suggestions,
  });

  factory ChatMessage.fromMessage(Message message) {
    return ChatMessage(
      id: message.id,
      text: message.message,
      isUser: message.sendBy == '1', // '1' is user ID
      timestamp: message.createdAt,
      suggestions: null, // Assuming no suggestions from raw Message
    );
  }

  @override
  String toString() {
    return 'ChatMessage(id: $id, text: "$text", isUser: $isUser, timestamp: $timestamp, suggestions: $suggestions)';
  }
}

void main() {
  // Example usage of ChatMessage class
  final message1 = ChatMessage(
    id: 'msg1',
    text: 'Hello, how can I help you today?',
    isUser: false,
    timestamp: DateTime.now(),
    suggestions: ['Account Balance', 'Transfer Funds', 'Contact Support'],
  );

  final message2 = ChatMessage(
    id: 'msg2',
    text: 'I\'d like to check my account balance.',
    isUser: true,
    timestamp: DateTime.now().add(const Duration(seconds: 30)),
  );

  print('Message 1: $message1');
  print('Message 2: $message2');

  // You can easily create a list of messages
  final chatHistory = <ChatMessage>[];
  chatHistory.add(message1);
  chatHistory.add(message2);

  print('\nChat History:');
  for (var message in chatHistory) {
    print('- ${message.text} (from ${message.isUser ? 'User' : 'Bot'})');
  }

  // Demonstrate creating a message with no suggestions
  final message3 = ChatMessage(
    id: 'msg3',
    text: 'What is your name?',
    isUser: false,
    timestamp: DateTime.now().add(const Duration(minutes: 1)),
  );
  print('\nMessage 3: $message3');

  // Demonstrate creating ChatMessage from a raw Message
  final rawMessage = Message(
    id: 'raw_msg_4',
    message: 'Can I reset my password?',
    sendBy: '1', // User ID
    createdAt: DateTime.now().add(const Duration(minutes: 2)),
  );
  print('\nRaw Message: $rawMessage');

  final chatMessageFromRaw = ChatMessage.fromMessage(rawMessage);
  print('ChatMessage from raw: $chatMessageFromRaw');
}