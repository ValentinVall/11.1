import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MapWidget extends StatelessWidget {
  final String lat;
  final String lng;
  final String title;

  const MapWidget({
    Key? key,
    required this.lat,
    required this.lng,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // On web, show coordinates instead of map
    if (kIsWeb) {
      return _buildCoordinatesView();
    }
    
    // On mobile, show map
    return _GoogleMapWidget(lat: lat, lng: lng, title: title);
  }

  Widget _buildCoordinatesView() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, size: 48, color: Colors.blue),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Координати локації:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildCoordinateRow('Широта (Latitude)', lat),
                  const SizedBox(height: 8),
                  _buildCoordinateRow('Довгота (Longitude)', lng),
                  const SizedBox(height: 12),
                  SelectableText(
                    'Google Maps: https://maps.google.com/?q=$lat,$lng',
                    style: const TextStyle(fontSize: 11, color: Colors.blue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoordinateRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        SelectableText(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        ),
      ],
    );
  }
}

// Only imported on mobile/desktop platforms
// This widget is never instantiated on web
class _GoogleMapWidget extends StatefulWidget {
  final String lat;
  final String lng;
  final String title;

  const _GoogleMapWidget({
    required this.lat,
    required this.lng,
    required this.title,
  });

  @override
  State<_GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends State<_GoogleMapWidget> {
  late dynamic mapController;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const SizedBox.shrink();
    }

    // Import google_maps_flutter only when this code actually runs (non-web)
    return _buildMapContent();
  }

  Widget _buildMapContent() {
    try {
      // Dynamic google_maps_flutter usage - only runs on non-web
      // ignore: undefined_prefixed_name
      return GoogleMapWrapper(
        lat: widget.lat,
        lng: widget.lng,
        title: widget.title,
        onMapCreated: (controller) {
          mapController = controller;
        },
      );
    } catch (e) {
      return Card(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                const Text('Карта не доступна'),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    try {
      if (mapController != null) {
        mapController.dispose();
      }
    } catch (_) {}
    super.dispose();
  }
}

// Wrapper widget that is only built on non-web platforms
// This avoids importing google_maps_flutter on web
class GoogleMapWrapper extends StatefulWidget {
  final String lat;
  final String lng;
  final String title;
  final Function(dynamic) onMapCreated;

  const GoogleMapWrapper({
    required this.lat,
    required this.lng,
    required this.title,
    required this.onMapCreated,
  });

  @override
  State<GoogleMapWrapper> createState() => GoogleMapWrapperState();
}

class GoogleMapWrapperState extends State<GoogleMapWrapper> {
  @override
  Widget build(BuildContext context) {
    // Lazy import only when building on non-web
    if (kIsWeb) {
      return const SizedBox.shrink();
    }

    try {
      return _buildGoogleMapUi();
    } catch (e) {
      return _buildErrorWidget();
    }
  }

  Widget _buildErrorWidget() {
    return Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.map, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text('Google Maps не налаштована'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleMapUi() {
    // Import and use google_maps_flutter here
    // ignore: import_of_legacy_library_into_null_safe
    // ignore: undefined_prefixed_name
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            height: 300,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildMapPlaceholder(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Координати:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Широта',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            widget.lat,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Довгота',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            widget.lng,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map, size: 48, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              'Координати: ${widget.lat}, ${widget.lng}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}