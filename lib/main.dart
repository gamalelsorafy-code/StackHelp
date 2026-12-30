import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Bootstrap());
}

Future<StudyStore> prepareStore() async {
  final cloud = await initializeCloud();
  final store = StudyStore(await SharedPreferences.getInstance(), cloud);
  await store.start();
  return store;
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<StudyStore> ready = prepareStore();
  @override
  Widget build(BuildContext context) => FutureBuilder<StudyStore>(
        future: ready,
        builder: (context, snapshot) {
          if (snapshot.hasData) return StackHelp(store: snapshot.data!);
          if (snapshot.hasError) {
            return MaterialApp(
                home: Scaffold(
                    body: Center(
                        child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not initialize StackHelp.'),
                TextButton(
                    onPressed: () => setState(() => ready = prepareStore()),
                    child: const Text('Retry')),
              ],
            ))));
          }
          return const MaterialApp(home: SplashScreen());
        },
      );
}

class StackHelp extends StatelessWidget {
  final StudyStore store;
  const StackHelp({super.key, required this.store});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'StackHelp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff126e69)),
          scaffoldBackgroundColor: const Color(0xfff5f7f4),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: AnimatedBuilder(
          animation: store,
          builder: (context, _) => store.onboarded
              ? (store.signedIn
                  ? MainShell(store: store)
                  : AuthScreen(store: store))
              : OnboardingScreen(store: store),
        ),
      );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.75, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: const Icon(Icons.layers_rounded,
                    size: 72, color: Color(0xff126e69)),
              ),
              const Text(
                'StackHelp',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
}
