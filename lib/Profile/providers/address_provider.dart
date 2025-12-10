import 'package:flutter/foundation.dart';
import 'package:voyzo/HomeAndOrder/model/address_list_response.dart';
import 'package:voyzo/Network/api_service.dart';
import 'package:voyzo/Network/dio_client.dart';

class AddressProvider extends ChangeNotifier {
  bool isLoading = false;
  String? error;
  List<AddressListData> addresses = [];

  // FIX: Fetch all addresses from backend using RestClient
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
        debugPrint('❌ Failed to load addresses: $error');
      }
    } catch (e) {
      error = 'Unexpected error while loading addresses: $e';
      debugPrint('❌ Error loading addresses: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // FIX: Refresh addresses list (useful when new address is added)
  Future<void> refreshAddresses() async {
    await fetchAddresses();
  }

  // FIX: Clear error state
  void clearError() {
    error = null;
    notifyListeners();
  }
}
