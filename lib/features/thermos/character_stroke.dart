import 'dart:ui';

import 'character_reaction.dart';

/// Distances use the same 440 × 504 coordinates as the bottle painter.
class CharacterStroke {
  CharacterStroke(Offset start, this.neck, this._since)
    : head = start.dy <= neck,
      _extreme = start.dx;

  final double neck;
  final bool head;
  Duration _since;
  double _extreme;
  int _direction = 0, _turns = 0;
  bool _done = false;

  TouchStyle? move(Offset point, Duration now) {
    if (_done) return null;
    if ((point.dx - 340).abs() > 142 ||
        point.dy < 8 ||
        point.dy > 495 ||
        (head ? point.dy > neck + 18 : point.dy < neck - 18)) {
      _done = true;
      return null;
    }
    if (!head && now - _since > const Duration(milliseconds: 850)) {
      _since = now;
      _direction = _turns = 0;
      _extreme = point.dx;
      return null;
    }
    final dx = point.dx - _extreme;
    if (_direction != 0 && dx.sign == _direction) {
      _extreme = point.dx;
      return null;
    }
    if (dx.abs() < (head ? 26 : 21)) return null;
    _extreme = point.dx;
    if (_direction != 0) _turns++;
    _direction = dx.sign.toInt();
    if (!head && _turns < 2) return null;
    _done = true;
    return head ? TouchStyle.pet : TouchStyle.tickle;
  }
}
