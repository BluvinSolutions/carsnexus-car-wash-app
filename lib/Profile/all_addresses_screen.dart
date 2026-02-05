import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Profile/providers/address_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Profile/add_address_screen.dart';
import 'package:voyzo/HomeAndOrder/provider/home_screen_provider.dart';
import 'package:voyzo/Marketplace/screens/delivery_options_screen.dart';
import 'package:voyzo/Marketplace/providers/marketplace_provider.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/Widgets/gradient_button.dart';

class AllAddressesScreen extends StatefulWidget {
  final bool fromMarketplaceCheckout;
  final double? subtotal;

  const AllAddressesScreen({
    super.key,
    this.fromMarketplaceCheckout = false,
    this.subtotal,
  });

  @override
  State<AllAddressesScreen> createState() => _AllAddressesScreenState();
}

class _AllAddressesScreenState extends State<AllAddressesScreen> {
  int? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    // FIX: Fetch addresses after first frame to avoid 'setState during build' error
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AddressProvider>(context, listen: false).fetchAddresses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AddressProvider>(context);
    final theme = Theme.of(context);

    // Loading state
    if (provider.isLoading) {
      return Scaffold(
        appBar: GradientAppBar(
          title: Text(
            widget.fromMarketplaceCheckout
                ? 'Select Delivery Address'
                : 'All Address',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Error state with retry
    if (provider.error != null) {
      return Scaffold(
        appBar: GradientAppBar(
          title: Text(
            widget.fromMarketplaceCheckout
                ? 'Select Delivery Address'
                : 'All Address',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  provider.error!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GradientButton(
                text: 'Retry',
                onTap: () {
                  provider.fetchAddresses();
                },
              ),
            ],
          ),
        ),
      );
    }

    // Empty state
    if (provider.addresses.isEmpty) {
      return Scaffold(
        appBar: GradientAppBar(
          title: Text(
            widget.fromMarketplaceCheckout
                ? 'Select Delivery Address'
                : 'All Address',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_off_outlined,
                color: Colors.grey[400],
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'No addresses added yet',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add an address from the Address section',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 16),
              if (widget.fromMarketplaceCheckout)
                GradientButton(
                  text: 'Add Address',
                  onTap: () async {
                    // Open add address and refresh list when returning
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddAddressScreen(),
                      ),
                    );
                    if (mounted) provider.fetchAddresses();
                  },
                ),
            ],
          ),
        ),
      );
    }

    // Addresses list with optional checkout mode
    return Scaffold(
      appBar: GradientAppBar(
        title: Text(
          widget.fromMarketplaceCheckout
              ? 'Select Delivery Address'
              : 'All Address',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Add Address button for checkout mode
          if (widget.fromMarketplaceCheckout) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    // Open add-address screen then refresh addresses when returning.
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddAddressScreen(),
                      ),
                    );
                    if (mounted) provider.fetchAddresses();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Address'),
                ),
              ),
            ),
          ],
          // Address list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.addresses.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final address = provider.addresses[index];
                if (widget.fromMarketplaceCheckout) {
                  return _buildCheckoutAddressItem(address);
                } else {
                  return _buildProfileAddressItem(address, theme);
                }
              },
            ),
          ),
          // Order summary for checkout mode
          if (widget.fromMarketplaceCheckout) _buildCheckoutSummary(),
        ],
      ),
    );
  }

  /// Build checkout-mode address item with radio selection
  Widget _buildCheckoutAddressItem(dynamic address) {
    return RadioListTile<int>(
      value: address.id ?? 0,
      groupValue: _selectedAddressId,
      onChanged: (value) {
        setState(() {
          _selectedAddressId = value;
        });
      },
      title: Text(
        '${address.line1 ?? 'Address'}, ${address.city ?? ''} - ${address.pinCode ?? ''}',
        style: const TextStyle(fontSize: 14),
      ),
      activeColor: AppColors.primary,
    );
  }

  /// Build profile-mode address item (original style)
  Widget _buildProfileAddressItem(dynamic address, ThemeData theme) {
    return InkWell(
      onTap: () {
        // Update HomeScreenProvider with selected address so Home updates automatically
        final homeProv = Provider.of<HomeScreenProvider>(context, listen: false);
        homeProv.selectedAddress = address;
        homeProv.notifyListeners();

        // Pop back to previous screen
        Navigator.pop(context);
      },
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      address.line1 ?? 'Address',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Type badge (Home, Work, Other)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getAddressTypeLabel(address.type),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${address.city}, ${address.pinCode}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[700],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build checkout summary card
  Widget _buildCheckoutSummary() {
    final marketplaceVm = Provider.of<MarketplaceProvider>(context, listen: false);
    final selectedAddressId = _selectedAddressId;
    final subtotal = widget.subtotal ?? 0.0;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              offset: const Offset(0, -2),
              color: Colors.black.withOpacity(0.08),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal:'),
                Text('₹${subtotal.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: selectedAddressId != null ? () async {
                  // Show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const Center(child: CircularProgressIndicator()),
                  );
                  
                  try {
                    await marketplaceVm.loadDeliveryOptions(selectedAddressId);
                    
                    Navigator.pop(context); // close loading
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeliveryOptionsScreen(
                          addressId: selectedAddressId,
                          subtotal: marketplaceVm.deliverySubtotal,
                        ),
                      ),
                    );
                  } catch (e) {
                    Navigator.pop(context); // close loading
                    debugPrint('Failed to load delivery options: $e');
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: Colors.grey[300],
                ),
                child: const Text('Continue to Delivery Options →'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to display address type
  String _getAddressTypeLabel(int? type) {
    switch (type) {
      case 1:
        return 'Home';
      case 2:
        return 'Work';
      case 3:
        return 'Other';
      default:
        return 'Address';
    }
  }
}
