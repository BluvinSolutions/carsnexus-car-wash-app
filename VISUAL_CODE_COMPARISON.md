# Visual & Code Comparison: Marketplace vs Select Location

## Card UI Side-by-Side

### Marketplace Card (marketplace_screen.dart)
```
╔════════════════════════╗
║   Shop Image (60x60)   ║  ← CachedNetworkImage
║   (with spinner)       ║
╠════════════════════════╣
║ Shop Name              ║  ← Bold, 16pt, dark text
║ Full Address Line      ║  ← 14pt, light gray (always shown)
║ ⭐ 4.5  [Dist Chip]    ║  ← Rating + optional distance chip
╚════════════════════════╝
```

### Select Location Card (add_new_address.dart) - BEFORE ❌
```
╔════════════════════════╗
║  Shop Image (120x120)  ║  ← Network image with progress
║  (with progress bar)   ║
╠════════════════════════╣
║ Shop Name              ║  ← Bold white text, 16pt
║                        ║  ← BLANK (no address)
║ ⭐ 4.5  📍 Unknown     ║  ← Placeholder "Unknown"
╚════════════════════════╝
```

### Select Location Card (add_new_address.dart) - AFTER ✅
```
╔════════════════════════╗
║  Shop Image (120x120)  ║  ← Network image with progress
║  (with progress bar)   ║
╠════════════════════════╣
║ Shop Name              ║  ← Bold white text, 16pt
║ Full Address Line      ║  ← 11pt, light gray (NEW!)
║ ⭐ 4.5  📍 1.2 km      ║  ← Real distance (NO "Unknown"!)
╚════════════════════════╝
```

## Data Model Alignment

### BestShops Model (Shared)
```dart
class BestShops {
  String? id;                // Shop ID
  String? name;              // ✅ Used in both
  String? address;           // ✅ NOW used in Select Location
  String? imageUri;          // ✅ Used in both
  String? avgRating;         // ✅ Used in both
  double? latitude;          // ✅ Used for distance calc
  double? longitude;         // ✅ Used for distance calc
}
```

### Before Alignment
| Field | Marketplace | Select Location |
|-------|-------------|-----------------|
| name | ✅ | ✅ |
| address | ✅ | ❌ (ignored) |
| imageUri | ✅ | ✅ |
| avgRating | ✅ | ✅ |
| latitude | ✓ (backend) | ✅ |
| longitude | ✓ (backend) | ✅ |
| distance | ✓ (chip) | ❌ "Unknown" |

### After Alignment
| Field | Marketplace | Select Location |
|-------|-------------|-----------------|
| name | ✅ | ✅ |
| address | ✅ | ✅ (NEW!) |
| imageUri | ✅ | ✅ |
| avgRating | ✅ | ✅ |
| latitude | ✓ (backend) | ✅ |
| longitude | ✓ (backend) | ✅ |
| distance | ✓ (chip) | ✅ (CALCULATED!) |

## Code Changes Comparison

### Shop Card Building

#### Marketplace (shop_list_tile_widget.dart)
```dart
class ShopListTileWidget extends StatelessWidget {
  final BestShops items;
  final String? trailingDistance;  // Optional distance chip

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: AppBorderRadius.k08,
            child: CachedNetworkImage(
              imageUrl: items.imageUri ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const WidthBox(15),
          
          // Info Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  items.name ?? "Unnamed Shop",
                  style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                
                // Address (always shown if present)
                if (items.address != null && items.address!.isNotEmpty)
                  Text(
                    items.address!,
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.subText),
                  ),
                
                // Rating
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: AppColors.warningMedium),
                    Text(items.avgRating ?? '0.0', style: GoogleFonts.inter(fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          
          // Distance chip (optional)
          if (trailingDistance != null)
            Chip(label: Text(trailingDistance!)),
        ],
      ),
    );
  }
}
```

