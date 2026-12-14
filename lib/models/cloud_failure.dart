/// A cloud request that failed, with a message that can be shown.
class CloudFailure implements Exception {
  const CloudFailure(this.message);

  final String message;

  @override
  String toString() => 'CloudFailure: $message';
}
