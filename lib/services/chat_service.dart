import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../utils/exceptions.dart';
import '../utils/validators.dart';
import '../utils/logger.dart';

class ChatService {
  final _uuid = const Uuid();

  final Map<String, Map<String, dynamic>> _mockResponses = {
    'groceries': {
      'text': 'I found these grocery items available nearby:',
      'suggestions': [
        'Fresh Organic Vegetables Pack - \$29.99',
        'Fruit Basket - \$24.99',
        'Daily Essentials Pack - \$49.99'
      ],
    },
    'electrician': {
      'text': 'Here are some available electricians in your area:',
      'suggestions': [
        'Professional Electrician Service - \$85/hr',
        'Emergency Electrician 24/7 - \$120/hr',
        'Home Wiring Expert - \$95/hr'
      ],
    },
    'rental': {
      'text': 'I found these rental properties matching your request:',
      'suggestions': [
        'Modern Studio Apartment - \$1,200/month',
        'Shared Room in Downtown - \$800/month',
        'Private Room with Bath - \$1,000/month'
      ],
    },
  };

  List<ChatMessage> generateResponse(String text) {
    try {
      if (!InputValidator.isValidText(text)) {
        throw InvalidInputException('Input text is empty or invalid');
      }

      AppLogger.info('Generating response for input: $text');
      String responseText = '';
      List<String> suggestions = [];
      text = text.toLowerCase();

    if (text.contains('groceries') || text.contains('food')) {
      responseText = _mockResponses['groceries']!['text'];
      suggestions = List<String>.from(_mockResponses['groceries']!['suggestions']);
    } else if (text.contains('electrician') || text.contains('electrical')) {
      responseText = _mockResponses['electrician']!['text'];
      suggestions = List<String>.from(_mockResponses['electrician']!['suggestions']);
    } else if (text.contains('rent') || text.contains('room')) {
      responseText = _mockResponses['rental']!['text'];
      suggestions = List<String>.from(_mockResponses['rental']!['suggestions']);
    } else {
      responseText = "I'm sorry, I couldn't find what you're looking for. Try asking about groceries, electricians, or rentals.";
      AppLogger.debug('No matching response found for input');
    }

    List<ChatMessage> responses = [
      ChatMessage(
        id: _uuid.v4(),
        text: responseText,
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];

    if (suggestions.isNotEmpty) {
      responses.add(
        ChatMessage(
          id: _uuid.v4(),
          text: '',
          isUser: false,
          timestamp: DateTime.now(),
          suggestions: suggestions,
        ),
      );
    }

    AppLogger.info('Generated ${responses.length} response(s)');
    return responses;
    } catch (e, stackTrace) {
      AppLogger.error('Error generating response', e, stackTrace);
      return [ChatMessage(
        id: _uuid.v4(),
        text: 'Sorry, I encountered an error processing your request. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
      )];
    }
  }
}