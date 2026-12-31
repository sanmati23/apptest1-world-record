import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/survey_point.dart';

class SurveyMapCard extends StatelessWidget {
  const SurveyMapCard({
    super.key,
    required this.points,
    this.boundaryPoints = const [],
  });

  final List<SurveyPoint> points;
  final List<SurveyPoint> boundaryPoints;

  LatLng get _center {
    if (points.isEmpty) {
      return const LatLng(11.016845, 76.955832);
    }
    final avgLat = points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length;
    final avgLng = points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length;
    return LatLng(avgLat, avgLng);
  }

  void _showPointInfo(BuildContext context, SurveyPoint pt) {
    final elevText = pt.elevation != null ? '\nElevation: ${pt.elevation!.toStringAsFixed(1)} m' : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${pt.label}\n${pt.latitude.toStringAsFixed(6)}, ${pt.longitude.toStringAsFixed(6)}$elevText',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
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
            if (boundaryPoints.length >= 3)
              PolygonLayer(
                polygons: [
                  Polygon(
                    points: boundaryPoints.map((p) => LatLng(p.latitude, p.longitude)).toList(),
                    color: colors.primary.withValues(alpha: 0.22),
                    borderColor: colors.primary,
                    borderStrokeWidth: 3,
                  ),
                ],
              )
            else if (boundaryPoints.length == 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: boundaryPoints.map((p) => LatLng(p.latitude, p.longitude)).toList(),
                    color: colors.primary,
                    strokeWidth: 3,
                  ),
                ],
              ),
            MarkerLayer(
              markers: points
                  .map(
                    (pt) => Marker(
                      point: LatLng(pt.latitude, pt.longitude),
                      width: 110,
                      height: 58,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _showPointInfo(context, pt),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
                              ),
                              child: Text(
                                pt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Icon(Icons.location_pin, color: colors.primary, size: 32),
                          ],
                        ),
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
