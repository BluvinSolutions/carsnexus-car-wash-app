import 'package:voyzo/Authentication/model/forgot_password_screen_response.dart';
import 'package:voyzo/Authentication/model/login_response_model.dart';
import 'package:voyzo/Authentication/model/new_password_response.dart';
import 'package:voyzo/Authentication/model/notification_keys_response.dart';
import 'package:voyzo/Authentication/model/register_response_model.dart';
import 'package:voyzo/Authentication/model/validate_otp_response.dart';
import 'package:voyzo/HomeAndOrder/model/add_address_response.dart';
import 'package:voyzo/HomeAndOrder/model/add_vehicle_response.dart';
import 'package:voyzo/HomeAndOrder/model/address_list_response.dart';
import 'package:voyzo/HomeAndOrder/model/book_slot_response.dart';
import 'package:voyzo/HomeAndOrder/model/category_response.dart';
import 'package:voyzo/HomeAndOrder/model/home_screen_response.dart';
import 'package:voyzo/HomeAndOrder/model/package_details_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_count_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_details_response.dart';
import 'package:voyzo/HomeAndOrder/model/shop_list_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehical_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehicle_brand_response.dart';
import 'package:voyzo/HomeAndOrder/model/vehicle_model_response.dart';

import 'package:voyzo/Network/api_connection_test_response_model.dart';
import 'package:voyzo/Network/apis.dart';
import 'package:voyzo/Profile/models/booking_details_response.dart';
import 'package:voyzo/Profile/models/booking_payment_response.dart';
import 'package:voyzo/Profile/models/booking_response.dart';
import 'package:voyzo/Profile/models/bookmarks_response.dart';
import 'package:voyzo/Profile/models/faq_response.dart';
import 'package:voyzo/Profile/models/notification_response.dart';
import 'package:voyzo/Profile/models/payment_keys_response.dart';
import 'package:voyzo/Profile/models/privacy_response.dart';
import 'package:voyzo/Profile/models/profile_response.dart';
import 'package:voyzo/Profile/models/review_response.dart';
import 'package:voyzo/Profile/models/update_password_response.dart';
import 'package:voyzo/Profile/models/update_profile_response.dart';

// ignore: depend_on_referenced_packages
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:voyzo/Support/models/ticket_list_response.dart';
import 'package:voyzo/Support/models/ticket_detail_response.dart';

import 'package:voyzo/Marketplace/models/delivery_options_response.dart';
import 'package:voyzo/Marketplace/models/cart_response.dart';
import 'package:voyzo/Marketplace/models/simple_response.dart';
import 'package:voyzo/Marketplace/models/orders_response.dart';
import 'package:voyzo/Marketplace/models/order_detail_response.dart';
import 'package:voyzo/Marketplace/models/store_response.dart';
import 'package:voyzo/Marketplace/models/wishlist_response.dart';
import 'package:voyzo/HomeAndOrder/model/search_history_response.dart';
import 'package:voyzo/HomeAndOrder/model/recently_viewed_response.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: Api_Endpoints.siteUrl)
abstract class RestClient {
  factory RestClient(Dio dio, {String? baseUrl}) = _RestClient;

  // =================== AUTH ===================

  @POST(Api_Endpoints.login)
  Future<LoginResponse> login(@Body() Map<String, dynamic> body);

  @POST(Api_Endpoints.register)
  Future<RegisterResponse> register(@Body() Map<String, dynamic> body);

  @POST(Api_Endpoints.forgotPassword)
  Future<ForgotPasswordResponse> getOTP(@Body() Map<String, dynamic> body);

  @POST(Api_Endpoints.forgotOtpValidate)
  Future<ValidateOtpResponse> validateOtp(@Body() Map<String, dynamic> body);

  @POST(Api_Endpoints.newPassword)
  Future<NewPasswordResponse> newPassword(@Body() Map<String, dynamic> body);

  // =================== BOOKINGS / PROFILE ===================

  @GET(Api_Endpoints.getBookings)
  Future<BookingResponse> getBookingList();

  @GET(Api_Endpoints.getBookingDetails)
  Future<BookingDetailsResponse> getBookingDetails(@Path() int id);

  @GET(Api_Endpoints.getProfile)
  Future<ProfileResponse> getProfileSettings();

  @GET(Api_Endpoints.getFaq)
  Future<FaqResponse> getFaq();

  @GET(Api_Endpoints.getPrivacy)
  Future<PrivacyResponse> privacy();

  @GET(Api_Endpoints.notification)
  Future<NotificationResponse> getNotification();

  /// Existing "simple" shop list (no location filtering)
  @GET(Api_Endpoints.getShops)
  Future<ShopListResponse> getShopList();

  /// Location-aware shops with radius and optional category
  @GET(Api_Endpoints.getShops)
  Future<ShopListResponse> getShopsWithLocation(
    @Query('lat') double latitude,
    @Query('lon') double longitude,
    @Query('radius') double radius,
    @Query('cat_id') int? categoryId,
  );

