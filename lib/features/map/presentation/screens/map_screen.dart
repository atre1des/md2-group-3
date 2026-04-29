import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:unirate/core/constants/kazakhstan_universities.dart';
import 'package:unirate/core/theme/app_colors.dart';
import 'package:unirate/features/map/domain/entities/location_entity.dart';
import 'package:unirate/features/map/presentation/providers/map_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Safe fallback used when GPS is unavailable — geographic centre of Kazakhstan
  static const _kazakhstanCenter = LatLng(48.0, 67.0);
  // Zoom level that fits the full east–west span of Kazakhstan (~32° longitude)
  static const _kazakhstanZoom = 4.5;

  final _mapController = MapController();
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    // After the first frame the map controller is attached; fit all university
    // pins into view so none are off-screen regardless of device width.
    WidgetsBinding.instance.addPostFrameCallback((_) => _fitAllUniversities());
  }

  void _fitAllUniversities() {
    if (!mounted) return;
    final points = kKazakhstanMapUniversities
        .map((u) => LatLng(u.location.lat, u.location.lng))
        .toList();
    if (points.isEmpty) return;
    try {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.all(32),
        ),
      );
    } catch (_) {
      // Controller not ready yet — fall back to default centre
      _mapController.move(_kazakhstanCenter, _kazakhstanZoom);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _goToMyLocation() {
    final pos = ref.read(deviceLocationProvider).valueOrNull;
    if (pos != null) {
      _mapController.move(pos, 13);
    } else {
      // Fallback: show all universities
      _fitAllUniversities();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(deviceLocationProvider);
    final universitiesAsync = ref.watch(nearbyUniversitiesProvider);

    final myPosition = locationAsync.valueOrNull;
    final universities = universitiesAsync.valueOrNull ?? [];
    final filtered = _query.isEmpty
        ? universities
        : universities.where((u) => u.name.toLowerCase().contains(_query)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Search universities…',
              leading: const Icon(Icons.search),
              trailing: [
                if (_query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
              ],
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // ── Map (always visible — no GPS gate) ─────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _kazakhstanCenter,
              initialZoom: _kazakhstanZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.unirate.app',
              ),
              // "My location" marker — only when GPS is available
              if (myPosition != null)
                MarkerLayer(markers: [
                  Marker(
                    point: myPosition,
                    width: 32,
                    height: 32,
                    child: const Icon(
                      Icons.my_location,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ),
                ]),
              // University markers
              MarkerLayer(
                markers: filtered.map((u) {
                  final pt = LatLng(u.location.lat, u.location.lng);
                  return Marker(
                    point: pt,
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showUniversitySheet(context, u),
                      child: const Icon(
                        Icons.school,
                        color: AppColors.accent,
                        size: 28,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ── Search dropdown ─────────────────────────────────────────
          if (_query.isNotEmpty && filtered.isNotEmpty)
            Positioned(
              top: 0,
              left: 16,
              right: 16,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final u = filtered[i];
                      return ListTile(
                        leading: const Icon(Icons.school_outlined),
                        title: Text(u.name, style: const TextStyle(fontSize: 13)),
                        onTap: () {
                          _mapController.move(
                            LatLng(u.location.lat, u.location.lng),
                            12,
                          );
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

          // ── "No results" hint ───────────────────────────────────────
          if (_query.isNotEmpty && filtered.isEmpty)
            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: const ListTile(
                  leading: Icon(Icons.search_off),
                  title: Text('No universities match your search'),
                ),
              ),
            ),

          // ── Geolocate FAB ───────────────────────────────────────────
          Positioned(
            bottom: 24,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'map_locate_fab',
              tooltip: myPosition != null
                  ? 'Go to my location'
                  : 'Show Kazakhstan overview',
              onPressed: _goToMyLocation,
              child: Icon(
                myPosition != null ? Icons.my_location : Icons.map_outlined,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUniversitySheet(BuildContext context, NearbyUniversityEntity uni) {
    // Reverse-lookup the city name from our constants for display.
    final city = kKazakhstanUniversitiesRaw
        .firstWhere(
          (r) => r.name == uni.name,
          orElse: () => (name: uni.name, city: ''),
        )
        .city;

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.school, color: AppColors.accent, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    uni.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  city.isNotEmpty ? '$city, ${uni.country ?? 'Kazakhstan'}' : (uni.country ?? 'Kazakhstan'),
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
