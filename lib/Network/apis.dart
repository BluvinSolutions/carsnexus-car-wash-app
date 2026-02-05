// change the name ApiKeys to Api_Endpoints
class Api_Endpoints {
  // ========== BASE URL FOR APIS ==========
  static const String siteUrl = "https://voyzo.in/api/user/";

  // ========== BASE URLS FOR IMAGES ==========
  // Product images (for `primary_image`)
  static const String productImageBaseUrl = "https://voyzo.in/uploads/products/";

  // Shop images (for `shop.image` / `imageUri`)
  static const String shopImageBaseUrl = "https://voyzo.in/upload/";

  // API CONNECTION CHECK
  static const String apiConnectionTest = "apiConnectionTest";

  // AUTHENTICATION APIS
  static const String login = "login";
  static const String register = "register";
  static const String forgotPassword = "forgot";
  static const String forgotOtpValidate = "forgot/validate";
  static const String newPassword = "newpassword";

  // HOME / SHOP APIS
  static const String getShops = "shop";  // ?lat&lon&radius&cat_id
  static const String getShopDetails = "shop/{id}";
  static const String getShopNumbers = "simpleState";
  static const String getHomeScreen = "home";
  static const String getPackageDetails = "package/{id}";
  static const String getServiceDetails = "category/{id}";

  // PROFILE SCREEN APIS
  static const String getProfile = "profile";
  static const String getFaq = "faq";
  static const String getPrivacy = "privacy";
  static const String notification = "notification";
  static const String review = "review";

  static const String profileUpdate = "profile/update";
  static const String profilePictureUpdate = "profile/picture/update";
  static const String updatePassword = "profile/password/update";
  static const String notificationKey = "noti/setting";

  // BOOKING APIs
  static const String getBookings = "booking";
  static const String getBookingDetails = "booking/{id}";
  static const String getVehical = "vehicles";
  static const String getVehicalDetails = "vehicles/{id}";
  static const String addVehicle = "vehicles";
  static const String deleteVehicle = "vehicles/{id}";
  static const String getVehicleBrands = "vehicleBrand";
  static const String getVehicalModels = "vehicleModel/{id}";
  static const String getAddress = "addresses";
  static const String addAddress = "addresses";
  static const String bookSlot = "booking";
  static const String paymentSettings = "payment/setting";
  static const String bookPayment = "booking/{id}/payment";

  // ========= MARKETPLACE ENDPOINTS =========
  static const String marketplaceStore = "store";
  static const String marketplaceStoreCategory = "store/category/{id}";
  static const String marketplaceProduct = "product/{id}";

  static const String marketplaceCartAdd = "cart/add";
  static const String marketplaceCart = "cart";
  static const String marketplaceCartUpdate = "cart/update";
  static const String marketplaceCartRemove = "cart/remove";

  static const String marketplaceCheckoutDeliveryMethod = "checkout/delivery-method";
  static const String marketplaceCheckoutReview = "checkout/review";
  static const String marketplaceCheckoutPlaceOrder = "checkout/placeorder";

  static const String marketplaceWishlistToggle = "wishlist/toggle";
  static const String marketplaceWishlist = "wishlist";

  // Orders
  static const String marketplaceOrders = "orders";             // GET list
  static const String marketplaceOrderDetails = "orders/{id}";  // GET single
  static const String marketplaceOrderCancel = "orders/{id}/cancel"; // POST cancel
  static const String marketplaceInvoice = "invoice/{id}";

  // ===================== USER ACTIVITY =====================

  // ---------- SEARCH HISTORY ----------
  static const String searchHistory = "search-history";                // GET list
  static const String searchHistorySave = "search-history";            // POST add
  static const String searchHistoryDelete = "search-history/{id}";     // DELETE single
  static const String searchHistoryClear = "search-history";           // DELETE all

  // ---------- RECENTLY VIEWED ----------
  static const String recentlyViewed = "recently-viewed";              // GET list
  static const String recentlyViewedTrack = "recently-viewed";         // POST record shop view
  static const String recentlyViewedClear = "recently-viewed";         // DELETE all

  // ---------- BOOKMARKS ----------   
  static const String bookmarks = "bookmarks";                         // GET list
  static const String bookmarksToggle = "bookmarks/toggle";            // POST toggle bookmark
  static const String bookmarksCheck = "bookmarks/check/{shop_id}";    // GET check bookmarked
  static const String bookmarksDelete = "bookmarks/{id}";              // DELETE single

  // ===================== TICKETS (Support) =====================

  /// List tickets by status: 0=open, 1=in_progress, 2=completed, 3=closed
  static const String ticketsByStatus = "tickets/{status}";

  /// Create new ticket
  static const String ticketCreate = "ticket";

  /// View single ticket (by numeric id)
  static const String ticketDetails = "ticket/{id}";


  // DYNAMIC URL GENERATORS FOR THE NEW SHOP LOGIC
  static String shopsWithLocation({
    required double lat,
    required double lon,
    int radius = 10,
    int? catId,
  }) {
    String url = "$getShops?lat=$lat&lon=$lon&radius=$radius";
    if (catId != null) {
      url += "&cat_id=$catId";
    }
    return url;
  }
}
