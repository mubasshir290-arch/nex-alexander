import '../theme/app_palette.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/pin_service.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';

enum PinMode {
  /// App lock: check the PIN (biometric allowed if enabled).
  unlock,

  /// Create a new PIN (enter twice).
  setup,

  /// Re-check the current PIN before a sensitive change (no biometric).
  verify,
}

class PinLockScreen extends StatefulWidget {
  final PinMode mode;
  final VoidCallback onSuccess;
  final String? title;
  final bool canCancel;

  const PinLockScreen({
    super.key,
    required this.mode,
    required this.onSuccess,
    this.title,
    this.canCancel = false,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen>
    with SingleTickerProviderStateMixin {
  String _entry = '';
  String? _first;
  String _message = '';
  bool _busy = false;
  bool _bio = false;
  bool _bioBusy = false;
  int _lockSecs = 0;
  Timer? _timer;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _init();
  }

  Future<void> _init() async {
    final secs = await PinService.lockRemainingSeconds();
    final bio = widget.mode == PinMode.unlock
        ? await PinService.biometricEnabled()
        : false;
    if (!mounted) return;
    setState(() => _bio = bio);
    _startLockCountdown(secs);
    if (bio && secs == 0) _tryBiometric();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shake.dispose();
    super.dispose();
  }

  void _startLockCountdown(int secs) {
    _timer?.cancel();
    setState(() => _lockSecs = secs);
    if (secs <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      final left = _lockSecs - 1;
      if (left <= 0) {
        t.cancel();
        setState(() {
          _lockSecs = 0;
          _message = '';
        });
      } else {
        setState(() => _lockSecs = left);
      }
    });
  }

  Future<void> _tryBiometric() async {
    if (_bioBusy || widget.mode != PinMode.unlock) return;
    _bioBusy = true;
    try {
      final auth = LocalAuthentication();
      final can = await auth.canCheckBiometrics;
      if (!can) return;
      final ok = await auth.authenticate(
        localizedReason: 'Unlock Nex',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (ok && mounted) widget.onSuccess();
    } catch (_) {
      // Fall back to the PIN keypad.
    } finally {
      _bioBusy = false;
    }
  }

  String get _title {
    if (widget.title != null) return widget.title!;
    switch (widget.mode) {
      case PinMode.unlock:
        return 'Enter PIN';
      case PinMode.setup:
        return _first == null ? 'Create a PIN' : 'Confirm your PIN';
      case PinMode.verify:
        return 'Enter your PIN';
    }
  }

  void _digit(String d) {
    if (_busy || _lockSecs > 0 || _entry.length >= PinService.pinLength) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entry += d;
      _message = '';
    });
    if (_entry.length == PinService.pinLength) _submit();
  }

  void _backspace() {
    if (_busy || _entry.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _entry = _entry.substring(0, _entry.length - 1));
  }

  Future<void> _submit() async {
    _busy = true;
    final entry = _entry;

    if (widget.mode == PinMode.setup) {
      if (_first == null) {
        if (!mounted) return;
        setState(() {
          _first = entry;
          _entry = '';
          _busy = false;
        });
        return;
      }
      if (_first == entry) {
        await PinService.setPin(entry);
        if (mounted) widget.onSuccess();
        return;
      }
      await _fail('PINs do not match');
      if (mounted) setState(() => _first = null);
      return;
    }

    final ok = await PinService.verify(entry);
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
      return;
    }
    final secs = await PinService.lockRemainingSeconds();
    if (!mounted) return;
    if (secs > 0) {
      await _fail('Too many attempts');
      if (mounted) _startLockCountdown(secs);
    } else {
      await _fail('Incorrect PIN');
    }
  }

  Future<void> _fail(String message) async {
    HapticFeedback.heavyImpact();
    if (!mounted) return;
    setState(() => _message = message);
    await _shake.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _entry = '';
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final message = _lockSecs > 0
        ? 'Try again in ${_lockSecs}s'
        : _message;

    return Scaffold(
      backgroundColor: AppPalette.transparent,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            NexIcon('lock', color: accent, size: 34),
            const SizedBox(height: 18),
            Text(
              _title,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppPalette.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 20,
              child: Text(
                message,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppPalette.silver,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _shake,
              builder: (context, child) {
                final dx = math.sin(_shake.value * math.pi * 6) *
                    12 *
                    (1 - _shake.value);
                return Transform.translate(offset: Offset(dx, 0), child: child);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(PinService.pinLength, (i) {
                  final filled = i < _entry.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? accent : AppPalette.transparent,
                      border: Border.all(
                        color: filled ? accent : AppPalette.textSecondary,
                        width: 1.5,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            _keypad(accent),
            SizedBox(
              height: 64,
              child: widget.canCancel
                  ? Center(
                      child: PressScale(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              color: accent,
                            ),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _keypad(Color accent) {
    Widget key(String d) => _Key(
          onTap: () => _digit(d),
          child: Text(
            d,
            style: GoogleFonts.inter(
              fontSize: 30,
              fontWeight: FontWeight.w300,
              color: AppPalette.textPrimary,
            ),
          ),
        );

    Widget blank() => const SizedBox(width: 76, height: 76);

    Widget row(List<Widget> items) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 22),
                items[i],
              ],
            ],
          ),
        );

    return Column(
      children: [
        row([key('1'), key('2'), key('3')]),
        row([key('4'), key('5'), key('6')]),
        row([key('7'), key('8'), key('9')]),
        row([
          _bio
              ? _Key(
                  filled: false,
                  onTap: _tryBiometric,
                  child: NexIcon('fingerprint', color: accent, size: 30),
                )
              : blank(),
          key('0'),
          _Key(
            filled: false,
            onTap: _backspace,
            child: const NexIcon('backspace', color: AppPalette.textSecondary, size: 28),
          ),
        ]),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool filled;

  const _Key({required this.child, required this.onTap, this.filled = true});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.9,
      onTap: onTap,
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? AppPalette.textPrimary.withOpacity(0.09) : AppPalette.transparent,
        ),
        child: child,
      ),
    );
  }
}
