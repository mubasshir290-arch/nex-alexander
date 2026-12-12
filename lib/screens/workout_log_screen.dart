import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/workout_log.dart';
import '../theme/app_palette.dart';
import '../widgets/ios_widgets.dart';

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  final _exercise = TextEditingController();
  final _weight = TextEditingController();
  final _reps = TextEditingController();
  final _store = WorkoutLogStore();
  List<WorkoutEntry> _entries = [];
  String? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _exercise.dispose();
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final entries = await _store.load();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loaded = true;
    });
  }

  void _add() {
    final weight = double.tryParse(_weight.text.trim());
    final reps = int.tryParse(_reps.text.trim());
    if (weight == null || reps == null) {
      setState(() => _error = 'Enter weight in kg and reps');
      return;
    }
    try {
      final next = WorkoutLog.add(_entries, _exercise.text, weight, reps);
      setState(() {
        _entries = next;
        _error = null;
        _weight.clear();
        _reps.clear();
      });
      _store.save(_entries);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  void _remove(int i) {
    setState(() => _entries = WorkoutLog.remove(_entries, i));
    _store.save(_entries);
  }

  Widget _field(TextEditingController c, String hint, {bool decimal = false}) =>
      TextField(
        controller: c,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        onChanged: (_) => setState(() {}),
        style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
          border: InputBorder.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final typed = _exercise.text.trim();
    final best = typed.isEmpty ? null : WorkoutLog.bestWeight(_entries, typed);

    return NexPage(
      title: 'Workout log',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(_exercise, 'Exercise, e.g. Bench press'),
                _field(_weight, 'Weight (kg)', decimal: true),
                _field(_reps, 'Reps', decimal: false),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _add,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Add set',
                        style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.backgroundStart)),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
              child: Text(_error!,
                  style: GoogleFonts.inter(
                      fontSize: 14, color: AppPalette.textSecondary)),
            ),
          if (_loaded && _entries.isNotEmpty) ...[
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Total volume: ${WorkoutLog.totalVolume(_entries).toStringAsFixed(0)} kg',
                      style: GoogleFonts.inter(
                          fontSize: 16, color: AppPalette.textPrimary)),
                  if (best != null) ...[
                    const SizedBox(height: 6),
                    Text('Best for $typed: ${best.toStringAsFixed(1)} kg',
                        style: GoogleFonts.inter(
                            fontSize: 14, color: AppPalette.textSecondary)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _entries.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_entries[i].exercise,
                                style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: AppPalette.textPrimary)),
                            Text(
                                '${_entries[i].weightKg.toStringAsFixed(1)} kg × ${_entries[i].reps} reps',
                                style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppPalette.textSecondary)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _remove(i),
                        child: Text('Remove',
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppPalette.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
