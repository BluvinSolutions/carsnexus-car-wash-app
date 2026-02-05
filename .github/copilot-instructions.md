# Voyzo Car Wash App - AI Coding Agent Instructions

## Project Overview
**Voyzo** is a Flutter car wash booking marketplace app (v2.0.1) that connects users with service shops, manages bookings, payments, and user profiles. The app supports both English and Arabic localization.

### Key Tech Stack
- **Framework**: Flutter 3.16.4 | **Dart**: 3.2.3+
- **State Management**: Provider (ChangeNotifier pattern)
- **Networking**: Retrofit + Dio with JWT authentication
- **Backend**: REST API at `https://voyzo.in/api/user/`
- **Payments**: Stripe, Razorpay, PayPal, Cash
- **Push Notifications**: OneSignal
- **Local Storage**: SharedPreferences

---

## Architecture & Critical Patterns

### 1. Feature-Based Folder Structure
```
lib/
├── Authentication/        # Login, signup, OTP, password reset
│   ├── provider/auth_provider.dart    # ChangeNotifier with login/register logic
│   └── model/             # Response models (LoginResponse, RegisterResponse, etc.)
├── HomeAndOrder/          # Shop listing, service details, booking flow
│   ├── provider/          # home_screen_provider, shop_services_provider, location_shop_provider
│   ├── ScreensHAO/        # UI screens
│   └── model/             # Response models
├── Profile/               # User profile, bookings, address management
│   ├── providers/         # profile_provider, payment_provider, address_provider
│   └── models/            # Response models
├── Marketplace/           # Additional services/products marketplace and wishlists
│   ├── providers/         # marketplace_provider
│   ├── models/            # Product, WishlistItem models
│   └── screens/           # marketplace_screen, wishlist_screen
├── Support/               # Customer support tickets system
│   ├── providers/         # support_tickets_provider
│   ├── models/            # TicketList, TicketDetail response models
│   └── screens/           # Support screens, ticket management
├── Network/               # API layer (Retrofit, Dio, base models)
├── Constants/             # keys_values.dart (PrefKey, API endpoints), theme, colors
├── Localization/          # Multi-language support (EN/AR)
├── Routes/                # Navigation definitions (CustomRouter)
└── Widgets/               # Reusable UI components
```

### 2. Provider State Management Pattern
Each feature module uses `ChangeNotifier` providers that:
- Hold loading flags (`bool bookingLoading`, `bool packageLoading`, etc.)
- Cache API responses (e.g., `List<BookingStatus> pendingList`, `PackageDetailsResponseData? packageData`)
- Expose async methods that call `notifyListeners()` after state changes
- Return `BaseModel<T>` objects wrapping responses or ServerErrors

**Example Pattern** (from `HomeScreenProvider`):
```dart
class HomeScreenProvider extends ChangeNotifier {
  bool packageLoading = false;
  PackageDetailsResponseData? packageData;

  Future<BaseModel<PackageDetailsResponse>> showPackageDetails(int id) async {
    try {
      packageData = null;
      response = await RestClient(RetroApi().dioData()).getPackageDetails(id);
      if (response.success == true) {
        packageData = response.data!;
      }
      packageLoading = false;
      notifyListeners();  // ← Always call after state updates
      return BaseModel()..data = response;
    } catch (error) {
      packageLoading = false;
      notifyListeners();
      return BaseModel()..error = ServerError.withError(error: error);
    }
  }
}
```

### 3. API Layer (Retrofit + Dio)
- **Code generation**: `flutter pub run build_runner build --delete-conflicting-outputs`
- Run this command after changing `ApiKeys_Enpoints.siteUrl` in `lib/Network/apis.dart`
- Dio setup in `lib/Network/dio_client.dart`:
  - Adds `Authorization: Bearer {token}` header if token exists in SharedPreferences
  - Includes request/response logging in debug mode
  - 75-second timeout for all requests
- RestClient instantiation: `RestClient(RetroApi().dioData())`

### 4. Location & Shop Filtering
The `ShopListScreen` uses geolocation for dynamic shop filtering:
- User's location stored in SharedPrefs: `PrefKey.currentLatitude`, `currentLongitude`, `currentLocationAddress`
- Shops fetched via `getShops` endpoint with query params: `?lat=X&lon=Y&radius=5&cat_id=Z`
- Default radius: 5km (user-adjustable in UI)
- WebView integrated for map visualization

### 5. Navigation & Routing
- Routes defined in `lib/Routes/routes.dart` (constants like `Routes.login`, `Routes.home`)
- Deep navigation via `CustomRouter.allRoutes()`
- Global `NavigatorState` key in `main.dart`: `navigatorKey` (used by OneSignal push notifications)
- Most screens use `Navigator.push()` directly, not named routes

### 6. Authentication & Token Management
- **AuthProvider** handles:
  - Login/signup flow
  - OTP validation
  - OneSignal push notification initialization
  - Token storage in SharedPreferences (key: `PrefKey.login`)
