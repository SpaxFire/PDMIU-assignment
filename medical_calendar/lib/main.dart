import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:medical_calendar/providers.dart';
import 'package:medical_calendar/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it_IT');
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  @override
  void initState() {
    super.initState();

    // Safe: schedule after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(eventListProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventState = ref.watch(eventListProvider);
    final themeColor = Colors.green;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: ref.watch(appNameProvider),

      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('en'), Locale('it', 'IT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor, brightness: Brightness.light),
        appBarTheme: AppBarTheme(backgroundColor: themeColor, surfaceTintColor: themeColor),
      ),
      home: eventState.isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : const HomePage(),
    );
  }
}
