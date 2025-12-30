import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medical_calendar/pages/home_page.dart';

import 'providers.dart';

void main() {
  runApp(ProviderScope(child: const MainApp()));
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(customThemeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hello world',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: theme.themeColor, brightness: Brightness.light),
        appBarTheme: AppBarTheme(backgroundColor: theme.themeColor, surfaceTintColor: theme.themeColor),
      ),
      home: const HomePage(),
    );
  }
}
