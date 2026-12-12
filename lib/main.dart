import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/habits_provider.dart';
import 'providers/memory_provider.dart';
import 'providers/calls_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'providers/finance_provider.dart';
import 'providers/subscription_provider.dart';
import 'providers/expiry_provider.dart';
import 'services/theme_service.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'widgets/pin_gate.dart';
import 'theme/app_palette.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppPalette.backgroundStart,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppPalette.backgroundStart,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  try { await NotificationService.init(); } catch (_) {}
  await ThemeService.load();
  runApp(const NexApp());
}

class NexApp extends StatelessWidget {
  const NexApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => MemoryProvider()),
        ChangeNotifierProvider(
            create: (ctx) => CallsProvider(memory: ctx.read<MemoryProvider>())),
        ChangeNotifierProvider(
            create: (ctx) => ChatProvider(memory: ctx.read<MemoryProvider>())),
        ChangeNotifierProvider(create: (_) => HabitsProvider()),
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => PomodoroProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => ExpiryProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Nex',
            debugShowCheckedModeBanner: false,
            theme: theme.themeData,
            // PinGate sits above the Navigator so the lock covers every screen.
            builder: (context, child) => DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppPalette.backgroundGradient,
              ),
              child: PinGate(child: child ?? const SizedBox.shrink()),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
