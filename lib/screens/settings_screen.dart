import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/pin_service.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import 'pin_lock_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _accents = <Color>[
    Color(0xFF00E5FF),
    Color(0xFF0A84FF),
    Color(0xFF30D158),
    Color(0xFFFF9F0A),
    Color(0xFFFF375F),
    Color(0xFFBF5AF2),
  ];

  bool _pinOn = false;
  bool _bioOn = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final pin = await PinService.isEnabled();
    final bio = await PinService.biometricEnabled();
    if (!mounted) return;
    setState(() {
      _pinOn = pin;
      _bioOn = bio;
    });
  }

  /// Opens the PIN screen full-screen. Resolves true when it succeeds.
  Future<bool> _pinFlow(PinMode mode, {String? title}) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => PinLockScreen(
          mode: mode,
          title: title,
          canCancel: true,
          onSuccess: () => Navigator.of(ctx).pop(true),
        ),
      ),
    );
    return ok ?? false;
  }

  Future<void> _togglePin(bool value) async {
    if (value) {
      if (await _pinFlow(PinMode.setup)) await _refresh();
    } else {
      final ok = await _pinFlow(PinMode.verify, title: 'Enter current PIN');
      if (ok) {
        await PinService.clear();
        await _refresh();
      }
    }
  }

  Future<void> _changePin() async {
    final ok = await _pinFlow(PinMode.verify, title: 'Enter current PIN');
    if (!ok || !mounted) return;
    await _pinFlow(PinMode.setup);
    await _refresh();
  }

  Future<void> _toggleBiometric(bool value) async {
    if (!value) {
      await PinService.setBiometric(false);
      await _refresh();
      return;
    }
    try {
      final auth = LocalAuthentication();
      final can = await auth.canCheckBiometrics;
      if (!can) {
        _snack('Biometrics are not set up on this device');
        return;
      }
      final ok = await auth.authenticate(
        localizedReason: 'Confirm to enable biometric unlock',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (ok) {
        await PinService.setBiometric(true);
        await _refresh();
      }
    } catch (_) {
      _snack('Could not enable biometric unlock');
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final accent = theme.accent;

    return NexPage(
      title: 'Settings',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const _SectionTitle('Security'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingRow(
                  icon: 'lock',
                  label: 'PIN lock',
                  accent: accent,
                  trailing: CupertinoSwitch(
                    value: _pinOn,
                    activeColor: accent,
                    onChanged: _togglePin,
                  ),
                ),
                if (_pinOn) ...[
                  const _Divider(),
                  _SettingRow(
                    icon: 'settings',
                    label: 'Change PIN',
                    accent: accent,
                    onTap: _changePin,
                    trailing: const NexIcon('chevron',
                        color: Colors.white38, size: 18),
                  ),
                  const _Divider(),
                  _SettingRow(
                    icon: 'fingerprint',
                    label: 'Biometric unlock',
                    accent: accent,
                    trailing: CupertinoSwitch(
                      value: _bioOn,
                      activeColor: accent,
                      onChanged: _toggleBiometric,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Turning off or changing the PIN always asks for the current PIN.',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white38),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Appearance'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    NexIcon('palette', color: accent, size: 22),
                    const SizedBox(width: 12),
                    Text('Accent color',
                        style: GoogleFonts.inter(
                            fontSize: 17, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final c in _accents)
                      PressScale(
                        onTap: () => theme.setAccent(c),
                        child: Container(
                          width: 40,
                          height: 40,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: c.value == accent.value
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration:
                                BoxDecoration(shape: BoxShape.circle, color: c),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('About'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: _SettingRow(
              icon: 'info',
              label: 'Nex Alexander',
              accent: accent,
              trailing: Text('1.0.0',
                  style:
                      GoogleFonts.inter(fontSize: 15, color: Colors.white54)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: Colors.white38,
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(left: 54),
      color: Colors.white.withOpacity(0.07),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String icon;
  final String label;
  final Color accent;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.accent,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          NexIcon(icon, color: accent, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: GoogleFonts.inter(fontSize: 17, color: Colors.white)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
    if (onTap == null) return row;
    return PressScale(scale: 0.99, onTap: onTap, child: row);
  }
}
