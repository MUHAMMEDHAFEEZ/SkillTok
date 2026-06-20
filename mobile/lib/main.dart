import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_tokens.dart';
import 'presentation/providers/providers.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/feed/main_feed_screen.dart';
import 'presentation/profile/profile_screen.dart';
import 'presentation/course/course_list_screen.dart';
import 'presentation/library/library_screen.dart';

class _InsecureHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (_, __, ___) => true;
  }
}

void main() async {
  HttpOverrides.global = _InsecureHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  runApp(const ProviderScope(child: SkillTokApp()));
}

class SkillTokApp extends ConsumerWidget {
  const SkillTokApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return MaterialApp(
      title: 'SkillTok',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: authState.status == AuthStatus.authenticated
          ? const MainShell()
          : const LoginScreen(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});
  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;
  static const _screens = <Widget>[
    MainFeedScreen(),
    CourseListScreen(),
    LibraryScreen(),
    ProfileScreen(),
  ];

  void _select(int i) {
    setState(() => _currentIndex = i);
    ref.read(selectedTabProvider.notifier).state = i;
    // Library tab (2) is kept alive by IndexedStack, so refetch on entry to
    // reflect likes/saves made since it was first built.
    if (i == 2) {
      ref.invalidate(likedReelsProvider);
      ref.invalidate(savedReelsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt),
              label: 'Feed',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Browse',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks_rounded),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
