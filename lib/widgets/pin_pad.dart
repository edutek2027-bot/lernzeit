import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A large numeric keypad used for the parent gate and the PIN.
///
/// [onSubmit] is called automatically once [length] digits are entered when
/// [autoSubmit] is true, otherwise via the check button.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.onSubmit,
    this.obscure = true,
    this.autoSubmit = true,
    this.enabled = true,
    this.submitLabel,
  });

  final int length;
  final bool obscure;
  final bool autoSubmit;
  final bool enabled;
  final String? submitLabel;
  final ValueChanged<String> onSubmit;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _value = '';

  void _press(String digit) {
    if (!widget.enabled || _value.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() => _value += digit);
    if (widget.autoSubmit && _value.length == widget.length) _submit();
  }

  void _delete() {
    if (_value.isEmpty) return;
    setState(() => _value = _value.substring(0, _value.length - 1));
  }

  void _submit() {
    if (_value.isEmpty) return;
    final value = _value;
    setState(() => _value = '');
    widget.onSubmit(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget key(String label, {VoidCallback? onTap, Widget? child, String? semantics}) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          width: 76,
          height: 64,
          child: FilledButton.tonal(
            onPressed: widget.enabled ? onTap : null,
            style: FilledButton.styleFrom(padding: EdgeInsets.zero),
            child: Semantics(
              label: semantics,
              child: child ?? Text(label, style: const TextStyle(fontSize: 26)),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 40,
          child: widget.obscure
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Container(
                        margin: const EdgeInsets.all(8),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _value.length ? scheme.primary : null,
                          border: Border.all(color: scheme.primary, width: 2),
                        ),
                      ),
                  ],
                )
              : Text(
                  _value.isEmpty ? '?' : _value,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
        ),
        const SizedBox(height: 12),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final d in row) key(d, onTap: () => _press(d))],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            key(
              '',
              onTap: _delete,
              semantics: 'delete',
              child: const Icon(Icons.backspace_outlined),
            ),
            key('0', onTap: () => _press('0')),
            widget.autoSubmit
                ? const SizedBox(width: 88)
                : key(
                    '',
                    onTap: _submit,
                    semantics: widget.submitLabel,
                    child: const Icon(Icons.check_rounded),
                  ),
          ],
        ),
      ],
    );
  }
}
