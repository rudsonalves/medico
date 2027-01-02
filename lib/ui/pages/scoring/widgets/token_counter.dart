import 'dart:async';

import 'package:material_ui/material_ui.dart';

class TokenCounter extends StatefulWidget {
  final String label;
  final String asset;
  final int count;
  final int? maximum;
  final bool countInsideToken;
  final ValueChanged<int>? onChanged;

  const TokenCounter({
    super.key,
    required this.label,
    required this.asset,
    required this.count,
    this.maximum,
    this.countInsideToken = false,
    this.onChanged,
  });

  @override
  State<TokenCounter> createState() => _TokenCounterState();
}

class _TokenCounterState extends State<TokenCounter> {
  Timer? _repeat;
  late int _value;
  int _ticks = 0;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _value = widget.count;
  }

  @override
  void didUpdateWidget(TokenCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_holding && widget.count != oldWidget.count) _value = widget.count;
    if (widget.onChanged != null && oldWidget.onChanged == null) {
      _value = widget.count;
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  void _step(int direction) {
    final next = (_value + direction).clamp(0, widget.maximum ?? 999999);
    if (next != _value) setState(() => _value = next);
  }

  void _tap(int direction) {
    _step(direction);
    widget.onChanged?.call(_value);
  }

  void _start(int direction) {
    _repeat?.cancel();
    _holding = true;
    _ticks = 0;
    _step(direction);
    _repeat = Timer.periodic(const Duration(milliseconds: 80), (_) {
      _ticks++;
      final amount = _ticks < 8 ? 1 : (_ticks < 18 ? 2 : 3);
      for (var i = 0; i < amount; i++) {
        _step(direction);
      }
    });
  }

  void _finish() {
    _repeat?.cancel();
    _repeat = null;
    if (!_holding) return;
    _holding = false;
    if (_value != widget.count) widget.onChanged?.call(_value);
  }

  Widget _button(int direction) {
    final enabled =
        widget.onChanged != null &&
        (direction > 0
            ? widget.maximum == null || _value < widget.maximum!
            : _value > 0);
    final tooltip = '${direction > 0 ? 'Aumentar' : 'Reduzir'} ${widget.label}';
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => _tap(direction) : null,
        onLongPressStart: enabled ? (_) => _start(direction) : null,
        onLongPressEnd: enabled ? (_) => _finish() : null,
        onLongPressCancel: enabled ? _finish : null,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            direction > 0
                ? Icons.add_circle_outline
                : Icons.remove_circle_outline,
            color: enabled ? null : Theme.of(context).disabledColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.label),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(-1),
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(widget.asset, width: 64, height: 64),
                if (widget.countInsideToken)
                  Text(
                    '$_value',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 12,
                      child: Text(
                        '$_value',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _button(1),
        ],
      ),
    ],
  );
}