- Token automatically added to all API requests via Dio interceptor
- Payment gateway keys fetched dynamically by `PaymentProvider`

### 7. Localization (English/Arabic)
- Supported languages: `english = "en"` and `arabic = "ar"`
- Translations retrieved via `getTranslated(context, LangConst.KEY)` helper
- Language preference stored in SharedPrefs: `PrefKey.currentLanguageCode`
- Locale switching via `MyApp.setLocale(context, newLocale)`

---

## Developer Workflows

### Build & Code Generation
```bash
# Generate Retrofit API client
flutter pub run build_runner build --delete-conflicting-outputs

# Clean build artifacts
flutter clean

# Run app on connected device
flutter run
```

### Common Development Tasks
1. **Adding new API endpoint**: Update `lib/Network/apis.dart` → add method to `lib/Network/api_service.dart` → run build_runner
2. **Adding new screen**: Create in feature folder → create Provider if needed → add route in `CustomRouter` → import in providers (main.dart)
3. **Handling async data loading**: Follow Provider pattern: set `loading=true` → fetch → set `loading=false` → `notifyListeners()` → wrap UI in `Consumer<ProviderName>`
4. **Payment integration**: Extend `PaymentProvider` with new gateway logic
5. **Marketplace features**: Manage products/wishlists via `MarketplaceProvider` and models in `Marketplace/models/`
6. **Support tickets**: Extend `SupportTicketsProvider` for new ticket-related functionality

### Key Files to Reference When Extending Features
- **API endpoints**: `lib/Network/apis.dart`
- **API service interface**: `lib/Network/api_service.dart` (RestClient abstract class)
- **Theme/colors**: `lib/Theme/` (colors.dart, theme.dart, custom sizes/padding)
- **Language strings**: `lib/Localization/language_localization.dart` or `lib/lang_const.dart`
- **Shared preferences keys**: `lib/Constants/keys_values.dart` (PrefKey class)

---

## Project-Specific Conventions

### Loading State Pattern
Use `ModalProgressHUD` + `Consumer<ProviderType>` for async UI:
```dart
Consumer<HomeScreenProvider>(
  builder: (context, provider, child) {
    return ModalProgressHUD(
      inAsyncCall: provider.packageLoading,
      child: SingleChildScrollView(...),
    );
  },
)
```

### Error Handling
- Network errors wrapped in `ServerError` (returned via `BaseModel`)
- Toast notifications via `Fluttertoast.showToast(msg: '...')`
- Silent failures logged in debug mode via `debugPrint()`

### Widget Naming Conventions
- Reusable widgets prefixed with descriptive names: `AppBarBackIcon`, `ConstantWidget`, `AddressTile`
- Stored in `lib/Widgets/` with underscored filenames: `app_bar_back_icon.dart`

### External Dependencies (Notable)
- `provider`: State management
- `retrofit`: API code generation
- `dio`: HTTP client with interceptors
- `flutter_paypal`, `flutter_stripe`, `razorpay_flutter`: Payment gateways
- `onesignal_flutter`: Push notifications
- `intl`: Date/time formatting
- `google_fonts`: Custom fonts

---

## Critical Gotchas & Fixes Applied

1. **Authorization Header**: Only added if token exists (prevents blank Bearer errors)
2. **Global NavigatorKey**: Required for OneSignal push notification deep linking
3. **Location-Based Queries**: Always include `?lat=X&lon=Y&radius=Z` params in shop API calls
4. **Build Runner**: Must run after any API endpoint URL changes
5. **Future.delayed in initState**: Used in some screens (e.g., `FaqScreen`) to delay provider calls until after build
6. **Consumer vs Provider.of**: Use `Consumer` for UI rebuilds; use `Provider.of(listen: false)` in initState for one-time initialization

---

## When You Need to Find Something

| Task | File/Pattern |
|------|-------------|
| User authentication flow | `Authentication/provider/auth_provider.dart` |
| Shop filtering & listing | `HomeAndOrder/` (ShopListScreen, HomeScreenProvider) |
| Booking details & history | `Profile/providers/profile_provider.dart` |
| Payment flows & gateway keys | `Profile/providers/payment_provider.dart` |
| Marketplace & wishlists | `Marketplace/providers/marketplace_provider.dart` |
| Customer support tickets | `Support/providers/support_tickets_provider.dart` |
| API endpoints | `lib/Network/apis.dart` |
| Navigation structure | `lib/Routes/routes.dart` + `CustomRouter` |
| UI constants/spacing | `lib/Theme/theme.dart`, `lib/Constants/` |
| Shared data (token, user ID, location) | `lib/Constants/keys_values.dart` (PrefKey) |

---

## Testing & Validation
- Basic network test available: `test/base_url_test.dart`
- Run: `flutter test`
- Debug mode includes detailed Dio request/response logging

