import '../theme/app_palette.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _ctrl;
  late final NotesProvider _notes;
  String? _id;
  bool _pinned = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _notes = context.read<NotesProvider>();
    _id = widget.note?.id;
    _pinned = widget.note?.pinned ?? false;
    _ctrl = TextEditingController(text: widget.note?.text ?? '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  /// Writes the current text. Empty text removes the note (or never creates it).
  void _save() {
    _debounce?.cancel();
    final text = _ctrl.text;
    if (text.trim().isEmpty) {
      if (_id != null) {
        _notes.delete(_id!);
        _id = null;
      }
      return;
    }
    if (_id == null) {
      _id = _notes.add(text).id;
    } else {
      _notes.update(_id!, text);
    }
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _save);
  }

  void _togglePin() {
    _save();
    final id = _id;
    if (id == null) return;
    setState(() => _pinned = _notes.togglePin(id));
  }

  void _delete() {
    _debounce?.cancel();
    if (_id != null) {
      _notes.delete(_id!);
      _id = null;
    }
    _ctrl.clear();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) => _save(),
      child: Scaffold(
        backgroundColor: AppPalette.transparent,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    PressScale(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: NexIcon('back', color: accent, size: 26),
                      ),
                    ),
                    const Spacer(),
                    PressScale(
                      onTap: _togglePin,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: NexIcon('pin',
                            color: _pinned ? accent : AppPalette.textSecondary,
                            size: 24),
                      ),
                    ),
                    PressScale(
                      onTap: _delete,
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(10, 10, 18, 10),
                        child: NexIcon('trash',
                            color: AppPalette.silver, size: 24),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: TextField(
                    controller: _ctrl,
                    autofocus: widget.note == null,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: accent,
                    onChanged: _onChanged,
                    style: GoogleFonts.inter(
                        color: AppPalette.textPrimary, fontSize: 17, height: 1.45),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Start typing...',
                      hintStyle: TextStyle(color: AppPalette.textSecondary),
                    ),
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
