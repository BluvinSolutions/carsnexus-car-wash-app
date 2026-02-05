
```
lib
├─ Authentication
│  ├─ forgot_password_screen.dart
│  ├─ login_screen.dart
│  ├─ model
│  │  ├─ forgot_password_screen_response.dart
│  │  ├─ login_response_model.dart
│  │  ├─ new_password_response.dart
│  │  ├─ notification_keys_response.dart
│  │  ├─ register_response_model.dart
│  │  └─ validate_otp_response.dart
│  ├─ otp_verification_screen.dart
│  ├─ provider
│  │  └─ auth_provider.dart
│  ├─ set_new_password_screen.dart
│  └─ sign_up_screen.dart
├─ Bookings
│  ├─ controllers
│  ├─ models
│  │  ├─ booking_detail_response.dart
│  │  ├─ booking_list_response.dart
│  │  └─ booking_payment_response.dart
│  ├─ providers
│  │  ├─ bookings_history_provider.dart
│  │  ├─ booking_detail_provider.dart
│  │  ├─ booking_payment_provider.dart
│  │  └─ booking_review_provider.dart
│  ├─ screens
│  │  ├─ booking_detail_screen.dart
│  │  ├─ booking_list_screen.dart
│  │  ├─ booking_schedule_screen.dart
│  │  └─ select_shop_screen.dart
│  ├─ utils
│  │  └─ status_mapper.dart
│  └─ widgets
│     ├─ booking_item.dart
│     ├─ booking_review_card.dart
│     ├─ booking_status_chip.dart
│     └─ shimmers
│        └─ booking_item_shimmer.dart
├─ Constants
│  ├─ keys_values.dart
│  └─ preference_utility.dart
├─ HomeAndOrder
│  ├─ model
│  │  ├─ address_list_response.dart
│  │  ├─ add_address_response.dart
│  │  ├─ add_vehicle_response.dart
│  │  ├─ book_slot_response.dart
│  │  ├─ category_response.dart
│  │  ├─ home_screen_response.dart
│  │  ├─ package_details_response.dart
│  │  ├─ recently_viewed_response.dart
│  │  ├─ search_history_response.dart
│  │  ├─ shop_count_response.dart
│  │  ├─ shop_details_response.dart
│  │  ├─ shop_list_response.dart
│  │  ├─ shop_with_distance.dart
│  │  ├─ vehicale_details_response.dart
│  │  ├─ vehical_response.dart
│  │  ├─ vehicle_brand_response.dart
│  │  └─ vehicle_model_response.dart
│  ├─ provider
│  │  ├─ car_screen_provider.dart
│  │  ├─ home_screen_provider.dart
│  │  ├─ location_shop_provider.dart
│  │  ├─ recently_viewed_provider.dart
│  │  ├─ search_history_provider.dart
│  │  └─ shop_services_provider.dart
│  └─ ScreensHAO
│     ├─ AddNewAddress
│     │  ├─ map
│     │  │  ├─ add_address_map_view.dart
│     │  │  ├─ leaflet_html.dart
│     │  │  └─ map_js_bridge.dart
│     │  └─ widgets
│     │     ├─ radius_selector.dart
│     │     ├─ search_fab.dart
│     │     ├─ shop_card.dart
│     │     └─ shop_image.dart
│     ├─ add_car_screen.dart
│     ├─ add_new_address.dart
│     ├─ add_new_address_original.dart
│     ├─ all_shops_from_pin.dart
│     ├─ bookings_list_screen.dart
│     ├─ booking_details_screen.dart
│     ├─ home_screen.dart
│     ├─ multiple_service_details_screen.dart
│     ├─ my_booking_screen.dart
│     ├─ new_bookings.dart
│     ├─ search_services_screen.dart
│     ├─ select_car_screen.dart
│     ├─ services_lists_screen.dart
│     ├─ service_category_detail
│     │  ├─ service_category_detail_screen.dart
│     │  ├─ service_static_config.dart
│     │  └─ widgets
│     │     └─ expandable_service_tile.dart
│     ├─ service_details_screen.dart
│     ├─ shop_details_screen.dart
│     ├─ shop_list_screen.dart
│     ├─ shop_package_details_screen.dart
│     └─ widgets
│        ├─ home_appbar_shimmer.dart
│        ├─ home_shimmer_skeleton.dart
│        └─ recently_viewed_card.dart
├─ lang_const.dart
├─ Localization
│  ├─ Languages
│  │  ├─ ar.json
│  │  └─ en.json
│  ├─ language_localization.dart
│  └─ localization_constant.dart
├─ main.dart
├─ Marketplace
│  ├─ marketplace_screen.dart
│  ├─ models
│  │  ├─ blocked_cart_item.dart
│  │  ├─ cart_item.dart
│  │  ├─ cart_response.dart
│  │  ├─ category.dart
│  │  ├─ delivery_options_response.dart
│  │  ├─ orders_response.dart
│  │  ├─ order_detail_response.dart
│  │  ├─ order_model.dart
│  │  ├─ product.dart
│  │  ├─ product_detail.dart
│  │  ├─ simple_response.dart
│  │  ├─ store_response.dart
│  │  ├─ wishlist_item.dart
│  │  └─ wishlist_response.dart
│  ├─ providers
│  │  └─ marketplace_provider.dart
│  ├─ screens
│  │  ├─ cart_screen.dart
│  │  ├─ delivery_options_screen.dart
│  │  ├─ orders_screen.dart
│  │  ├─ order_details_screen.dart
│  │  ├─ product_detail_screen.dart
│  │  └─ review_order_screen.dart
│  ├─ widgets
│  │  ├─ buttons
│  │  │  ├─ add_to_cart_button.dart
│  │  │  ├─ move_to_cart_button.dart
│  │  │  ├─ remove_button.dart
│  │  │  └─ wishlist_button.dart
│  │  ├─ chips_category_selector.dart
│  │  ├─ controls
│  │  │  └─ quantity_controls.dart
│  │  ├─ location_filter_bar.dart
│  │  ├─ location_filter_card.dart
│  │  ├─ product_image.dart
│  │  ├─ product_price.dart
│  │  ├─ product_tile.dart
│  │  ├─ search_bar.dart
│  │  └─ wishlist_button.dart
│  └─ wishlist_screen.dart
├─ Network
│  ├─ apis.dart
│  ├─ api_connection_test_response_model.dart
│  ├─ api_service.dart
│  ├─ api_service.g.dart
│  ├─ base_model.dart
│  ├─ dio_client.dart
│  └─ server_error.dart
├─ Onboarding
│  ├─ onboarding_screen.dart
│  └─ widgets
│     └─ onboarding_indicator.dart
├─ Profile
│  ├─ address_screen.dart
│  ├─ add_address_screen.dart
│  ├─ all_addresses_screen.dart
│  ├─ bookmarks_screen.dart
│  ├─ custom_drawer.dart
│  ├─ edit_profile_screen.dart
│  ├─ faq_screen.dart
│  ├─ models
│  │  ├─ booking_details_response.dart
│  │  ├─ booking_payment_response.dart
│  │  ├─ booking_response.dart
│  │  ├─ bookmarks_response.dart
│  │  ├─ bookmark_model.dart
│  │  ├─ faq_response.dart
│  │  ├─ notification_response.dart
│  │  ├─ payment_keys_response.dart
│  │  ├─ privacy_response.dart
│  │  ├─ profile_response.dart
│  │  ├─ review_response.dart
│  │  ├─ shop_model.dart
│  │  ├─ update_password_response.dart
│  │  └─ update_profile_response.dart
│  ├─ my_bookings_screen.dart
│  ├─ my_booking_details_screen.dart
│  ├─ notification_screen.dart
│  ├─ payment_screen.dart
│  ├─ privacy_policy_screen.dart
│  ├─ profile_screen.dart
│  ├─ providers
│  │  ├─ address_provider.dart
│  │  ├─ bookmark_provider.dart
│  │  ├─ faq_screen.dart
│  │  ├─ payment_provider.dart
│  │  ├─ privacy_policy_screen.dart
│  │  └─ profile_provider.dart
│  ├─ setting_screen.dart
│  └─ user_info.dart
├─ Routes
│  └─ routes.dart
├─ Splash
│  ├─ splash_screen.dart
│  ├─ splash_view_model.dart
│  └─ widgets
│     └─ splash_animation.dart
├─ Support
│  ├─ models
│  │  ├─ ticket_detail_response.dart
│  │  ├─ ticket_list_response.dart
│  │  └─ ticket_reply.dart
│  ├─ providers
│  │  ├─ support_tickets_provider.dart
│  │  ├─ ticket_detail_response.dart
│  │  └─ ticket_list_response.dart
│  ├─ raise_new_ticket_screen.dart
│  ├─ support_screen.dart
│  ├─ ticket_detail_screen.dart
│  ├─ view_all_tickets_screen.dart
│  └─ widgets
│     └─ ticket_card.dart
├─ Theme
│  ├─ colors.dart
│  ├─ gradients.dart
│  └─ theme.dart
└─ Widgets
   ├─ address_list_tile.dart
   ├─ app_bar_back_icon.dart
   ├─ booking_items.dart
   ├─ bottom_nav_root.dart
   ├─ constant_widget.dart
   ├─ gradient_appbar_container.dart
   ├─ gradient_app_bar.dart
   ├─ gradient_button.dart
   ├─ gradient_tab_indicator.dart
   ├─ home_location_app_bar.dart
   ├─ hoverable.dart
   ├─ pressable.dart
   ├─ select_car_list_tile.dart
   ├─ shimmers
   │  └─ booking_item_shimmer.dart
   ├─ shop_list_tile_widget.dart
   └─ shop_package_widget.dart

```