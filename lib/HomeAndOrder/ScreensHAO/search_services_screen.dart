import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/widgets/recently_viewed_card.dart';
import 'package:voyzo/HomeAndOrder/provider/shop_services_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/search_history_provider.dart';
import 'package:voyzo/HomeAndOrder/provider/recently_viewed_provider.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/service_category_detail/service_category_detail_screen.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';
import 'package:voyzo/HomeAndOrder/ScreensHAO/shop_details_screen.dart';

class SearchServicesScreen extends StatefulWidget {
  const SearchServicesScreen({super.key});

  @override
  State<SearchServicesScreen> createState() => _SearchServicesScreenState();
}

class _SearchServicesScreenState extends State<SearchServicesScreen> {
  final TextEditingController _controller = TextEditingController();
  List filteredServices = [];
  bool typing = false;

  @override
  void initState() {
    super.initState();
    // Fetch search history on init
    Provider.of<SearchHistoryProvider>(context, listen: false).fetchHistory();
    Provider.of<RecentlyViewedProvider>(context, listen: false).fetchRecentlyViewed();
  }

  void _onChanged(String text) {
    final provider = Provider.of<ShopServicesProvider>(context, listen: false);
    if (text.isEmpty) {
      setState(() => typing = false);
      return;
    }
    final query = text.toLowerCase();
    setState(() {
      typing = true;
      filteredServices = provider.services.where((s) {
        return s.name?.toLowerCase().contains(query) ?? false;
      }).toList();
    });
  }

  void _onSubmit(String text) {
    if (text.trim().isEmpty) return;
    Provider.of<SearchHistoryProvider>(context, listen: false)
        .saveHistory(text.trim());
  }

  void _onServiceTap(service) {
    final historyProvider =
        Provider.of<SearchHistoryProvider>(context, listen: false);
    historyProvider.saveHistory(service.name ?? '');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceCategoryDetailScreen(serviceId: service.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyProv = Provider.of<SearchHistoryProvider>(context);
    final shopProv = Provider.of<ShopServicesProvider>(context);

    return Scaffold(
      appBar: GradientAppBar(
        leading: const BackButton(color: Colors.white),
        title: TextField(
          controller: _controller,
          autofocus: false,
          decoration: const InputDecoration(
            hintText: "Search services...",
            hintStyle: TextStyle(color: Colors.white),
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
          onSubmitted: _onSubmit,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _controller.clear();
              setState(() => typing = false);
            },
          )
        ],
      ),
      body: typing == false
          ? _buildHistoryUI(historyProv)
          : _buildServicesUI(shopProv),
    );
  }

  Widget _buildHistoryUI(SearchHistoryProvider p) {
    final recentlyViewedProv = Provider.of<RecentlyViewedProvider>(context);
    
    if (p.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    // Show empty state only if no history AND no recently viewed
    if (p.history.isEmpty && recentlyViewedProv.items.isEmpty) {
      return const Center(child: Text("No recent searches or recently viewed shops"));
    }
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Recent Searches Section
        if (p.history.isNotEmpty) ...[
          Text(
            'Recent Searches',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...p.history.map((item) => Column(
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(item.searchQuery ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => p.deleteHistory(item.id!),
                ),
                onTap: () {
                  _controller.text = item.searchQuery ?? '';
                  _onChanged(_controller.text);
                },
              ),
              const Divider(height: 1),
            ],
          )),
          const SizedBox(height: 16),
        ],

        // Recently Viewed Section
        if (recentlyViewedProv.loading) ...[
          const Center(child: CircularProgressIndicator()),
        ] else if (recentlyViewedProv.items.isNotEmpty) ...[
          Text(
            'Recently Viewed',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...recentlyViewedProv.items.map((entry) {
            final shop = entry.shop;
            return RecentlyViewedCard(
              item: entry,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShopDetailsScreen(id: entry.shop?.id ?? 0),
                  ),
                );
              },
              onRemove: () => recentlyViewedProv.deleteRecentlyViewed(entry.id!),
            );

          }),
        ],
      ],
    );
  }

  Widget _buildServicesUI(ShopServicesProvider p) {
    if (filteredServices.isEmpty) {
      return const Center(child: Text("No matching services"));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filteredServices.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final service = filteredServices[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: service.imageUri ?? '',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                width: 48,
                height: 48,
                color: Colors.grey.shade200,
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          title: Text(
            service.name ?? '',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
          onTap: () => _onServiceTap(service),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

