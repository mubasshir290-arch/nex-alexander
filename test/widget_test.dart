import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:nex_alexander/providers/theme_provider.dart';
import 'package:nex_alexander/providers/chat_provider.dart';
import 'package:nex_alexander/providers/habits_provider.dart';
import 'package:nex_alexander/screens/home_screen.dart';

Widget buildTestApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => ChatProvider()),
      ChangeNotifierProvider(create: (_) => HabitsProvider()),
    ],
    child: const MaterialApp(
      home: HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('HomeScreen renders without crash', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('ChatProvider starts with empty messages', (WidgetTester tester) async {
    final provider = ChatProvider();
    expect(provider.messages, isEmpty);
    expect(provider.isLoading, isFalse);
  });

  testWidgets('HabitsProvider starts with empty habits', (WidgetTester tester) async {
    final provider = HabitsProvider();
    expect(provider.habits, isEmpty);
  });
}