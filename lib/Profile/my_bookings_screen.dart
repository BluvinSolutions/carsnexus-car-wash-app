import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Bookings/providers/bookings_history_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Widgets/booking_items.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Widgets/shimmers/booking_item_shimmer.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late BookingHistoryProvider bookingHistoryProvider;

  @override
  void initState() {
    super.initState();
    bookingHistoryProvider = Provider.of<BookingHistoryProvider>(context, listen: false);
    _tabController = TabController(length: 4, vsync: this);

    // FIX: Load data initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingHistoryProvider.loadBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshBookings() async {
bookingHistoryProvider.bookingLoading = true;
await bookingHistoryProvider.loadBookings();
  }

  Widget _buildBookingList(List<dynamic> list, String status, String emptyMessage) {
    if (bookingHistoryProvider.bookingLoading) {
      return RefreshIndicator(
        onRefresh: _refreshBookings,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Amount.screenMargin),
          itemCount: 6,
          separatorBuilder: (context, index) => const HeightBox(12),
          itemBuilder: (context, index) => const BookingItemShimmer(),
        ),
      );
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Amount.screenMargin * 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_note_rounded,
                size: 60,
                color: Color(0xffCED5E0),
              ),
              const HeightBox(16),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColors.subText,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshBookings,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (context, index) => const HeightBox(12),
        shrinkWrap: true,
        padding: const EdgeInsets.all(Amount.screenMargin),
        itemBuilder: (context, index) {
          return BookingItems(
            status: status,
            data: list[index],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
   bookingHistoryProvider = Provider.of<BookingHistoryProvider>(context);
 
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 1,
        title: Text(
          getTranslated(context, LangConst.myBookings).toString(),
          style: GoogleFonts.poppins(
            color: AppColors.accent,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F5F9),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                labelPadding: const EdgeInsets.symmetric(horizontal: 12),
                indicator: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.subText,
                labelStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                tabs: [
                  Tab(text: getTranslated(context, LangConst.pending).toString()),
                  Tab(text: getTranslated(context, LangConst.current).toString()),
                  Tab(text: getTranslated(context, LangConst.complete).toString()),
                  Tab(text: getTranslated(context, LangConst.cancel).toString()),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingList(
            bookingHistoryProvider.pendingList,
            "pending",
            getTranslated(context, LangConst.noDataFound) ?? 'No pending bookings found.',
          ),
          _buildBookingList(
            bookingHistoryProvider.currentList,
            "current",
            getTranslated(context, LangConst.noDataFound) ?? 'No current bookings found.',
          ),
          _buildBookingList(
            bookingHistoryProvider.completeList,
            "complete",
            getTranslated(context, LangConst.noDataFound) ?? 'No completed bookings found.',
          ),
          _buildBookingList(
            bookingHistoryProvider.cancelList,
            "cancel",
            getTranslated(context, LangConst.noDataFound) ?? 'No cancelled bookings found.',
          ),
        ],
      ),
    );
  }
}
