import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _instance = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 50,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
    level: Level.debug,
  );

  static Logger get instance => _instance;

  // Prevent instantiation
  AppLogger._();

  static void info(String message) {
    _instance.i(message);
  }

  static void debug(String message) {
    _instance.d(message);
  }

  static void warning(String message) {
    _instance.w(message);
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _instance.e(message, error: error, stackTrace: stackTrace);
  }

  static void verbose(String message) {
    _instance.v(message);
  }

  static void wtf(String message) {
    _instance.wtf(message);
  }
}