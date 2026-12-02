import 'dart:math';

class TarotDrawSession {
  TarotDrawSession(this.cardCount, Random random)
    : _deck = List<int>.generate(78, (index) => index)..shuffle(random) {
    RangeError.checkValueInInterval(cardCount, 1, _deck.length);
  }

  final int cardCount;
  final List<int> _deck;
  final _positions = <int>{};

  int get selectedCount => _positions.length;
  bool get isComplete => selectedCount == cardCount;
  bool isSelected(int position) => _positions.contains(position);

  bool select(int position) =>
      !isComplete &&
      position >= 0 &&
      position < _deck.length &&
      _positions.add(position);

  List<int> finish() {
    if (!isComplete) throw StateError('Incomplete Tarot draw');
    return List.unmodifiable(_positions.map((position) => _deck[position]));
  }
}
