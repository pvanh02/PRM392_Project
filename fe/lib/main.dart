import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pages/splash_page.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/auth_tabs_page.dart';
import 'features/home/presentation/pages/navigation_menu.dart';
import 'features/bookmarks/presentation/providers/bookmark_provider.dart';
import 'features/origami/presentation/pages/model_details_page.dart';
import 'features/origami/presentation/pages/process_view_page.dart';
import 'features/origami/presentation/pages/success_camera_page.dart';
import 'features/recap/presentation/pages/recap_page.dart';
import 'features/profile/presentation/pages/user_profile_page.dart';
import 'features/profile/presentation/pages/post_detail_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
      ],
      child: const FoldCraftApp(),
    ),
  );
}

class FoldCraftApp extends StatelessWidget {
  const FoldCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoldCraft',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashPage(), settings: settings);
          case '/onboarding':
            return MaterialPageRoute(builder: (_) => const OnboardingPage(), settings: settings);
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage(), settings: settings);
          case '/auth':
            final arg = settings.arguments as String? ?? 'register';
            return MaterialPageRoute(
              builder: (_) => AuthTabsPage(initialTab: arg),
              settings: settings,
            );
          case '/home':
            return MaterialPageRoute(builder: (_) => const NavigationMenu(), settings: settings);
          case '/model-details':
            return MaterialPageRoute(builder: (_) => const ModelDetailsPage(), settings: settings);
          case '/process-view':
            return MaterialPageRoute(builder: (_) => const ProcessViewPage(), settings: settings);
          case '/success-camera':
            return MaterialPageRoute(builder: (_) => const SuccessCameraPage(), settings: settings);
          case '/recap':
            return MaterialPageRoute(builder: (_) => const RecapPage(), settings: settings);
          case '/user-profile':
            return MaterialPageRoute(builder: (_) => const UserProfilePage(), settings: settings);
          case '/post-detail':
            return MaterialPageRoute(builder: (_) => const PostDetailPage(), settings: settings);
          default:
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(
                  child: Text('Trang không tồn tại'),
                ),
              ),
            );
        }
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
