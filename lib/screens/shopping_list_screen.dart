import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/shopping_list.dart';
import '../widgets/ios_widgets.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _input = TextEditingController();
  final _store = ShoppingListStore();
  List<ShoppingItem> _items = [];
  String? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await _store.load();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loaded = true;
    });
  }

  void _add() {
    try {
      final next = ShoppingList.add(_items, _input.text);
      setState(() {
        _items = next;
        _error = null;
        _input.clear();
      });
      _store.save(_items);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  void _toggle(int i) {
    setState(() => _items = ShoppingList.toggle(_items, i));
    _store.save(_items);
  }

  void _remove(int i) {
    setState(() => _items = ShoppingList.remove(_items, i));
    _store.save(_items);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    return NexPage(
      title: 'Shopping list',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    onSubmitted: (_) => _add(),
                    style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Add an item',
                      hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _add,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Add',
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
              child: Text(_error!,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            ),
          if (_loaded && _items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('${ShoppingList.remaining(_items)} left',
                style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            const SizedBox(height: 8),
            for (var i = 0; i < _items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _toggle(i),
                          child: Text(
                            _items[i].name,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: _items[i].done ? AppPalette.textSecondary : AppPalette.textPrimary,
                              decoration: _items[i].done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _remove(i),
                        child: Text('Remove',
                            style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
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
