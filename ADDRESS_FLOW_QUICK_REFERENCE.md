# Address Flow - Quick Code Reference

## Summary of Changes

### ✅ 3 New Files Created
1. `lib/Profile/address_screen.dart` - Hub screen with 2 cards
2. `lib/Profile/all_addresses_screen.dart` - Address list with backend integration
3. `lib/Profile/providers/address_provider.dart` - State management for addresses

### ✅ 2 Files Modified
1. `lib/Profile/profile_screen.dart` - Changed Address ListTile navigation to new hub
2. `lib/main.dart` - Added AddressProvider to MultiProvider

---

## File Snippets

### address_screen.dart (Hub)
```dart
class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Address')),
      body: Column(
        children: [
          // Card 1: All Address
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AllAddressesScreen(),
                ),
              );
            },
            child: Card(...),
          ),
          // Card 2: Add New Address
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AddAddressScreen(),
                ),
              );
            },
            child: Card(...),
          ),
        ],
      ),
    );
  }
}
```

### all_addresses_screen.dart (List with Backend)
```dart
class _AllAddressesScreenState extends State<AllAddressesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AddressProvider>(context, listen: false).fetchAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AddressProvider>(context);
    
    // Loading
    if (provider.isLoading) return LoadingUI();
    
    // Error with Retry
    if (provider.error != null) return ErrorUI(provider);
    
    // Empty
    if (provider.addresses.isEmpty) return EmptyUI();
    
    // Data
    return ListView.builder(
      itemCount: provider.addresses.length,
      itemBuilder: (context, index) {
        final addr = provider.addresses[index];
        return Card(
          child: ListTile(
            title: Text(addr.line1),
            subtitle: Text('${addr.city}, ${addr.pinCode}'),
          ),
        );
      },
    );
  }
}
```

### address_provider.dart (Backend Integration)
```dart
class AddressProvider extends ChangeNotifier {
  bool isLoading = false;
  String? error;
  List<AddressListData> addresses = [];

  Future<void> fetchAddresses() async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      final client = RestClient(DioClient().create());
      final response = await client.showAddressList();

      if (response.success == true && response.data != null) {
        addresses = response.data!;
      } else {
        error = response.msg ?? 'Failed to load addresses';
      }
    } catch (e) {
      error = 'Unexpected error: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
```

### profile_screen.dart (Navigation Change)
```dart
// CHANGED FROM:
// import 'add_address_screen.dart';
// onTap: () => _open(context, const AddAddressScreen()),

// CHANGED TO:
import 'address_screen.dart';
onTap: () => _open(context, const AddressScreen()),
```

### main.dart (Provider Setup)
```dart
import 'package:voyzo/Profile/providers/address_provider.dart';

// In MultiProvider:
ChangeNotifierProvider<AddressProvider>(
  create: (context) => AddressProvider(),
),
```

---

## APIs Used

| Endpoint | Method | Response | Used In |
|----------|--------|----------|---------|
| `ApiKeys.getAddress` | GET | `AddressListResponse` | `AddressProvider.fetchAddresses()` |
| `ApiKeys.addAddress` | POST | `AddAddressResponse` | `AddAddressScreen` (existing) |

---

## Error-Free Status

✅ No compilation errors
✅ All imports resolved
✅ All providers registered
✅ Navigation wired correctly
✅ Models from existing codebase
✅ APIs from existing RestClient

---

## Next Steps After Deployment

1. Run `flutter pub run build_runner build --delete-conflicting-outputs` (if models change)
2. Test all three flows:
   - Profile → Address → All Address (loading/empty/error/data)
   - Profile → Address → Add New Address (form submission)
3. Verify backend endpoints return correct response format
