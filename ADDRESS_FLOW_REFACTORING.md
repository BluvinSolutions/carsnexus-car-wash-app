# Address Flow Refactoring - Complete Implementation

## Overview
Refactored the Address flow in the Profile section from a direct navigation to AddAddressScreen into a hub-based flow with options to view all addresses or add new ones.

## New Navigation Flow

```
Profile Screen
    ↓
Address ListTile (updated navigation)
    ↓
AddressScreen (NEW HUB)
    ├─→ Card: "All Address" → AllAddressesScreen (NEW)
    └─→ Card: "Add New Address" → AddAddressScreen (existing, unchanged)
```

## Files Created

### 1. `lib/Profile/address_screen.dart` (NEW)
**Purpose:** Hub screen for address management

**Features:**
- Two tappable cards:
  - **Card 1: "All Address"** - Shows all saved addresses from backend
  - **Card 2: "Add New Address"** - Opens form to add new address
- Clean AppBar with title "Address"
- Icons and descriptions for better UX
- Material Design cards with elevation and styling

**Key Code:**
```dart
GestureDetector(
  onTap: () {
    // Navigate to AllAddressesScreen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AllAddressesScreen(),
      ),
    );
  },
  child: Card(
    // All Address card content
  ),
),
```

---

### 2. `lib/Profile/all_addresses_screen.dart` (NEW)
**Purpose:** Display list of all saved addresses from backend

**Features:**
- Fetches addresses using `RestClient.showAddressList()` (existing API)
- Uses `AddressProvider` to manage state
- Handles all loading states:
  - **Loading:** Shows CircularProgressIndicator
  - **Error:** Shows error message with Retry button
  - **Empty:** Shows "No addresses added yet" message
  - **Data:** Shows ListView of address cards
- Each address card displays:
  - Address line 1 (title)
  - City and PIN code
  - Address type badge (Home, Work, Other)
- Uses existing models: `AddressListResponse`, `AddressListData`

**Key Code:**
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Provider.of<AddressProvider>(context, listen: false).fetchAddresses();
  });
}
```

---

### 3. `lib/Profile/providers/address_provider.dart` (NEW)
**Purpose:** Handle address data fetching and state management

**Responsibilities:**
- `fetchAddresses()` - Calls `RestClient.showAddressList()` to fetch backend data
- `refreshAddresses()` - Allows refreshing the address list (after adding new)
- `clearError()` - Clears error state
- Manages state: `isLoading`, `error`, `addresses[]`

**Key Code:**
```dart
Future<void> fetchAddresses() async {
  try {
    isLoading = true;
    error = null;
    notifyListeners();

    final client = RestClient(DioClient().create());
    final response = await client.showAddressList();

    if (response.success == true && response.data != null) {
      addresses = response.data!;
      debugPrint('✅ Addresses loaded: ${addresses.length} addresses found');
    } else {
      error = response.msg ?? 'Failed to load addresses';
    }
  } catch (e) {
    error = 'Unexpected error while loading addresses: $e';
  } finally {
    isLoading = false;
    notifyListeners();
  }
}
```

---

## Files Modified

### 1. `lib/Profile/profile_screen.dart`
**Change:** Updated Address ListTile navigation

**OLD:**
```dart
import 'add_address_screen.dart';
// ...
onTap: () => _open(context, const AddAddressScreen()),
```

**FIX:**
```dart
import 'address_screen.dart';
// ...
// FIX: Navigate to Address hub screen instead of directly to AddAddressScreen
// OLD: onTap: () => _open(context, const AddAddressScreen()),
onTap: () => _open(context, const AddressScreen()),
```

---

### 2. `lib/main.dart`
**Change:** Added AddressProvider to MultiProvider list

**Added Import:**
```dart
import 'package:voyzo/Profile/providers/address_provider.dart';
```

**Added Provider:**
```dart
MultiProvider(
  providers: [
    // ... existing providers ...
    // FIX: Add AddressProvider to handle address list fetching
    ChangeNotifierProvider<AddressProvider>(
      create: (context) => AddressProvider(),
    ),
  ],
  // ...
)
```

---

## API Integration (Existing)

The implementation uses **existing APIs** already in the codebase:

### GET Address List
```dart
@GET(ApiKeys.getAddress)
Future<AddressListResponse> showAddressList();
```
- **Model:** `AddressListResponse` with `List<AddressListData>`
- **Used by:** `AllAddressesScreen` and `AddressProvider`
- **Authentication:** Handled by `DioClient` (Bearer token in headers)

### POST Add Address
```dart
@POST(ApiKeys.addAddress)
Future<AddAddressResponse> addAddress(@Body() Map<String, dynamic> body);
```
- **Model:** `AddAddressResponse` with `AddressListData`
- **Used by:** Existing `AddAddressScreen` (unchanged)
- **Authentication:** Handled by `DioClient` (Bearer token in headers)

---

## State Management Pattern

### AddressProvider Lifecycle
1. **User opens AllAddressesScreen**
2. `initState` → `addPostFrameCallback` → `provider.fetchAddresses()`
3. Provider sets `isLoading = true`, calls `RestClient.showAddressList()`
4. Response mapped to `addresses[]` list
5. `notifyListeners()` triggers UI rebuild
6. AllAddressesScreen displays loaded addresses

### Error Handling
- Network errors → Show error message with Retry button
- Empty list → Show "No addresses yet" message
- Success → Display list of address cards

---

## User Flow

### Add New Address
1. Profile → Address ListTile
2. AddressScreen (hub) appears
3. Tap "Add New Address" card
4. AddAddressScreen opens (existing form)
5. Fill form and save
6. On success, can go back and tap "All Address" to see it listed

### View Addresses
1. Profile → Address ListTile
2. AddressScreen (hub) appears
3. Tap "All Address" card
4. AllAddressesScreen loads and displays all addresses
5. Loading states handled gracefully

---

## Code Style Compliance

✅ **No code deleted** - Only replaced with new navigation
✅ **OLD: comments** - Marked all replaced code with // OLD: 
✅ **FIX: comments** - Marked all new logic with // FIX:
✅ **No unrelated changes** - Only modified address flow
✅ **Consistent with existing patterns** - Uses existing Provider, DioClient, Models

---

## Testing Checklist

- [ ] Profile screen opens
- [ ] Tap "Addresses" ListTile → Shows AddressScreen with 2 cards
- [ ] Tap "All Address" card → Shows AllAddressesScreen
- [ ] AllAddressesScreen shows loading spinner initially
- [ ] Addresses load and display in cards with city, PIN, type
- [ ] Tap "Add New Address" card → Shows AddAddressScreen form
- [ ] Add an address and save
- [ ] Go back to view all addresses → New address appears in list
- [ ] Network error → Error message with Retry button shows
- [ ] No addresses → Empty state message shows

---

## Backend Expectations

**Address List Response:**
```json
{
  "success": true,
  "msg": "Addresses retrieved",
  "data": [
    {
      "id": 1,
      "user_id": 123,
      "line_1": "123 Main Street",
      "city": "Kolkata",
      "pincode": "700001",
      "type": 1
    }
  ]
}
```

**Add Address Response:**
```json
{
  "success": true,
  "msg": "Address saved",
  "data": {
    "id": 2,
    "user_id": 123,
    "line_1": "456 Oak Avenue",
    "city": "Delhi",
    "pincode": "110001",
    "type": 2
  }
}
```

**Type mapping:**
- 1 = Home
- 2 = Work
- 3 = Other
