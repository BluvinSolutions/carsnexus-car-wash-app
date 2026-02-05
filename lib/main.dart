import 'dart:io';

import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Authentication/provider/auth_provider.dart';
import 'package:voyzo/Authentication/login_screen.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/HomeAndOrder/provider/car_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/location_shop_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/search_history_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/recently_viewed_provider.dart';
import 'package:voyzo/Localization/language_localization.dart';
import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/dio_client.dart';
import 'package:voyzo/Bookings/providers/bookings_history_provider.dart';
import 'package:voyzo/Bookings/providers/booking_detail_provider.dart';
import 'package:voyzo/Bookings/providers/booking_review_provider.dart';
import 'package:voyzo/Bookings/providers/booking_payment_provider.dart';
import 'package:voyzo/Profile/providers/address_provider.dart';
import 'package:voyzo/Profile/providers/payment_provider.dart';
import 'package:voyzo/Profile/providers/profile_provider.dart';
import 'package:voyzo/Profile/providers/bookmark_provider.dart';
import 'package:voyzo/Routes/routes.dart';
import 'package:voyzo/Support/providers/support_tickets_provider.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'Splash/splash_screen.dart';
import 'Widgets/bottom_nav_root.dart';

// FIX: Global navigator key for accessing Navigator from anywhere
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = MyHttpOverrides();
  await SharedPreferenceUtil.getInstance();

  runApp(
      // DevicePreview(                 //Here is the Device preview code
      //     enabled: !kReleaseMode,
      //     builder: (context) => const MyApp(),
      // )
      const MyApp()
  );
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState state = context.findAncestorStateOfType<_MyAppState>()!;
    state.setLocale(newLocale);
  }
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  void didChangeDependencies() {
    getLocale().then((local) => {
          setState(() {
            _locale = local;
          })
        });
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_locale == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (context) => AuthProvider(),
          ),
          ChangeNotifierProvider<HomeScreenProvider>(
            create: (context) => HomeScreenProvider(),
          ),
          ChangeNotifierProvider<ShopServicesProvider>(
            create: (context) => ShopServicesProvider(),
          ),
          ChangeNotifierProvider<SearchHistoryProvider>(
            create: (context) => SearchHistoryProvider(),
          ),
          ChangeNotifierProvider<RecentlyViewedProvider>(
            create: (_) => RecentlyViewedProvider(),
          ),
          ChangeNotifierProvider<LocationShopProvider>(
            create: (context) => LocationShopProvider(
              RestClient(DioClient().create()),
            ),
          ),
          ChangeNotifierProvider<CarScreenProvider>(
            create: (context) => CarScreenProvider(),
          ),
          ChangeNotifierProvider<ProfileProvider>(
            create: (context) => ProfileProvider(),
          ),
          ChangeNotifierProvider<PaymentProvider>(
            create: (context) => PaymentProvider(),
          ),
          // Bookings module providers
          ChangeNotifierProvider<BookingHistoryProvider>(
            create: (context) => BookingHistoryProvider(),
          ),
          ChangeNotifierProvider<BookingDetailProvider>(
            create: (context) => BookingDetailProvider(),
          ),
          ChangeNotifierProvider<BookingReviewProvider>(
            create: (context) => BookingReviewProvider(),
          ),
          ChangeNotifierProvider<BookingPaymentProvider>(
            create: (context) => BookingPaymentProvider(),
          ),
          // FIX: Add AddressProvider to handle address list fetching
          ChangeNotifierProvider<AddressProvider>(
            create: (context) => AddressProvider(),
          ),
          // FIX: Add SupportTicketsProvider for support ticket management
          ChangeNotifierProvider<SupportTicketsProvider>(
            create: (context) {
              final dio = DioClient().create();
              final client = RestClient(dio);
              return SupportTicketsProvider(client);
            },
          ),
          ChangeNotifierProvider<BookmarkProvider>(
            create: (context) {
              final rest = RestClient(DioClient().create());
              return BookmarkProvider(rest);
            },
          ),
          // FIX: Add MarketplaceProvider for marketplace feature
          ChangeNotifierProvider<MarketplaceProvider>(
            create: (context) {
              // Use shared DioClient and RestClient for marketplace APIs
              final dioClient = DioClient();
              final restClient = RestClient(dioClient.create());
              // Create provider and load initial store data
              final provider = MarketplaceProvider(restClient);
              provider.loadStore();
              return provider;
            },
          ),
        ],
        child: MaterialApp(
          title: 'Voyzo',
          debugShowCheckedModeBanner: false,
          theme: CustomTheme.lightTheme,
          // Use SplashScreen as entry point - it handles onboarding logic
          home: const SplashScreen(),
          // FIX: Add onGenerateRoute to handle named route navigation
          // This is needed because we use both home: (for AuthGate) and named routes (login, register, etc.)
          onGenerateRoute: CustomRouter.allRoutes,
          locale: _locale,
          supportedLocales: const [
            Locale('en', 'US'),  // Fixed: use string literals
            Locale('ar', 'AE'),
          ],
          localizationsDelegates: const [
            LanguageLocalization.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (deviceLocal, supportedLocales) {
            for (var local in supportedLocales) {
              if (local.languageCode == deviceLocal!.languageCode &&
                  local.countryCode == deviceLocal.countryCode) {
                return deviceLocal;
              }
            }
            return supportedLocales.first;
          },
          navigatorKey: navigatorKey,
        ),
      ),
    );
  }
}

// FIX: AuthGate widget to determine which screen to show based on login state
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // PHASE 1: Initialize device location on app startup
    // This populates HomeScreenProvider with GPS coordinates (or Kolkata fallback)
    // Called here so all screens have access to current location
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final homeProvider =
          Provider.of<HomeScreenProvider>(context, listen: false);
      await homeProvider.initializeDeviceLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Check if user is logged in by verifying:
    // 1. isLoggedIn flag is true
    // 2. Auth token exists in SharedPreferences
    bool isLoggedIn = SharedPreferenceUtil.getBool(
      PrefKey.isLoggedIn,
      defValue: false,
    );

    String authToken = SharedPreferenceUtil.getString(
      PrefKey.login,
      defValue: '',
    );

    debugPrint('🔐 AuthGate: isLoggedIn=$isLoggedIn, hasToken=${authToken.isNotEmpty}');

    // FIX: If both login flag is false AND no token exists, show LoginScreen
    // This handles fresh install, uninstall/reinstall, or manual logout scenarios
    if (!isLoggedIn || authToken.isEmpty) {
      debugPrint('🔐 AuthGate: Navigating to LoginScreen (not logged in)');
      return const LoginScreen();
    }

    // FIX: If login flag is true AND token exists, show main app (BottomNavRoot)
    debugPrint('🔐 AuthGate: Navigating to BottomNavRoot (logged in)');
    return const BottomNavRoot();
  }
}
