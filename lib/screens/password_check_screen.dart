import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/password_strength.dart';
import '../widgets/ios_widgets.dart';

class PasswordCheckScreen extends StatefulWidget {
  const PasswordCheckScreen({super.key});

  @override
  State<PasswordCheckScreen> createState() => _PasswordCheckScreenState();
}

class _PasswordCheckScreenState extends State<PasswordCheckScreen> {
  final _controller = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _controller.clear();
    _controller.dispose();
    super.dispose();
  }

  Color _colorFor(StrengthLevel l) {
    switch (l) {
      case StrengthLevel.veryWeak:
      case StrengthLevel.weak:
        return AppPalette.silver;
      case StrengthLevel.fair:
        return AppPalette.silver;
      case StrengthLevel.strong:
      case StrengthLevel.veryStrong:
        return AppPalette.silver;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final result = PasswordStrength.check(_controller.text);
    final color = _colorFor(result.level);
    final filled = _controller.text.isEmpty ? 0.0 : (result.level.index + 1) / 5;

    return NexPage(
      title: 'Password check',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  obscureText: _hidden,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 18, color: AppPalette.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Type a password',
                    hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                    border: InputBorder.none,
                    suffixIcon: IconButton(
                      icon: Icon(
                          _hidden ? Icons.visibility_off : Icons.visibility,
                          color: AppPalette.textSecondary),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: filled,
                    minHeight: 8,
                    backgroundColor: AppPalette.cardFill,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _controller.text.isEmpty
                      ? 'Nothing typed yet'
                      : PasswordStrength.label(result.level),
                  style: GoogleFonts.inter(
                      fontSize: 17, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
          ),
          if (result.tips.isNotEmpty) ...[
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final t in result.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(t,
                          style: GoogleFonts.inter(
                              fontSize: 14, color: AppPalette.textSecondary)),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Checked on this phone only. Nothing you type is saved or sent anywhere.',
              style: GoogleFonts.inter(
                  fontSize: 13, color: accent.withOpacity(0.8)),
            ),
          ),
        ],
      ),
    );
  }
}
