import 'dart:math';

/// Makes the ids of new comments and replies on the phone, so sending one
/// again after a lost connection cannot store it twice.
abstract final class CommentId {
  static final _random = Random.secure();

  /// A random UUID, version 4.
  static String next() {
    final hex = [
      for (var place = 0; place < 16; place++)
        _byteAt(place).toRadixString(16).padLeft(2, '0'),
    ].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  /// The seventh and ninth bytes also say which kind of UUID this is.
  static int _byteAt(int place) {
    final byte = _random.nextInt(256);

    return switch (place) {
      6 => byte & 0x0f | 0x40,
      8 => byte & 0x3f | 0x80,
      _ => byte,
    };
  }
}
