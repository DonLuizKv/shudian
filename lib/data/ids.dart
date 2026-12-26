import 'dart:math';

const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
final _random = Random.secure();

/// A ULID: 26 characters, sortable by creation time, unique without a
/// server (48 bits of milliseconds and 80 random bits).
String newId([DateTime? now]) {
  var time = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final chars = List.filled(26, '0');
  for (var i = 9; i >= 0; i--) {
    chars[i] = _alphabet[time % 32];
    time ~/= 32;
  }
  for (var i = 10; i < 26; i++) {
    chars[i] = _alphabet[_random.nextInt(32)];
  }
  return chars.join();
}
