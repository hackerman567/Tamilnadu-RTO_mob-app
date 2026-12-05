import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'services/auth_provider.dart';
import 'services/navigation_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/main_navigation_wrapper.dart';
import 'screens/slot_booking_screen.dart';
import 'screens/road_tax_screen.dart';
import 'screens/documents_vault_screen.dart';
import 'models/service_models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const TNRTOPortal());
}

class TNRTOPortal extends StatelessWidget {
  const TNRTOPortal({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: MaterialApp(
        title: 'TN-RTO Digital Portal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const AuthScreen(),
          '/home': (context) => const MainNavigationWrapper(),
          '/road-tax': (context) => const RoadTaxScreen(),
          '/vault': (context) => const DocumentsVaultScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/booking') {
            final service = settings.arguments as RTOService;
            return MaterialPageRoute(
              builder: (context) => SlotBookingScreen(service: service),
            );
          }
          return null;
        },
      ),
    );
  }
}
