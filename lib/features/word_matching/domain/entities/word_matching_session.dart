import 'dart:collection';
import 'dart:math';

import 'word_match_pair.dart';

class WordMatchingSession {
  WordMatchingSession(Iterable<WordMatchPair> pairs, {Random? random})
    : _random = random ?? Random(),
      _deck = List.of(pairs) {
    _deck.shuffle(_random);
    _prepareRound();
  }

  static const roundSize = 6;

  final Random _random;
  final List<WordMatchPair> _deck;
  List<WordMatchPair> _left = const [];
  List<WordMatchPair> _right = const [];
  final _links = <int, int>{};
  int _offset = 0;
  bool _checked = false;
  bool _complete = false;

  List<WordMatchPair> get left => _left;
  List<WordMatchPair> get right => _right;
  late final Map<int, int> links = UnmodifiableMapView(_links);
  bool get checked => _checked;
  bool get isComplete => _complete;
  bool get canCheck => left.isNotEmpty && links.length == left.length;

  Set<int> get incorrectSources =>
      checked ? links.keys.where(isIncorrectLink).toSet() : const {};

  bool isIncorrectLink(int source) {
    final target = links[source];
    return checked && target != null && !_matches(source, target);
  }

  void connect(int source, int target) {
    if (isComplete) return;
    RangeError.checkValidIndex(source, left);
    RangeError.checkValidIndex(target, right);
    _links.removeWhere((_, existingTarget) => existingTarget == target);
    _links[source] = target;
    clearCheck();
  }

  void clearCheck() {
    if (!isComplete) _checked = false;
  }

  void check() {
    if (!canCheck || isComplete) return;
    _checked = true;
    _complete = links.entries.every((link) => _matches(link.key, link.value));
  }

  void nextRound() {
    if (!isComplete) return;
    _offset += left.length;
    if (_offset >= _deck.length) {
      _offset = 0;
      _deck.shuffle(_random);
    }
    _prepareRound();
  }

  bool _matches(int source, int target) => left[source].id == right[target].id;

  void _prepareRound() {
    _left = List.unmodifiable(_deck.skip(_offset).take(roundSize));
    final shuffled = List.of(left)..shuffle(_random);
    final sameOrder = Iterable<int>.generate(
      left.length,
    ).every((index) => left[index].id == shuffled[index].id);
    if (shuffled.length > 1 && sameOrder) {
      shuffled.add(shuffled.removeAt(0));
    }
    _right = List.unmodifiable(shuffled);
    _links.clear();
    _checked = false;
    _complete = false;
  }
}
