import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../Theme/gradients.dart';
import '../providers/marketplace_provider.dart';

/// Compact sticky location filter bar for Marketplace
/// Displays: 📍 {City, State} | {Radius km} | APPLY
/// Tap location icon/text opens modal bottom sheet
class LocationFilterBar extends StatefulWidget {
  const LocationFilterBar({super.key});

  @override
  State<LocationFilterBar> createState() => _LocationFilterBarState();
}

class _LocationFilterBarState extends State<LocationFilterBar> {
  late TextEditingController _controller;
  int _selectedRadius = 10;
  bool _isLoading = false;
  String? _displayLocation;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _updateDisplayLocation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Update display location based on current provider state
  Future<void> _updateDisplayLocation() async {
    final vm = Provider.of<MarketplaceProvider>(context, listen: false);

    if (vm.lat != null && vm.lon != null) {
      try {
        final placemarks = await placemarkFromCoordinates(vm.lat!, vm.lon!);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final locality = p.locality ?? '';
          final adminArea = p.administrativeArea ?? '';
          setState(() {
            _displayLocation =
                '$locality${locality.isNotEmpty && adminArea.isNotEmpty ? ', ' : ''}$adminArea';
            if (_displayLocation!.isEmpty) {
              _displayLocation =
                  '${vm.lat!.toStringAsFixed(2)}, ${vm.lon!.toStringAsFixed(2)}';
            }
          });
          return;
        }
      } catch (_) {}
    }

    // Fallback to coordinates
    if (vm.lat != null && vm.lon != null) {
      setState(() {
        _displayLocation =
            '${vm.lat!.toStringAsFixed(2)}, ${vm.lon!.toStringAsFixed(2)}';
      });
    }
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

      // Update display location
      try {
        final placemarks = await placemarkFromCoordinates(
          pos.latitude,
          pos.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final locality = p.locality ?? '';
          final adminArea = p.administrativeArea ?? '';
          setState(() {
            _displayLocation =
                '$locality${locality.isNotEmpty && adminArea.isNotEmpty ? ', ' : ''}$adminArea';
            if (_displayLocation!.isEmpty) {
              _displayLocation =
                  '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
            }
          });
        }
      } catch (_) {}
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to detect location')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
      if (mounted) {
        Navigator.pop(context);
      }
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

          // Update display location via reverse geocode
          try {
            final placemarks = await placemarkFromCoordinates(
              loc.latitude,
              loc.longitude,
            );
            if (placemarks.isNotEmpty) {
              final p = placemarks.first;
              final locality = p.locality ?? '';
              final adminArea = p.administrativeArea ?? '';
              setState(() {
                _displayLocation =
                    '$locality${locality.isNotEmpty && adminArea.isNotEmpty ? ', ' : ''}$adminArea';
                if (_displayLocation!.isEmpty) {
                  _displayLocation =
                      '${loc.latitude.toStringAsFixed(2)}, ${loc.longitude.toStringAsFixed(2)}';
                }
              });
            }
          } catch (_) {}
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location not found')),
          );
        }
      } finally {
        setState(() => _isLoading = false);
        if (mounted) {
          Navigator.pop(context);
        }
      }
    }
    // Case 2: No input → apply radius only
    else {
      vm.setLocation(
        newLat: vm.lat,
        newLon: vm.lon,
        newRadiusKm: _selectedRadius,
      );
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  /// Show modal bottom sheet for location filter
  void _showLocationFilterSheet(MarketplaceProvider vm) {
    _selectedRadius = vm.radiusKm ?? 10;
    _controller.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateInSheet) {
            return SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    const Text(
                      'Location Filter',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search input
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
                    const SizedBox(height: 16),

                    // Detect location button
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : () => _detectLocation(vm),
                      icon: const Icon(Icons.my_location_outlined),
                      label: const Text('Detect My Location'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.grey),
                        minimumSize: const Size.fromHeight(40),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Radius dropdown
                    DropdownButtonFormField<int>(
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
                          setStateInSheet(() => _selectedRadius = value);
                        }
                      },
                    ),
                    const SizedBox(height: 24),

                    // Buttons row: Cancel + Apply
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              side: const BorderSide(color: Colors.grey),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed:
                                _isLoading ? null : () => _applyLocation(vm),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketplaceProvider>(
      builder: (context, vm, _) {
        // Sync radius from provider
        if (_selectedRadius != (vm.radiusKm ?? 10)) {
          _selectedRadius = vm.radiusKm ?? 10;
        }

        return Material(
          elevation: 4,
          color: Colors.white,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                // Location picker (tappable)
                Expanded(
                  child: InkWell(
                    onTap: () => _showLocationFilterSheet(vm),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 18, color: Colors.black54),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _displayLocation ??
                                  (vm.lat != null && vm.lon != null
                                      ? '${vm.lat!.toStringAsFixed(2)}, ${vm.lon!.toStringAsFixed(2)}'
                                      : 'Set location'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Divider
                Container(
                  width: 1,
                  height: 20,
                  color: Colors.black12,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                // Radius dropdown (compact)
                SizedBox(
                  width: 80,
                  child: DropdownButton<int>(
                    value: _selectedRadius,
                    underline: const SizedBox(),
                    isDense: true,
                    isExpanded: true,
                    items: const [5, 10, 20, 30, 40, 50]
                        .map((radius) => DropdownMenuItem(
                              value: radius,
                              child: Text(
                                '${radius}km',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedRadius = value);
                      }
                    },
                  ),
                ),

                // Divider
                Container(
                  width: 1,
                  height: 20,
                  color: Colors.black12,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                // Apply button
                SizedBox(
                  height: 36,
                  child: GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () {
                            vm.setLocation(
                              newLat: vm.lat,
                              newLon: vm.lon,
                              newRadiusKm: _selectedRadius,
                            );
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppGradients.primaryAppBar,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: _isLoading
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'APPLY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
