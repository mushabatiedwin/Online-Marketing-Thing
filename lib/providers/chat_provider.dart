import 'dart:async';
import 'dart:convert'; // For LineSplitter
import 'dart:io'; // For stdin, stdout, SystemEncoding

// --- Custom Type Definitions (replaces flutter_chat_types) ---

/// Represents a user in the chat.
class User {
  final String id;
  final String? name;

  const User({required this.id, this.name});

  @override
  String toString() => name != null ? '$name (ID: $id)' : 'User (ID: $id)';
}

/// Abstract base class for all chat messages.
abstract class Message {
  final User author;
  final int createdAt; // Unix timestamp in milliseconds
  final String id;

  Message({
    required this.author,
    required this.createdAt,
    required this.id,
  });

  /// Provides a formatted string for displaying the message in a console.
  String toDisplayString();
}

/// Represents a text message in the chat.
class TextMessage extends Message {
  final String text;

  TextMessage({
    required super.author,
    required super.createdAt,
    required super.id,
    required this.text,
  });

  @override
  String toDisplayString() {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(createdAt);
    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    return '[${author.name ?? author.id}] ($time): $text';
  }
}

/// Represents a partial text input, typically used when sending a message.
class PartialText {
  final String text;
  const PartialText({required this.text});
}

// --- Simple ID Generator (replaces Uuid) ---

/// Generates a unique ID using the current microsecond epoch.
/// Sufficient for simple, non-distributed unique ID generation.
String generateId() {
  return DateTime.now().microsecondsSinceEpoch.toString();
}

// --- Chat Service Implementation ---

/// A service responsible for generating bot responses based on user input.
class ChatService {
  /// Generates a list of string responses for a given user message.
  List<String> generateResponse(String message) {
    message = message.toLowerCase().trim();
    if (message.contains('hello') || message.contains('hi')) {
      return ['Hi there!', 'How can I help you today?'];
    } else if (message.contains('how are you')) {
      return ["I'm a bot, so I don't have feelings, but I'm ready to assist!"];
    } else if (message.contains('weather')) {
      return ['I cannot provide real-time weather information.'];
    } else if (message.contains('time')) {
      return [
        'The current time is ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}.'
      ];
    } else if (message.contains('dart')) {
      return [
        'Dart is a client-optimized language for fast apps on any platform.'
      ];
    } else if (message.contains('quit') || message.contains('exit')) {
      return ['Goodbye!'];
    }
    return ["I'm sorry, I don't understand that.", "Can you please rephrase?"];
  }
}

// --- Chat Provider Logic (no ChangeNotifier) ---

/// Manages the state and logic for the chat, including sending messages
/// and receiving bot responses.
class ChatProvider {
  final List<Message> _messages = [];
  final ChatService _chatService = ChatService();

  // Predefined users for the chat interaction
  final User _currentUser = const User(id: '1', name: 'User');
  final User _botUser = const User(id: '2', name: 'Bot');

  /// Provides an unmodifiable list of current messages.
  List<Message> get messages => List.unmodifiable(_messages);

  /// Provides the current user.
  User get user => _currentUser;

  /// Handles sending a message from the current user and generates a bot response.
  ///
  /// Messages are added to the internal list in reverse chronological order
  /// (newest at index 0).
  Future<void> sendMessage(PartialText partialText) async {
    if (partialText.text.trim().isEmpty) return;

    // Create user message
    final userMessage = TextMessage(
      author: _currentUser,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: generateId(),
      text: partialText.text,
    );

    _messages.insert(0, userMessage);

    // Simulate bot response delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Get response(s) from ChatService
    final responses = _chatService.generateResponse(partialText.text);

    for (final responseText in responses) {
      final botMessage = TextMessage(
        author: _botUser,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: generateId(),
        text: responseText,
      );
      _messages.insert(0, botMessage);
    }
  }

  /// Clears all messages from the chat.
  void clearChat() {
    _messages.clear();
  }
}

// --- Main execution for CLI demonstration ---

Future<void> main() async {
  final chatProvider = ChatProvider();

  print('Simple Dart Chatbot CLI');
  print('Type your message and press Enter. Type "quit" or "exit" to end.');
  print('----------------------------------------------------');

  /// Displays the current chat history in chronological order.
  void displayMessages() {
    print('\n--- Chat History ---');
    if (chatProvider.messages.isEmpty) {
      print('(No messages yet)');
    } else {
      // Display messages from oldest to newest
      for (final msg in chatProvider.messages.reversed) {
        print(msg.toDisplayString());
      }
    }
    print('--------------------\n');
  }

  // Initial display of messages (will be empty)
  displayMessages();
  stdout.write('You: '); // Prompt for user input

  // Read user input line by line
  await for (String? line
      in stdin.transform(SystemEncoding().decoder).transform(const LineSplitter())) {
    final trimmedLine = line?.trim();

    if (trimmedLine == null ||
        trimmedLine.toLowerCase() == 'quit' ||
        trimmedLine.toLowerCase() == 'exit') {
      print('Exiting chat.');
      break; // Exit the loop and end the program
    }

    // Send user message
    final userMessage = PartialText(text: trimmedLine);
    await chatProvider.sendMessage(userMessage);

    // Display updated chat history and prompt for next input
    displayMessages();
    stdout.write('You: ');
  }
}