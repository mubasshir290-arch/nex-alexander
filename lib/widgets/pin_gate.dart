import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import '../screens/pin_lock_screen.dart';
import '../services/pin_service.dart';

/// Wraps the whole app (placed in MaterialApp.builder, above the Navigator).
/// - Locks on launch when a PIN is set.
/// - Re-locks after the app has been in the background for 30 seconds.
/// - While locked, the Android back button is swallowed so it cannot bypass
///   the lock, and nothing underneath can be reached.
class PinGate extends StatefulWidget {
  final Widget child;
  const PinGate({super.key, required this.child});

  @override
  State<PinGate> createState() => _PinGateState();
}

class _PinGateState extends State<PinGate> with WidgetsBindingObserver {
  static const _relockAfter = Duration(seconds: 30);

  bool _checked = false;
  bool _locked = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _check() async {
    final enabled = await PinService.isEnabled();
    if (!mounted) return;
    setState(() {
      _locked = enabled;
      _checked = true;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null && DateTime.now().difference(at) >= _relockAfter) {
        _relock();
      }
    }
  }

  Future<void> _relock() async {
    final enabled = await PinService.isEnabled();
    if (!mounted || !enabled) return;
    setState(() => _locked = true);
  }

  /// Returning true tells Flutter the back press was handled, so while the
  /// lock is showing, back does nothing.
  @override
  Future<bool> didPopRoute() async => _locked || !_checked;

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const DecoratedBox(
        decoration: BoxDecoration(gradient: AppPalette.backgroundGradient),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_locked)
          Positioned.fill(
            child: PinLockScreen(
              mode: PinMode.unlock,
              onSuccess: () => setState(() => _locked = false),
            ),
          ),
      ],
    );
  }
}
