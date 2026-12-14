enum TriviaError {
  noConnection('No internet connection.'),
  timeout('The question service took too long to answer.'),
  server('The question service has a problem. Try again later.'),
  tooManyRequests('Too many requests. Wait a few seconds and try again.'),
  noResults('There are not enough questions for this choice.'),
  session('Could not get new questions. Please try again.'),
  notEnoughSaved('Not enough saved questions to play offline.'),
  unknown('Something went wrong while loading questions.');

  const TriviaError(this.message);

  final String message;
}

/// A failure to load trivia, with a message that can be shown to the player.
class TriviaException implements Exception {
  const TriviaException(this.error, [this._message]);

  final TriviaError error;
  final String? _message;

  String get message => _message ?? error.message;

  /// True when the service could not be reached, so saved questions may help.
  bool get canUseCache =>
      error == TriviaError.noConnection ||
      error == TriviaError.timeout ||
      error == TriviaError.server ||
      error == TriviaError.tooManyRequests;

  @override
  String toString() => 'TriviaException(${error.name}): $message';
}
