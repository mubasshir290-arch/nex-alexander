import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../services/theme_service.dart';
import '../widgets/nex_icon.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    context.read<ChatProvider>().send(text);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeService.accent;
    return Scaffold(
      backgroundColor: AppPalette.transparent,
      appBar: AppBar(
        backgroundColor: AppPalette.transparent,
        title: Text('Nex', style: GoogleFonts.orbitron(color: accent, fontWeight: FontWeight.w700)),
        iconTheme: IconThemeData(color: accent),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chat, _) {
                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  itemCount: chat.messages.length + (chat.loading ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == chat.messages.length) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: SizedBox(
                            width: 24, height: 24,
                            child: CircularProgressIndicator(color: accent, strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    final msg = chat.messages[i];
                    return Align(
                      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: msg.isUser ? accent.withOpacity(0.15) : AppPalette.cardFill,
                          borderRadius: BorderRadius.circular(16),
                          border: msg.isUser ? Border.all(color: accent.withOpacity(0.4)) : null,
                        ),
                        child: Text(msg.text,
                            style: GoogleFonts.inter(color: AppPalette.textPrimary, fontSize: 14)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: AppPalette.backgroundStart,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: GoogleFonts.inter(color: AppPalette.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Message Nex...',
                      hintStyle: const TextStyle(color: AppPalette.textSecondary),
                      filled: true,
                      fillColor: AppPalette.cardFill,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: const Center(
                      child: NexIcon('send', color: AppPalette.backgroundStart, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