  @GET(Api_Endpoints.getShopDetails)
  Future<ShopDetails> getShopDetails(@Path() int id);

  @GET(Api_Endpoints.getShopNumbers)
  Future<ShopCountResponse> shopCounting();

  @GET(Api_Endpoints.getHomeScreen)
  Future<HomeScreenResponse> getHomeScreen();

  @GET(Api_Endpoints.getPackageDetails)
  Future<PackageDetailsResponse> getPackageDetails(@Path() int id);

  @GET(Api_Endpoints.getServiceDetails)
  Future<CategoryResponse> getServiceDetails(@Path() int id);

  @GET(Api_Endpoints.getVehical)
  Future<VehicleResponse> getVehicles();

  @GET(Api_Endpoints.getVehicalDetails)
  Future<VehicalResponseData> getVehicleDetail(@Path() int id);

  @POST(Api_Endpoints.addVehicle)
  Future<VehicalAddResponse> addVehicle(@Body() Map<String, dynamic> body);

  @DELETE(Api_Endpoints.deleteVehicle)
  Future<SimpleResponse> deleteVehicle(@Path() int id);

  @GET(Api_Endpoints.getVehicleBrands)
  Future<VehicalBrandResponse> getVehicleBrands();

  @GET(Api_Endpoints.getVehicalModels)
  Future<VehicleModelsResponse> getVehicleModel(@Path() int id);

  @GET(Api_Endpoints.notificationKey)
  Future<NotificationKeysResponse> notificationKeys();

  @GET(Api_Endpoints.getAddress)
  Future<AddressListResponse> showAddressList();

  @POST(Api_Endpoints.addAddress)
  Future<AddAddressResponse> addAddress(@Body() Map<String, dynamic> body);

  @POST(Api_Endpoints.getBookings)
  Future<BookSlot> booking(@Body() Map<String, dynamic> body);

  @GET(Api_Endpoints.paymentSettings)
  Future<PaymentKeysResponse> getPaymentSettings();

  @POST(Api_Endpoints.bookPayment)
  Future<BookingPaymentResponse> bookingPayment(
    @Path() int id,
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.profileUpdate)
  Future<UpdateProfileResponse> updateProfileDetails(
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.profilePictureUpdate)
  Future<UpdateProfileResponse> updatePicture(
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.updatePassword)
  Future<UpdatePasswordResponse> updatePassword(
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.review)
  Future<ReviewResponse> sendReview(@Body() Map<String, dynamic> body);

  @GET(Api_Endpoints.apiConnectionTest)
  Future<ApiConnectionTestResponse> apiConnectionTest();

  // ============================================================
  // ===============      MARKETPLACE STORE     ==================
  // ============================================================

  @GET(Api_Endpoints.marketplaceStore)
  Future<StoreResponse> getMarketplaceStore(
    @Query('lat') double? lat,
    @Query('lon') double? lon,
    @Query('radius') int? radius,
    @Query('search') String? search,
    @Query('category_id') int? categoryId,
    @Query('min_price') double? minPrice,
    @Query('max_price') double? maxPrice,
  );

  @GET(Api_Endpoints.marketplaceStoreCategory)
  Future<StoreResponse> getMarketplaceStoreByCategory(
    @Path('id') int categoryId,
  );

  // Single product details
  @GET(Api_Endpoints.marketplaceProduct)
  Future<HttpResponse<dynamic>> getMarketplaceProduct(@Path('id') int id);



  // ============================================================
  // ===================      CART     ==========================
  // ============================================================

  @GET(Api_Endpoints.marketplaceCart)
  Future<CartResponse> getMarketplaceCart();

  @POST(Api_Endpoints.marketplaceCartAdd)
  Future<SimpleResponse> marketplaceAddToCart(
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.marketplaceCartUpdate)
  Future<SimpleResponse> marketplaceUpdateCart(
    @Body() Map<String, dynamic> body,
  );

  // unified remove-cart endpoint
  @POST(Api_Endpoints.marketplaceCartRemove)
  Future<SimpleResponse> marketplaceRemoveCartItem(
    @Body() Map<String, dynamic> body,
  );

  // ============================================================
  // ===================  CHECKOUT  =============================
  // ============================================================

  @GET(Api_Endpoints.marketplaceCheckoutDeliveryMethod)
  Future<DeliveryOptionsResponse> getMarketplaceDeliveryOptions(
    @Query('address_id') int addressId,
  );

  @POST(Api_Endpoints.marketplaceCheckoutReview)
  Future<SimpleResponse> marketplaceReviewOrder(
    @Body() Map<String, dynamic> body,
  );

  @POST(Api_Endpoints.marketplaceCheckoutPlaceOrder)
  Future<SimpleResponse> marketplacePlaceOrder(
    @Body() Map<String, dynamic> body,
  );

  // ============================================================
  // ===================  WISHLIST  =============================
  // ============================================================

  @POST(Api_Endpoints.marketplaceWishlistToggle)
  Future<SimpleResponse> marketplaceToggleWishlist(
    @Body() Map<String, dynamic> body,
  );

