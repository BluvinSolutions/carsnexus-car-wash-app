import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Profile/providers/bookmark_provider.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

import '../HomeAndOrder/ScreensHAO/shop_details_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<BookmarkProvider>(context, listen: false);
      prov.fetchBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<BookmarkProvider>(context);
    return Scaffold(
      appBar: const GradientAppBar(
        title: Text('Bookmarks'),
        centerTitle: true,
      ),
      body: prov.fetchLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.bookmarks.isEmpty
              ? const Center(child: Text('No bookmarks found'))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    final bm = prov.bookmarks[index];
                    return ListTile(
                      leading: bm.shop.image != null && bm.shop.image!.isNotEmpty
                          ? Image.network(bm.shop.image!, width: 56, height: 56, fit: BoxFit.cover)
                          : Container(width: 56, height: 56, color: Colors.grey[200]),
                      title: Text(bm.shop.name ?? 'Unknown'),
                      subtitle: Text(bm.shop.address ?? ''),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ShopDetailsScreen(id: bm.shopId),
                          ),
                        );
                      },

                    );
                  },
                  separatorBuilder: (context, index) => const Divider(),
                  itemCount: prov.bookmarks.length,
                ),
    );
  }
}
