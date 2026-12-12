import '../theme/app_palette.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/habits_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import '../widgets/text_input_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final provider = context.read<HabitsProvider>();
    final name = await showTextInputSheet(
      context,
      title: 'New habit',
      hint: 'e.g. Workout, Read 10 pages',
      actionLabel: 'Add habit',
    );
    if (name != null) await provider.add(name);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final habits = context.watch<HabitsProvider>().habits;
    final done = habits.where((h) => h.completedToday()).length;

    return NexPage(
      title: 'Habits',
      trailing: PressScale(
        onTap: () => _add(context),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: NexIcon('plus', color: accent, size: 28),
        ),
      ),
      child: habits.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NexIcon('habits', color: AppPalette.textSecondary, size: 56),
                  const SizedBox(height: 14),
                  Text('No habits yet',
                      style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textSecondary)),
                  const SizedBox(height: 4),
                  Text('Tap + to add your first one',
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppPalette.textSecondary)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                _Summary(done: done, total: habits.length, accent: accent),
                const SizedBox(height: 16),
                for (final h in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitRow(habit: h, accent: accent),
                  ),
              ],
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int done;
  final int total;
  final Color accent;
  const _Summary({required this.done, required this.total, required this.accent});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Today',
              style: GoogleFonts.inter(fontSize: 13, color: AppPalette.textSecondary)),
          const SizedBox(height: 4),
          Text('$done of $total done',
              style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.textPrimary)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 6,
              backgroundColor: AppPalette.cardFill,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  final Habit habit;
  final Color accent;
  const _HabitRow({required this.habit, required this.accent});

  Future<bool> _confirmDelete(BuildContext context) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.name}" and its history will be removed.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HabitsProvider>();
    final done = habit.completedToday();
    final streak = habit.streak;
    final now = DateTime.now();

    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) => provider.delete(habit.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: AppPalette.silver.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const NexIcon('trash', color: AppPalette.silver, size: 26),
      ),
      child: GlassCard(
        child: Row(
          children: [
            PressScale(
              onTap: () => provider.toggle(habit.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? accent : AppPalette.transparent,
                  border: Border.all(
                    color: done ? accent : AppPalette.textSecondary,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Center(
                        child: NexIcon('check',
                            color: AppPalette.backgroundStart, size: 18, stroke: 2.6),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: AppPalette.textPrimary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      NexIcon('flame',
                          color: streak > 0 ? accent : AppPalette.textSecondary,
                          size: 15),
                      const SizedBox(width: 4),
                      Text(
                        streak == 1 ? '1 day' : '$streak days',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: AppPalette.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (int i = 6; i >= 0; i--)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: habit.completedOn(
                              DateTime(now.year, now.month, now.day - i))
                          ? accent
                          : AppPalette.cardFill,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
