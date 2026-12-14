/// Network settings, chosen when the app is built:
/// `flutter run --dart-define=APP_ENV=prod`
class Environment {
  const Environment._({
    required this.baseUrl,
    required this.timeout,
    required this.logRequests,
  });

  static const dev = Environment._(
    baseUrl: 'https://opentdb.com/',
    timeout: Duration(seconds: 15),
    logRequests: true,
  );

  static const prod = Environment._(
    baseUrl: 'https://opentdb.com/',
    timeout: Duration(seconds: 10),
    logRequests: false,
  );

  static Environment named(String name) => name == 'prod' ? prod : dev;

  static Environment get current =>
      named(const String.fromEnvironment('APP_ENV', defaultValue: 'dev'));

  final String baseUrl;
  final Duration timeout;
  final bool logRequests;

  Map<String, String> get headers => const {'Accept': 'application/json'};

  /// Open Trivia DB allows one question request every 5 seconds per address.
  /// The extra fraction covers differences in network delay.
  Duration get requestSpacing => const Duration(milliseconds: 5200);
}
