import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/dashboard_screen.dart';
import 'state/rewards_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const RewardsApp());
}

class RewardsApp extends StatefulWidget {
  const RewardsApp({super.key});

  @override
  State<RewardsApp> createState() => _RewardsAppState();
}

class _RewardsAppState extends State<RewardsApp> {
  final _state = RewardsState();

  @override
  void initState() {
    super.initState();
    _state.init();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return RewardsProvider(
          state: _state,
          child: MaterialApp(
            title: 'Rewards',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF07070F),
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF7C3AED),
                secondary: Color(0xFFA78BFA),
                surface: Color(0xFF0F0F1E),
              ),
              textTheme: GoogleFonts.spaceGroteskTextTheme(
                ThemeData.dark().textTheme,
              ).apply(bodyColor: const Color(0xFFEDE8F8), displayColor: const Color(0xFFEDE8F8)),
              useMaterial3: true,
            ),
            home: const DashboardScreen(),
          ),
        );
      },
    );
  }
}

class RewardsProvider extends InheritedWidget {
  final RewardsState state;

  const RewardsProvider({
    super.key,
    required this.state,
    required super.child,
  });

  static RewardsState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RewardsProvider>()!.state;
  }

  @override
  bool updateShouldNotify(RewardsProvider oldWidget) => true;
}
