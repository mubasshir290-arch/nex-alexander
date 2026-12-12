import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Nex icon set. Every icon is an inline SVG (24x24 grid, stroke style).
class NexIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  final double stroke;

  const NexIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color,
    this.stroke = 1.8,
  });

  static const Map<String, String> _shapes = {
    'chat':
        '<path d="M21 12a8 8 0 0 1-11.6 7.1L4 20l1-4.6A8 8 0 1 1 21 12z"/>',
    'habits':
        '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.5 2.5L16 9.5"/>',
    'note':
        '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 13h7M9 17h5"/>',
    'timer':
        '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 2"/><path d="M9.5 2.5h5"/>',
    'settings':
        '<path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>',
    'lock':
        '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    'plus': '<path d="M12 5v14M5 12h14"/>',
    'back': '<path d="M15 5l-7 7 7 7"/>',
    'chevron': '<path d="M9 5l7 7-7 7"/>',
    'check': '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    'backspace':
        '<path d="M21 5H9l-6 7 6 7h12z"/><path d="M12 9l5 6M17 9l-5 6"/>',
    'fingerprint':
        '<path d="M6 10a6 6 0 0 1 12 0"/><path d="M9 20c1-2 1.5-4 1.5-6.5a1.5 1.5 0 0 1 3 0c0 3 .5 5 1.5 7"/><path d="M4 14c0-1 .3-2 .8-3"/>',
    'mic':
        '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>',
    'trash': '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
    'play': '<path d="M8 5l11 7-11 7z"/>',
    'pause': '<path d="M8 5v14M16 5v14"/>',
    'reset': '<path d="M4 12a8 8 0 1 0 3-6.2"/><path d="M4 4v5h5"/>',
    'skip': '<path d="M5 5l9 7-9 7z"/><path d="M18 5v14"/>',
    'flame':
        '<path d="M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-9z"/>',
    'pin': '<path d="M9 4h6l-1 6 3 3H7l3-3z"/><path d="M12 13v7"/>',
    'send': '<path d="M22 2L11 13"/><path d="M22 2l-7 20-4-9-9-4z"/>',
    'search': '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
    'palette':
        '<path d="M12 3a9 9 0 1 0 0 18c1.2 0 2-.8 2-1.8 0-1.4-1-1.6-1-2.7 0-.9.7-1.5 1.6-1.5H17a4 4 0 0 0 4-4c0-4.4-4-8-9-8z"/>',
    'phone':
        '<path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2z"/>',

    'memory':
        '<rect x="6" y="6" width="12" height="12" rx="2"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/>',
    'info':
        '<circle cx="12" cy="12" r="9"/><path d="M12 11v5"/><path d="M12 8h.01"/>',
    'wallet':
        '<rect x="3" y="6" width="18" height="14" rx="2"/><path d="M3 10h18"/><path d="M16 14.5h2"/><path d="M7 6l9-3"/>',
  };

  String _svg(Color themeColor) {
    final hex = (themeColor.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final shape = _shapes[name] ?? '';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="none" stroke="#$hex" stroke-width="$stroke" '
        'stroke-linecap="round" stroke-linejoin="round">$shape</svg>';
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).colorScheme.primary;
    return SvgPicture.string(_svg(themeColor), width: size, height: size);
  }
}
