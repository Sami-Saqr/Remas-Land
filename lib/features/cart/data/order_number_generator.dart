/// Generates unique 12-digit numeric order numbers without static mutable state.
class OrderNumberGenerator {
  OrderNumberGenerator();

  int _sequence = 0;

  /// Returns a 12-digit numeric order number combining timestamp microseconds
  /// with an instance-scoped rollover counter.
  String nextOrderNumber(DateTime now) {
    _sequence = (_sequence + 1) % 1000;
    final micros = now.microsecondsSinceEpoch.toString();
    final timePart = micros.length > 9
        ? micros.substring(micros.length - 9)
        : micros.padLeft(9, '0');
    final seqPart = _sequence.toString().padLeft(3, '0');
    return '$timePart$seqPart';
  }
}
