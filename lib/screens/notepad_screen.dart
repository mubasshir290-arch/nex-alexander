import '../theme/app_palette.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import 'note_editor_screen.dart';

class NotepadScreen extends StatefulWidget {
  const NotepadScreen({super.key});

  @override
  State<NotepadScreen> createState() => _NotepadScreenState();
}

class _NotepadScreenState extends State<NotepadScreen> {
  String _query = '';

  void _open(Note? note) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );
  }

  Future<bool> _confirmDelete(Note note) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be removed.'),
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

  String _date(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return DateFormat('h:mm a').format(d);
    }
    return DateFormat('MMM d').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final all = context.watch<NotesProvider>().notes;
    final q = _query.trim().toLowerCase();
    final notes =
        q.isEmpty ? all : all.where((n) => n.text.toLowerCase().contains(q)).toList();

    return NexPage(
      title: 'Notepad',
      trailing: PressScale(
        onTap: () => _open(null),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: NexIcon('plus', color: accent, size: 28),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              cursorColor: accent,
              style: GoogleFonts.inter(color: AppPalette.textPrimary, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: const TextStyle(color: AppPalette.textSecondary),
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(12),
                  child: NexIcon('search', color: AppPalette.textSecondary, size: 20),
                ),
                filled: true,
                fillColor: AppPalette.cardFill,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NexIcon('note', color: AppPalette.textSecondary, size: 56),
                        const SizedBox(height: 14),
                        Text(
                          all.isEmpty ? 'No notes yet' : 'No matches',
                          style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.textSecondary),
                        ),
                        if (all.isEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Tap + to write one',
                              style: GoogleFonts.inter(
                                  fontSize: 14, color: AppPalette.textSecondary)),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    itemCount: notes.length,
                    itemBuilder: (context, i) {
                      final n = notes[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(n.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) => _confirmDelete(n),
                          onDismissed: (_) =>
                              context.read<NotesProvider>().delete(n.id),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            decoration: BoxDecoration(
                              color:
                                  AppPalette.silver.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const NexIcon('trash',
                                color: AppPalette.silver, size: 26),
                          ),
                          child: PressScale(
                            scale: 0.98,
                            onTap: () => _open(n),
                            child: SizedBox(
                              width: double.infinity,
                              child: GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (n.pinned) ...[
                                          NexIcon('pin',
                                              color: accent, size: 15),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            n.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w600,
                                                color: AppPalette.textPrimary),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      n.preview.isEmpty
                                          ? _date(n.updatedAt)
                                          : '${_date(n.updatedAt)}   ${n.preview}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                          fontSize: 14,
                                          color: AppPalette.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
