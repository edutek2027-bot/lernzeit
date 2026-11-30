import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../l10n/app_localizations.dart';
import '../widgets/pin_pad.dart';
import 'parent_dashboard.dart';

enum _Stage { challenge, createPin, confirmPin, enterPin, dashboard }

/// PIN-protected parent area.
///
/// First use: an arithmetic "grown-up" challenge, then the parent creates a
/// 4-digit PIN. Afterwards the PIN is required. Too many wrong attempts lock
/// the PIN entry for a short time.
class ParentAreaScreen extends StatefulWidget {
  const ParentAreaScreen({super.key, this.random});

  final Random? random;

  @override
  State<ParentAreaScreen> createState() => _ParentAreaScreenState();
}

class _ParentAreaScreenState extends State<ParentAreaScreen> {
  late final Random _rng = widget.random ?? Random();
  late _Stage _stage;
  late int _a;
  late int _b;
  String? _pendingPin;
  String? _error;
  bool _changingPin = false;

  @override
  void initState() {
    super.initState();
    _newChallenge();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decide the first stage once.
    if (!_initialised) {
      _initialised = true;
      _stage = AppScope.read(context).hasPin ? _Stage.enterPin : _Stage.challenge;
    }
  }

  bool _initialised = false;

  void _newChallenge() {
    _a = 6 + _rng.nextInt(4); // 6–9
    _b = 6 + _rng.nextInt(4);
  }

  void _onChallenge(String value) {
    if (int.tryParse(value) == _a * _b) {
      setState(() {
        _error = null;
        _stage = _Stage.createPin;
      });
    } else {
      setState(() {
        _error = AppLocalizations.of(context).parentGateWrong;
        _newChallenge();
      });
    }
  }

  void _onCreatePin(String pin) {
    setState(() {
      _pendingPin = pin;
      _error = null;
      _stage = _Stage.confirmPin;
    });
  }

  Future<void> _onConfirmPin(String pin) async {
    final l = AppLocalizations.of(context);
    if (pin != _pendingPin) {
      setState(() {
        _pendingPin = null;
        _error = l.pinMismatch;
        _stage = _Stage.createPin;
      });
      return;
    }
    await AppScope.read(context).setPin(pin);
    if (!mounted) return;
    setState(() {
      _pendingPin = null;
      _error = null;
      _changingPin = false;
      _stage = _Stage.dashboard;
    });
  }

  void _onEnterPin(String pin) {
    final state = AppScope.read(context);
    final l = AppLocalizations.of(context);
    if (state.verifyPin(pin)) {
      setState(() {
        _error = null;
        _stage = _Stage.dashboard;
      });
      return;
    }
    final lock = state.pinLockRemaining;
    setState(() {
      _error = lock == null ? l.wrongPin : l.pinLocked(lock.inSeconds + 1);
    });
  }

  void _startChangePin() {
    setState(() {
      _changingPin = true;
      _error = null;
      _stage = _Stage.createPin;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_stage == _Stage.dashboard) {
      return ParentDashboard(onChangePin: _startChangePin);
    }

    final (title, pad) = switch (_stage) {
      _Stage.challenge => (
        l.parentGateQuestion(_a, _b),
        PinPad(
          key: const ValueKey('challenge'),
          length: 3,
          obscure: false,
          autoSubmit: false,
          submitLabel: l.check,
          onSubmit: _onChallenge,
        ),
      ),
      _Stage.createPin => (
        l.createPin,
        PinPad(key: const ValueKey('create'), length: 4, onSubmit: _onCreatePin),
      ),
      _Stage.confirmPin => (
        l.confirmPin,
        PinPad(key: const ValueKey('confirm'), length: 4, onSubmit: _onConfirmPin),
      ),
      _ => (l.enterPin, PinPad(key: const ValueKey('enter'), length: 4, onSubmit: _onEnterPin)),
    };

    return Scaffold(
      appBar: AppBar(title: Text(_changingPin ? l.changePin : l.parentGateTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('👨‍👩‍👧', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(
                  height: 32,
                  child: _error == null
                      ? null
                      : Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                ),
                pad,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
