import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/memory_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import 'chat_screen.dart';
import 'calls_screen.dart';
import 'finance_screen.dart';
import 'subscription_screen.dart';
import 'unit_converter_screen.dart';
import 'password_check_screen.dart';
import 'expiry_screen.dart';
import 'calculator_screen.dart';
import 'bill_split_screen.dart';
import 'random_picker_screen.dart';
import 'tip_calculator_screen.dart';
import 'dice_roller_screen.dart';
import 'shopping_list_screen.dart';
import 'lap_timer_screen.dart';
import 'unit_price_screen.dart';
import 'text_stats_screen.dart';
import 'percent_calc_screen.dart';
import 'age_calc_screen.dart';
import 'countdown_screen.dart';
import 'password_generator_screen.dart';
import 'morse_screen.dart';
import 'dropship_screen.dart';
import 'rest_timer_screen.dart';
import 'position_size_screen.dart';
import 'workout_log_screen.dart';
import 'trade_journal_screen.dart';
import 'tally_screen.dart';
import 'habits_screen.dart';
import 'memory_screen.dart';
import 'notepad_screen.dart';
import 'pomodoro_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning, Sir';
    if (h < 17) return 'Good afternoon, Sir';
    return 'Good evening, Sir';
  }

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    return Scaffold(
      backgroundColor: AppPalette.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
          child: Column(
            children: [
              Text('NEX',
                  style: GoogleFonts.orbitron(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: accent,
                      letterSpacing: 8)),
              const SizedBox(height: 8),
              Text(_greeting(),
                  style:
                      GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
              const SizedBox(height: 44),
              PressScale(
                scale: 0.94,
                onTap: () => _go(context, const ChatScreen()),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: accent.withOpacity(0.3),
                          blurRadius: 30,
                          spreadRadius: 5),
                    ],
                  ),
                  child: Center(
                    child: NexIcon('mic', color: accent, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 44),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _Tile(
                    label: 'Habits',
                    icon: 'habits',
                    accent: accent,
                    onTap: () => _go(context, const HabitsScreen()),
                  ),
                  _Tile(
                    label: 'Notepad',
                    icon: 'note',
                    accent: accent,
                    onTap: () => _go(context, const NotepadScreen()),
                  ),
                  _Tile(
                    label: 'Focus',
                    icon: 'timer',
                    accent: accent,
                    onTap: () => _go(context, const PomodoroScreen()),
                  ),
                  _Tile(
                    label: 'Calls',
                    icon: 'phone',
                    accent: accent,
                    onTap: () => _go(context, const CallsScreen()),
                  ),
                  _Tile(
                    label: 'Finance',
                    icon: 'wallet',
                    accent: accent,
                    onTap: () => _go(context, const FinanceScreen()),
                  ),
                  _Tile(
                    label: 'Subscriptions',
                    icon: 'wallet',
                    accent: accent,
                    onTap: () => _go(context, const SubscriptionScreen()),
                  ),
                  _Tile(
                    label: 'Converter',
                    icon: 'settings',
                    accent: accent,
                    onTap: () => _go(context, const UnitConverterScreen()),
                  ),
                  _Tile(
                    label: 'Password check',
                    icon: 'lock',
                    accent: accent,
                    onTap: () => _go(context, const PasswordCheckScreen()),
                  ),
                  _Tile(
                    label: 'Expiry',
                    icon: 'info',
                    accent: accent,
                    onTap: () => _go(context, const ExpiryScreen()),
                  ),
                  _Tile(
                    label: 'Calculator',
                    icon: 'timer',
                    accent: accent,
                    onTap: () => _go(context, const CalculatorScreen()),
                  ),
                  _Tile(
                    label: 'Split bill',
                    icon: 'wallet',
                    accent: accent,
                    onTap: () => _go(context, const BillSplitScreen()),
                  ),
                  _Tile(
                    label: 'Random picker',
                    icon: 'check',
                    accent: accent,
                    onTap: () => _go(context, const RandomPickerScreen()),
                  ),
                  _Tile(
                    label: 'Tip calculator',
                    icon: 'wallet',
                    accent: accent,
                    onTap: () => _go(context, const TipCalculatorScreen()),
                  ),
                  _Tile(
                    label: 'Dice roller',
                    icon: 'plus',
                    accent: accent,
                    onTap: () => _go(context, const DiceRollerScreen()),
                  ),
                  _Tile(
                    label: 'Shopping list',
                    icon: 'note',
                    accent: accent,
                    onTap: () => _go(context, const ShoppingListScreen()),
                  ),
                  _Tile(
                    label: 'Stopwatch',
                    icon: 'timer',
                    accent: accent,
                    onTap: () => _go(context, const LapTimerScreen()),
                  ),
                  _Tile(
                    label: 'Unit price',
                    icon: 'info',
                    accent: accent,
                    onTap: () => _go(context, const UnitPriceScreen()),
                  ),
                  _Tile(
                    label: 'Text stats',
                    icon: 'memory',
                    accent: accent,
                    onTap: () => _go(context, const TextStatsScreen()),
                  ),
                  _Tile(
                    label: 'Percentage',
                    icon: 'settings',
                    accent: accent,
                    onTap: () => _go(context, const PercentCalcScreen()),
                  ),
                  _Tile(
                    label: 'Age calculator',
                    icon: 'habits',
                    accent: accent,
                    onTap: () => _go(context, const AgeCalcScreen()),
                  ),
                  _Tile(
                    label: 'Countdown',
                    icon: 'chevron',
                    accent: accent,
                    onTap: () => _go(context, const CountdownScreen()),
                  ),
                  _Tile(
                    label: 'Password generator',
                    icon: 'lock',
                    accent: accent,
                    onTap: () => _go(context, const PasswordGeneratorScreen()),
                  ),
                  _Tile(
                    label: 'Morse code',
                    icon: 'phone',
                    accent: accent,
                    onTap: () => _go(context, const MorseScreen()),
                  ),
                  _Tile(
                    label: 'Dropship profit',
                    icon: 'wallet',
                    accent: accent,
                    onTap: () => _go(context, const DropshipScreen()),
                  ),
                  _Tile(
                    label: 'Rest timer',
                    icon: 'timer',
                    accent: accent,
                    onTap: () => _go(context, const RestTimerScreen()),
                  ),
                  _Tile(
                    label: 'Position size',
                    icon: 'info',
                    accent: accent,
                    onTap: () => _go(context, const PositionSizeScreen()),
                  ),
                  _Tile(
                    label: 'Workout log',
                    icon: 'check',
                    accent: accent,
                    onTap: () => _go(context, const WorkoutLogScreen()),
                  ),
                  _Tile(
                    label: 'Trade journal',
                    icon: 'habits',
                    accent: accent,
                    onTap: () => _go(context, const TradeJournalScreen()),
                  ),
                  _Tile(
                    label: 'Tally',
                    icon: 'timer',
                    accent: accent,
                    onTap: () => _go(context, const TallyScreen()),
                  ),
                  _Tile(
                    label: 'Settings',
                    icon: 'settings',
                    accent: accent,
                    onTap: () => _go(context, const SettingsScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PressScale(
                onTap: () => _go(context, const MemoryScreen()),
                child: GlassCard(
                  child: Row(
                    children: [
                      NexIcon('memory', color: accent, size: 30),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Memory',
                                style: GoogleFonts.inter(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: AppPalette.textPrimary)),
                            const SizedBox(height: 2),
                            Text(
                              '${context.watch<MemoryProvider>().count} memories, never forgotten',
                              style: GoogleFonts.inter(
                                  fontSize: 13, color: AppPalette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const NexIcon('chevron', color: AppPalette.textSecondary, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final String icon;
  final Color accent;
  final VoidCallback onTap;

  const _Tile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            NexIcon(icon, color: accent, size: 30),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textPrimary)),
          ],
        ),
      ),
    );
  }
}
