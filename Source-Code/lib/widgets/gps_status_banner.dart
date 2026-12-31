import 'package:material_ui/material_ui.dart';

import '../services/location_service.dart';

class GpsStatusBanner extends StatefulWidget {
  const GpsStatusBanner({super.key});

  @override
  State<GpsStatusBanner> createState() => _GpsStatusBannerState();
}

class _GpsStatusBannerState extends State<GpsStatusBanner> {
  GpsStatus? _status;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _checkGps();
  }

  Future<void> _checkGps() async {
    setState(() => _checking = true);
    final status = await LocationService.checkAndRequestStatus();
    if (mounted) {
      setState(() {
        _status = status;
        _checking = false;
      });
    }
  }

  Future<void> _handleAction() async {
    if (_status == GpsStatus.serviceDisabled) {
      await LocationService.openLocationSettings();
    } else if (_status == GpsStatus.permissionDeniedForever) {
      await LocationService.openAppSettings();
    } else {
      await _checkGps();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = _status;

    final (IconData icon, String label, Color color, String? actionLabel) = switch (status) {
      GpsStatus.ready => (Icons.gps_fixed, 'GPS Ready', colors.primary, null),
      GpsStatus.serviceDisabled => (Icons.gps_off, 'GPS Disabled', colors.error, 'Enable'),
      GpsStatus.permissionDenied => (Icons.location_disabled, 'Permission Needed', colors.tertiary, 'Grant'),
      GpsStatus.permissionDeniedForever => (Icons.lock_outline, 'Permission Blocked', colors.error, 'Settings'),
      null => (Icons.gps_not_fixed, 'Checking GPS...', colors.onSurfaceVariant, null),
    };

    return Card(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
              ),
            ),
            if (_checking)
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            else if (actionLabel != null)
              TextButton(onPressed: _handleAction, child: Text(actionLabel))
            else
              IconButton(
                tooltip: 'Refresh GPS status',
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: _checkGps,
              ),
          ],
        ),
      ),
    );
  }
}
