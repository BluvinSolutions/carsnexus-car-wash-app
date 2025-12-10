import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/app_bar_back_icon.dart';

import 'providers/support_tickets_provider.dart';
import 'widgets/ticket_card.dart';
import 'models/ticket_list_response.dart';
import 'ticket_detail_screen.dart';

class ViewAllTicketsScreen extends StatefulWidget {
  const ViewAllTicketsScreen({super.key});

  @override
  State<ViewAllTicketsScreen> createState() => _ViewAllTicketsScreenState();
}

class _ViewAllTicketsScreenState extends State<ViewAllTicketsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  String _statusFromIndex(int index) {
    switch (index) {
      case 0:
        return 'Open';
      case 1:
        return 'In Progress';
      case 2:
        return 'Completed';
      case 3:
        return 'Closed';
      default:
        return 'Open';
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Load "Open" tickets initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SupportTicketsProvider>();
      provider.fetchTickets('Open', page: 1);
    });
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final status = _statusFromIndex(_tabController.index);
    final provider = context.read<SupportTicketsProvider>();

    // Lazy-load each tab the first time it’s opened
    if (!provider.isLoading(status) &&
        provider.ticketsByStatus(status).isEmpty) {
      provider.fetchTickets(status, page: 1);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Support Tickets'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: const AppBarBack(),
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            color: AppColors.white,
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              isScrollable: true,
              indicatorPadding: EdgeInsets.zero,
              indicator: const UnderlineTabIndicator(
                borderSide:
                BorderSide(color: AppColors.primary, width: 3.0),
                insets: EdgeInsets.symmetric(horizontal: 0.0),
              ),
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.subText,
              labelStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
              tabs: const [
                Tab(text: 'Open'),
                Tab(text: 'In Progress'),
                Tab(text: 'Completed'),
                Tab(text: 'Closed'),
              ],
            ),
          ),
          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _TicketsTab(status: 'Open'),
                _TicketsTab(status: 'In Progress'),
                _TicketsTab(status: 'Completed'),
                _TicketsTab(status: 'Closed'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketsTab extends StatelessWidget {
  final String status;
  const _TicketsTab({required this.status});

  @override
  Widget build(BuildContext context) {
    return Consumer<SupportTicketsProvider>(
      builder: (context, provider, _) {
        final List<Ticket> tickets = provider.ticketsByStatus(status);
        final bool loading = provider.isLoading(status);
        final String? error = provider.error(status);

        if (loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (error != null) {
          return Center(
            child: Text(
              error,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (tickets.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No $status tickets',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tickets.length,
          itemBuilder: (context, index) {
            final ticket = tickets[index];
            return TicketCard(
              ticket: ticket,
              onViewPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TicketDetailScreen(
                      ticketId: ticket.id,
                      ticketCode: ticket.ticketId,
                      subject: ticket.title,
                      status: ticket.status,
                      urgency: ticket.urgency,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
