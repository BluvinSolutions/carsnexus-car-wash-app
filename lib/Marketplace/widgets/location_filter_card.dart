import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/marketplace_provider.dart';

/// Location + radius filter card for Marketplace
/// Self-consumes MarketplaceProvider (Option A)
class LocationFilterCard extends StatefulWidget {
  const LocationFilterCard({super.key});

  @override
  State<LocationFilterCard> createState() => _LocationFilterCardState();
}

class _LocationFilterCardState extends State<LocationFilterCard> {
  late TextEditingController _controller;
  int _selectedRadius = 10;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _detectLocation(MarketplaceProvider vm) async {
    setState(() => _isLoading = true);

    try {
      await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition();

      vm.setLocation(
        newLat: pos.latitude,
        newLon: pos.longitude,
        newRadiusKm: _selectedRadius,
      );

      // Optional reverse geocode to normalize
      try {
        final placemarks = await placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          _controller.text = "${p.locality}, ${p.administrativeArea}";
        }
      } catch (_) {}

    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to detect location')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _applyLocation(MarketplaceProvider vm) async {
    final query = _controller.text.trim();

    // Case 1: User typed address
    if (query.isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        final results = await locationFromAddress(query);
        if (results.isNotEmpty) {
          final loc = results.first;

          vm.setLocation(
            newLat: loc.latitude,
            newLon: loc.longitude,
            newRadiusKm: _selectedRadius,
          );

          // Optional reverse geocode to clean text
          try {
            final placemarks = await placemarkFromCoordinates(
              loc.latitude,
              loc.longitude,
            );
            if (placemarks.isNotEmpty) {
              final p = placemarks.first;
              _controller.text = "${p.locality}, ${p.administrativeArea}";
            }
          } catch (_) {}
        }
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location not found')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
    // Case 2: No input → apply radius only
    else {
      vm.setLocation(
        newLat: vm.lat,
        newLon: vm.lon,
        newRadiusKm: _selectedRadius,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketplaceProvider>(
      builder: (context, vm, _) {
        return Card(
          elevation: 0,
          color: const Color(0xFFF6F7FB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find Products Near You',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Location search field
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Search for a location...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _applyLocation(vm),
                ),
                const SizedBox(height: 12),

                // Detect location button
                OutlinedButton.icon(
                  onPressed: _isLoading ? null : () => _detectLocation(vm),
                  icon: const Icon(Icons.my_location_outlined),
                  label: Text(
                    vm.lat != null && vm.lon != null
                        ? 'Using location (${vm.lat!.toStringAsFixed(2)}, ${vm.lon!.toStringAsFixed(2)})'
                        : 'Detect my location',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.grey),
                    minimumSize: const Size.fromHeight(40),
                  ),
                ),
                const SizedBox(height: 12),

                // Radius + Apply row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedRadius,
                        decoration: InputDecoration(
                          labelText: 'Radius (km)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [5, 10, 20, 30, 40, 50]
                            .map((radius) => DropdownMenuItem(
                                  value: radius,
                                  child: Text('$radius km'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedRadius = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : () => _applyLocation(vm),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
