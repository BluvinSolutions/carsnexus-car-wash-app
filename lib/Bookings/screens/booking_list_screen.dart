import 'package:voyzo/Localization/localization_constant.dart';
import 'package:voyzo/Bookings/providers/bookings_history_provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';
import 'package:voyzo/Bookings/widgets/booking_item.dart';
import 'package:voyzo/Widgets/constant_widget.dart';
import 'package:voyzo/Bookings/widgets/shimmers/booking_item_shimmer.dart';
import 'package:voyzo/lang_const.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Widgets/gradient_app_bar.dart';

// PHASE 3.1: Tab widgets for AutomaticKeepAliveClientMixin
class BookingTabView extends StatefulWidget {
  final String status;
  final String emptyMessage;

  const BookingTabView({
    super.key,
    required this.status,
    required this.emptyMessage,
  });

  @override
  State<BookingTabView> createState() => _BookingTabViewState();
}

class _BookingTabViewState extends State<BookingTabView>
    with AutomaticKeepAliveClientMixin {
  static final _emptyTextStyle = GoogleFonts.poppins(
    color: AppColors.subText,
    fontSize: 16,
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // No provider listen here — illegal
  }

  Future<void> _refreshBookings() async {
    final provider = context.read<BookingHistoryProvider>();

    print("🔄 Refreshing data for status: ${widget.status}");
    provider.loadState[widget.status] = LoadingState.loading;
    await provider.loadBookingsForStatus(widget.status);

    print("✔ Refresh completed for ${widget.status}");
  }

  // PHASE 3.5: Shimmer Budgeting
  SliverList _buildShimmerList(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    const itemHeight = 120.0;

    int shimmerCount = (deviceHeight / itemHeight).ceil();
    shimmerCount = shimmerCount.clamp(2, 8);

    print("✨ Shimmer count for ${widget.status}: $shimmerCount");

    const shimmerWidget = RepaintBoundary(child: BookingItemShimmer());

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: index < shimmerCount - 1
              ? const EdgeInsets.only(bottom: 12)
              : EdgeInsets.zero,
          child: shimmerWidget,
        ),
        childCount: shimmerCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final provider = context.watch<BookingHistoryProvider>();

    // PHASE 3.5.1: Get list based on status
    final currentList = () {
      switch (widget.status) {
        case 'pending':
          return provider.pendingList;
        case 'current':
          return provider.currentList;
        case 'complete':
          return provider.completeList;
        case 'cancel':
          return provider.cancelList;
        default:
          return <dynamic>[];
      }
    }();

    final isLoading = provider.loadState[widget.status] == LoadingState.loading;

    print(
        "📦 Status: ${widget.status} | Loading: $isLoading | Count: ${currentList.length}");

    if (currentList.isEmpty && !isLoading) {
      return RefreshIndicator(
        onRefresh: _refreshBookings,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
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
                        widget.emptyMessage,
                        textAlign: TextAlign.center,
                        style: _emptyTextStyle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshBookings,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(Amount.screenMargin),
            sliver: isLoading
                ? _buildShimmerList(context)
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: index < currentList.length - 1
                              ? const EdgeInsets.only(bottom: 12)
                              : EdgeInsets.zero,
                          child: RepaintBoundary(
                            child: BookingItems(
                              status: widget.status,
                              data: currentList[index],
                            ),
                          ),
                        );
                      },
                      childCount: currentList.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late BookingHistoryProvider bookingHistoryProvider;

  static final _appBarTitleStyle = GoogleFonts.poppins(
    fontWeight: FontWeight.w700,
    fontSize: 20,
  );

  static final _tabLabelStyle = GoogleFonts.poppins(
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );

  static final _tabUnselectedLabelStyle = GoogleFonts.poppins(
    fontWeight: FontWeight.w500,
    fontSize: 14,
  );

  @override
  void initState() {
    super.initState();
    bookingHistoryProvider =
        Provider.of<BookingHistoryProvider>(context, listen: false);
    _tabController = TabController(length: 4, vsync: this);

    // FIX: Load data initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("📥 Initial provider loadBookings()");
      bookingHistoryProvider.loadBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshBookings() async {
    print("🔁 Refreshing ALL tabs...");
    bookingHistoryProvider.bookingLoading = true;
    await bookingHistoryProvider.loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    bookingHistoryProvider = Provider.of<BookingHistoryProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: GradientAppBar(
        centerTitle: false,
        elevation: 0,
        title: Text(
          getTranslated(context, LangConst.myBookings).toString(),
          style: _appBarTitleStyle,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            color: Colors.transparent,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white
                    .withOpacity(0.15), // optional subtle frosted base
                borderRadius: BorderRadius.circular(25),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                labelPadding: const EdgeInsets.symmetric(horizontal: 12),
                indicator: BoxDecoration(
                  color: Colors.white, // pill stays white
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
                labelColor: AppColors.accent, // dark accent on white pill
                unselectedLabelColor:
                    Colors.white.withOpacity(0.75), // readable
                labelStyle: _tabLabelStyle,
                unselectedLabelStyle: _tabUnselectedLabelStyle,
                tabs: [
                  Tab(
                      text:
                          getTranslated(context, LangConst.pending).toString()),
                  Tab(
                      text:
                          getTranslated(context, LangConst.current).toString()),
                  Tab(
                      text: getTranslated(context, LangConst.complete)
                          .toString()),
                  Tab(
                      text:
                          getTranslated(context, LangConst.cancel).toString()),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BookingTabView(
              status: "pending", emptyMessage: "No pending bookings found."),
          BookingTabView(
              status: "current", emptyMessage: "No current bookings found."),
          BookingTabView(
              status: "complete", emptyMessage: "No completed bookings found."),
          BookingTabView(
              status: "cancel", emptyMessage: "No cancelled bookings found."),
        ],
      ),
    );
  }
}