  @GET(Api_Endpoints.marketplaceWishlist)
  Future<WishlistResponse> getMarketplaceWishlist();

  // ============================================================
  // ===================  ORDERS  ===============================
  // ============================================================

  /// Orders list (Laravel returns a paginator; `page` is optional here)
  @GET(Api_Endpoints.marketplaceOrders)
  Future<OrdersResponse> getMarketplaceOrders(
    @Query('page') int page,
  );

  /// Single order details
  @GET(Api_Endpoints.marketplaceOrderDetails)
  Future<OrderDetailResponse> getMarketplaceOrderDetails(
    @Path('id') int orderId,
  );

  /// Cancel order
  @POST(Api_Endpoints.marketplaceOrderCancel)
  Future<SimpleResponse> cancelMarketplaceOrder(
    @Path('id') int orderId,
    @Body() Map<String, dynamic> body,
  );

  // ============================================================
  // ===================  SUPPORT / TICKETS  =====================
  // ============================================================

  /// List tickets by status:
  /// 0 = Open, 1 = In Progress, 2 = Completed, 3 = Closed
  @GET(Api_Endpoints.ticketsByStatus)
  Future<TicketListResponse> getTicketsByStatus(
    @Path('status') int status,
    @Query('page') int page,
  );

  /// Single ticket details (uses numeric `id` from list)
  @GET(Api_Endpoints.ticketDetails)
  Future<TicketDetailResponse> getTicketDetails(
    @Path('id') int id,
  );

  /// Create a new ticket (multipart because of attachments[])
  @MultiPart()
  @POST(Api_Endpoints.ticketCreate)
  Future<SimpleResponse> createTicket(
    @Part(name: 'name') String name,
    @Part(name: 'email') String email,
    @Part(name: 'phone_no') String phoneNo,
    @Part(name: 'department_id') int departmentId,
    @Part(name: 'related_service') int relatedServiceId,
    @Part(name: 'priority') int priority,
    @Part(name: 'subject') String subject,
    @Part(name: 'message') String message,
    @Part(name: 'booking_id') String? bookingId,
    @Part(name: 'attachments[]') List<MultipartFile>? attachments,
  );

  /// Fetch replies of a ticket
  @GET("ticket/{id}/replies")
  Future<dynamic> getTicketReplies(
    @Path('id') int ticketId,
  );

  /// Reply to a ticket
  @POST("ticket/{id}/reply")
  Future<SimpleResponse> replyToTicket(
    @Path('id') int ticketId,
    @Body() Map<String, dynamic> body,
  );

  /// Delete a reply
  @DELETE("ticket/reply/{id}")
  Future<SimpleResponse> deleteReply(
    @Path('id') int replyId,
  );

  // ============================================================
  // ===================  SEARCH HISTORY  =======================
  // ============================================================

  /// Get search history list
  @GET(Api_Endpoints.searchHistory)
  Future<SearchHistoryResponse> getSearchHistory();

  /// Save a search query to history
  @POST(Api_Endpoints.searchHistorySave)
  Future<SearchHistoryResponse> postSearchHistory(
    @Body() Map<String, dynamic> body,
  );

  /// Delete a single search history item
  @DELETE(Api_Endpoints.searchHistoryDelete)
  Future<SearchHistoryResponse> deleteSingleSearchHistory(
    @Path('id') int id,
  );

  /// Clear all search history
  @DELETE(Api_Endpoints.searchHistoryClear)
  Future<SearchHistoryResponse> clearSearchHistory();

// ============================================================
// ==================  RECENTLY VIEWED  ======================
// ============================================================

  /// Get recently viewed shops list
  @GET(Api_Endpoints.recentlyViewed)
  Future<RecentlyViewedResponse> getRecentlyViewed();

  /// Track/add a shop view to recently viewed
  @POST(Api_Endpoints.recentlyViewedTrack)
  Future<SimpleResponse> addRecentlyViewed(@Body() Map<String, dynamic> body);

  /// Delete a recently viewed entry
  @DELETE("${Api_Endpoints.recentlyViewedClear}/{id}")
  Future<SimpleResponse> deleteRecentlyViewed(@Path('id') int id);

// ============================================================
// ======================  BOOKMARKS  ==========================
// ============================================================

  /// Get all bookmarks (returns list of shops)
  @GET(Api_Endpoints.bookmarks)
  Future<BookmarkListResponse> getBookmarksList();

  /// Toggle bookmark for a shop
  @POST(Api_Endpoints.bookmarksToggle)
  Future<BookmarkToggleResponse> toggleBookmark(
      @Body() Map<String, dynamic> body);

  /// Check if a shop is bookmarked
  @GET(Api_Endpoints.bookmarksCheck)
  Future<BookmarkCheckResponse> checkBookmarkStatus(
      @Path('shop_id') int shopId);

  /// Delete a bookmark by its bookmark ID
  @DELETE(Api_Endpoints.bookmarksDelete)
  Future<SimpleResponse> deleteBookmark(@Path('id') int bookmarkId);
}
