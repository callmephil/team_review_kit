/// How a write to `MemoryComments` fails.
enum MemoryFailure {
  /// Nothing is stored.
  refused,

  /// It is stored, and the person is never told.
  answerLost,
}
