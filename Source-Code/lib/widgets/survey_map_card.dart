import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/survey_point.dart';

class SurveyMapCard extends StatelessWidget {
  const SurveyMapCard({super.key, required this.points});

  final List<SurveyPoint> points;

  LatLng get _center {
    if (points.isEmpty) {
      return const LatLng(11.016845, 76.955832);
    }
    final avgLat = points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
    final avgLng = points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length;
    return LatLng(avgLat, avgLng);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 220,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: _center,
            initialZoom: points.isEmpty ? 13 : 16,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.surveyorsight.app',
            ),
            MarkerLayer(
              markers: points
                  .map(
                    (pt) => Marker(
                      point: LatLng(pt.latitude, pt.longitude),
                      width: 40,
                      height: 40,
                      child: Tooltip(
                        message: pt.label,
                        child: Icon(Icons.location_pin, color: colors.primary, size: 36),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