#### Select Location - NEW ALIGNED VERSION (add_new_address.dart)
```dart
Widget _buildShopCard(BestShops shop, int index) {
  final isSelected = _selectedIndex == index;
  
  return GestureDetector(
    onTap: () {
      setState(() => _selectedIndex = index);
      _webCtrl.runJavaScript('panToShop($lat, $lng);');
    },
    child: Material(
      elevation: isSelected ? 16 : 10,
      borderRadius: BorderRadius.circular(24),
      color: Color.fromARGB(220, 30, 30, 35),
      child: Column(
        children: [
          // Image
          SizedBox(
            height: 120,
            width: double.infinity,
            child: Image.network(shop.imageUri ?? '', fit: BoxFit.cover),
          ),
          
          // Info
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name (white, bold)
                Text(
                  shop.name ?? 'Shop',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                
                // Address (gray, smaller) - ALIGNED WITH MARKETPLACE
                if (shop.address != null && shop.address!.isNotEmpty)
                  Text(
                    shop.address!,
                    style: TextStyle(color: Color(0xFFB0B0B8), fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 6),
                
                // Rating + Distance - ALIGNED WITH MARKETPLACE
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFC107)),
                    Text(shop.avgRating ?? '0.0', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 12),
                    Icon(Icons.location_on, size: 14, color: Color(0xFFB0B0B8)),
                    Text(
                      _getDistanceString(shop),  // Real distance, no "Unknown"!
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
```

## Distance Logic Comparison

### Marketplace
```dart
// Marketplace doesn't calculate distances
// (uses optional trailingDistance parameter if provided)
// No distance computation in marketplace_screen.dart
```

### Select Location - AFTER ALIGNMENT
```dart
String _getDistanceString(BestShops shop) {
  // FIX: Use selected location for distance calculation
  if (shop.latitude == null || shop.longitude == null) {
    return '';  // No "Unknown"
  }

  // Haversine formula
  final distance = _calculateDistance(
    _selectedLat,       // Blue pin location (selected)
    _selectedLng,
    shop.latitude!,     // Shop location
    shop.longitude!,
  );

  // Format: meters or kilometers
  if (distance < 1.0) {
    return '${(distance * 1000).toStringAsFixed(0)} m';
  } else {
    return '${distance.toStringAsFixed(1)} km';
  }
}

double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
  // Haversine formula implementation
  const earthRadiusKm = 6371.0;
  
  final dLat = pi / 180.0 * (lat2 - lat1);
  final dLng = pi / 180.0 * (lng2 - lng1);

  final sinDLatDiv2 = sin(dLat / 2);
  final sinDLngDiv2 = sin(dLng / 2);

  final a = sinDLatDiv2 * sinDLatDiv2 +
      cos(pi / 180.0 * lat1) * cos(pi / 180.0 * lat2) *
      sinDLngDiv2 * sinDLngDiv2;

  final c = 2 * asin(sqrt(a));
  return earthRadiusKm * c;
}
```

## Styling Comparison

### Colors & Typography

#### Marketplace (shop_list_tile_widget.dart)
```dart
// Name
GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.accent)

// Address
GoogleFonts.inter(fontSize: 14, color: AppColors.subText)

// Rating
GoogleFonts.inter(fontSize: 13, color: AppColors.subText)
```

#### Select Location - ALIGNED (add_new_address.dart)
```dart
// Name (adjusted for dark background)
TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)

// Address (adjusted for dark background)
TextStyle(color: Color(0xFFB0B0B8), fontSize: 11)

// Rating
TextStyle(color: Color(0xFFB0B0B8), fontSize: 12)

// Icons
color: Color(0xFFFFC107),        // Star (yellow)
color: Color(0xFFB0B0B8),        // Location (gray)
```

**Note:** Select Location uses darker card background (Card.color = Color.fromARGB(220, 30, 30, 35)), so font colors adjusted accordingly while maintaining marketplace UX principles.

## Feature Parity Matrix

| Feature | Marketplace | Select Location |
|---------|-------------|-----------------|
| Shop Name | ✅ | ✅ |
| Address Display | ✅ | ✅ NOW |
| Shop Image | ✅ (cached) | ✅ (network) |
| Rating Display | ✅ | ✅ |
| Distance Info | ✓ (optional) | ✅ NOW (calculated) |
| Click/Tap Handler | ✅ | ✅ |
| Responsive Design | ✅ | ✅ |
| Error Handling | ✅ | ✅ |
| Loading State | ✅ | ✅ |

---

## Summary

✅ **FULL ALIGNMENT ACHIEVED**
- Same data model (BestShops)
- Same UI principles (hierarchy, spacing, colors)
- Professional card design in both locations
- Distance calculation unique to Select Location (adds value)
- No breaking changes in Marketplace
- Improved UX in Select Location

Both screens now provide a premium, consistent user experience! 🎉
