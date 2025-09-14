import 'dart:io';
import 'dart:async';

/// Data model for a chat user.
class User {
  final String id;
  final String name;

  User({required this.id, required this.name});
}

/// Data model for a chat message.
class Message {
  final String text;
  final User sender;
  final DateTime timestamp;

  Message({required this.text, required this.sender, required this.timestamp});
}

/// Manages the state and logic for the chat, including messages and simulated AI responses.
///
/// This class uses a [StreamController] to notify listeners of changes to the
/// message list, allowing for a reactive command-line interface.
class ChatProvider {
  final User _currentUser = User(id: 'user_1', name: 'You');
  final User _aiUser = User(id: 'ai_1', name: 'AI Assistant');

  final List<Message> _messages = <Message>[];
  final StreamController<List<Message>> _messageStreamController =
      StreamController<List<Message>>.broadcast();

  User get user => _currentUser;

  /// Returns an unmodifiable list of messages, ordered chronologically from oldest to newest.
  List<Message> get messages => List<Message>.unmodifiable(_messages);

  /// Stream to listen for updates to the message list.
  ///
  /// Emits a new unmodifiable list of all messages whenever the chat state changes.
  Stream<List<Message>> get messageStream => _messageStreamController.stream;

  ChatProvider() {
    // Initialize with an opening message from the AI.
    _messages.add(Message(
      text: "Hello! How can I help you today?",
      sender: _aiUser,
      timestamp: DateTime.now(),
    ));
    _messageStreamController.add(List.unmodifiable(_messages)); // Notify initial state
  }

  /// Sends a message from the current user and triggers an AI response.
  void sendMessage(String text) {
    if (text.trim().isEmpty) {
      return;
    }

    final Message userMessage = Message(
      text: text.trim(),
      sender: _currentUser,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    _messageStreamController.add(List.unmodifiable(_messages)); // Notify listeners

    _simulateAiResponse(userMessage.text);
  }

  /// Simulates an AI response based on the user's message.
  void _simulateAiResponse(String userText) {
    Future<void>.delayed(const Duration(seconds: 1), () {
      String aiResponse;
      final String lowerCaseUserText = userText.toLowerCase();

      if (lowerCaseUserText.contains('hello') || lowerCaseUserText.contains('hi')) {
        aiResponse = "Hi there! I'm an AI assistant. How can I assist you?";
      } else if (lowerCaseUserText.contains('weather')) {
        aiResponse = "I don't have real-time weather data, but I can tell you it's a lovely day to chat!";
      } else if (lowerCaseUserText.contains('time')) {
        aiResponse =
            "The current time is ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}.";
      } else if (lowerCaseUserText.contains('your name')) {
        aiResponse = "I am an AI assistant, I don't have a name.";
      } else if (lowerCaseUserText.contains('dart')) {
        aiResponse =
            "Dart is a client-optimized language for fast apps on any platform. It's developed by Google and used for Flutter, server-side, and web development. It's great!";
      } else {
        aiResponse = "That's an interesting thought! Could you tell me more?";
      }

      final Message aiMessage = Message(
        text: aiResponse,
        sender: _aiUser,
        timestamp: DateTime.now().add(const Duration(seconds: 1)),
      );
      _messages.add(aiMessage);
      _messageStreamController.add(List.unmodifiable(_messages)); // Notify listeners
    });
  }

  /// Clears all messages from the chat and adds a new initial message from the AI.
  void clearChat() {
    _messages.clear();
    _messages.add(Message(
      text: "Chat cleared. How can I help you today?",
      sender: _aiUser,
      timestamp: DateTime.now(),
    ));
    _messageStreamController.add(List.unmodifiable(_messages)); // Notify listeners
  }

  /// Disposes resources, especially the stream controller, to prevent memory leaks.
  void dispose() {
    _messageStreamController.close();
  }
}

/// The main entry point for the command-line chat application.
Future<void> main() async {
  final chatProvider = ChatProvider();
  StreamSubscription<List<Message>>? messageSubscription;

  /// Prints the entire chat history to the console, attempting to clear previous output.
  void printChatMessages(List<Message> messages) {
    // Clear the console by printing many newlines to scroll previous content out of view.
    // This is a cross-platform approach for basic terminal output.
    print('\n' * 50);

    print('╔═════════════════════════════════════════╗');
    print('║                 AI Chat                 ║');
    print('╚═════════════════════════════════════════╝');

    for (final message in messages) {
      final senderName = message.sender.name;
      final time =
          '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';
      print('[$time] $senderName: ${message.text}');
    }
    print('-------------------------------------------');
  }

  // Listen to message updates from the ChatProvider and print them.
  messageSubscription = chatProvider.messageStream.listen((messages) {
    printChatMessages(messages);
    stdout.write('You: '); // Reprint the input prompt after messages are displayed
  });

  // Allow a very short delay for the initial message to be processed and printed
  // by the stream listener before the input loop starts.
  await Future.delayed(Duration.zero);

  // Main loop for user input.
  stdout.write('You: '); // Initial prompt for the user
  while (true) {
    String? input = stdin.readLineSync(); // Read a line from standard input

    if (input == null || input.toLowerCase() == 'exit') {
      print('Exiting chat. Goodbye!');
      break; // Exit the loop and terminate the application
    } else if (input.toLowerCase() == 'clear') {
      chatProvider.clearChat();
    } else {
      chatProvider.sendMessage(input);
    }
    // The stream listener will automatically re-print the chat and prompt
    // when a new message (including AI's response) is added.
  }

  // Clean up resources when the application exits.
  await messageSubscription.cancel(); // Cancel the stream subscription
  chatProvider.dispose(); // Dispose the chat provider's resources
}