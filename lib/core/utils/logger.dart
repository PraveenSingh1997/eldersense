import 'package:logger/logger.dart';

/// Shared logger. Avoid `print` anywhere in the app.
final Logger log = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    colors: true,
    printEmojis: false,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
  ),
);
