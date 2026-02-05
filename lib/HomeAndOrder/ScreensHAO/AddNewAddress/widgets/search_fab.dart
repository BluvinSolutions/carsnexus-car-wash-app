import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';

class SearchFabOrBar extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onExpandToggle;
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClose;

  const SearchFabOrBar({
    super.key,
    required this.isExpanded,
    required this.onExpandToggle,
    required this.controller,
    required this.onSubmitted,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    if (!isExpanded) {
      return FloatingActionButton(
        heroTag: 'searchFab',
        onPressed: onExpandToggle,
        backgroundColor: AppColors.primary,
        elevation: 6,
        child: const Icon(Icons.search, color: Colors.white),
      );
    }

    return Container(
      width: MediaQuery.of(context).size.width * 0.65,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Search location or shop',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (value) {
                final query = value.trim();
                if (query.isEmpty) {
                  return;
                }
                onSubmitted(query);
              },
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close, size: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
