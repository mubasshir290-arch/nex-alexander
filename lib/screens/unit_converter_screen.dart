import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/unit_converter.dart';
import '../widgets/ios_widgets.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  UnitGroup _group = UnitGroup.length;
  late Unit _from;
  late Unit _to;
  final _input = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    _resetUnits();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _resetUnits() {
    final list = UnitConverter.units[_group]!;
    _from = list.first;
    _to = list[1];
  }

  String _result() {
    final v = double.tryParse(_input.text.trim());
    if (v == null) return 'Enter a number';
    final out = UnitConverter.convert(v, _group, _from, _to);
    return '${_format(out)} ${_to.label.toLowerCase()}';
  }

  static String _format(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e15) {
      return v.toStringAsFixed(0);
    }
    return v
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final units = UnitConverter.units[_group]!;

    return NexPage(
      title: 'Converter',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in UnitGroup.values)
                _Chip(
                  label: UnitConverter.groupName(g),
                  selected: g == _group,
                  accent: accent,
                  onTap: () => setState(() {
                    _group = g;
                    _resetUnits();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _input,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true, signed: true),
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 24, color: AppPalette.textPrimary),
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
                const SizedBox(height: 8),
                _UnitPicker(
                  label: 'From',
                  value: _from,
                  units: units,
                  onChanged: (u) => setState(() => _from = u),
                ),
                const SizedBox(height: 8),
                _UnitPicker(
                  label: 'To',
                  value: _to,
                  units: units,
                  onChanged: (u) => setState(() => _to = u),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Text(
              _result(),
              style: GoogleFonts.inter(
                  fontSize: 22, fontWeight: FontWeight.w600, color: accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitPicker extends StatelessWidget {
  final String label;
  final Unit value;
  final List<Unit> units;
  final ValueChanged<Unit> onChanged;

  const _UnitPicker({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label,
              style: GoogleFonts.inter(fontSize: 13, color: AppPalette.textSecondary)),
        ),
        Expanded(
          child: DropdownButton<Unit>(
            value: value,
            isExpanded: true,
            dropdownColor: AppPalette.silver,
            style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
            underline: const SizedBox.shrink(),
            items: [
              for (final u in units)
                DropdownMenuItem(value: u, child: Text(u.label)),
            ],
            onChanged: (u) {
              if (u != null) onChanged(u);
            },
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? accent.withOpacity(0.2) : AppPalette.cardFill,
        ),
        child: Text(label,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? accent : AppPalette.textSecondary)),
      ),
    );
  }
}
