import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../services/job_service.dart';
import '../services/labour_service.dart';

/// Interactive Map Card embedded on the Farmer Dashboard.
///
/// If [jobId] is supplied, matches available workers to the job's location and category.
/// If [jobId] is null, falls back to querying available workers around [centerPoint] (defaulting to Nashik).
class NearbyWorkersMapCard extends StatefulWidget {
  final VoidCallback onViewOnMap;
  final String? jobId;
  final String? jobTitle;
  final LatLng? centerPoint;

  const NearbyWorkersMapCard({
    super.key,
    required this.onViewOnMap,
    this.jobId,
    this.jobTitle,
    this.centerPoint,
  });

  @override
  State<NearbyWorkersMapCard> createState() => _NearbyWorkersMapCardState();
}

class _NearbyWorkersMapCardState extends State<NearbyWorkersMapCard> {
  final JobService _jobService = JobService();
  final LabourService _labourService = LabourService();

  List<dynamic> _workers = [];
  bool _isLoading = true;
  bool _isRequesting = false;
  LatLng _center = LocationService.defaultLocation;

  static const List<int> _radii = [10, 20, 30, 50];

  @override
  void initState() {
    super.initState();
    if (widget.centerPoint != null &&
        LocationService.isValidCoordinate(
            widget.centerPoint!.latitude, widget.centerPoint!.longitude)) {
      _center = widget.centerPoint!;
    }
    _loadWorkers();
  }

  @override
  void didUpdateWidget(covariant NearbyWorkersMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jobId != widget.jobId ||
        oldWidget.centerPoint != widget.centerPoint) {
      if (widget.centerPoint != null) {
        _center = widget.centerPoint!;
      }
      _loadWorkers();
    }
  }

  Future<void> _loadWorkers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    List<dynamic> loaded = [];

    // 1. Try fetching by jobId if provided
    if (widget.jobId != null && widget.jobId!.isNotEmpty) {
      for (final radius in _radii) {
        try {
          final response = await _jobService.getNearbyWorkers(
            widget.jobId!,
            radius: radius,
          );
          if (response.data is Map &&
              response.data['success'] == true &&
              (response.data['data'] ?? []).isNotEmpty) {
            loaded = List<dynamic>.from(response.data['data']);
            break;
          }
        } catch (_) {}
      }
    }

    // 2. If no workers from job match, fall back to general nearby-labour
    if (loaded.isEmpty) {
      for (final radius in _radii) {
        try {
          final response = await _labourService.getNearbyLabour(
            lat: _center.latitude,
            lng: _center.longitude,
            radius: radius,
          );
          if (response.data is Map &&
              response.data['success'] == true &&
              (response.data['data'] ?? []).isNotEmpty) {
            loaded = List<dynamic>.from(response.data['data']);
            break;
          }
        } catch (_) {}
      }
    }

    if (!mounted) return;
    setState(() {
      _workers = loaded;
      _isLoading = false;
    });
  }

  void _showWorkerDetails(dynamic worker) {
    final name = worker['full_name'] ?? worker['name'] ?? 'Worker';
    final distance = (worker['distance'] as num?)?.toDouble();
    final rating = (worker['rating'] as num?)?.toDouble() ?? 5.0;
    final score = (worker['score'] as num?)?.toInt();
    final skills = worker['skills']?.toString() ?? 'General Labour';
    final wage = (worker['daily_wage'] as num?)?.toInt();
    final reasons = worker['reasons'] is List
        ? List<String>.from(worker['reasons'])
        : <String>[];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Name & Rating
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1B4D3E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTextStyles.heading3.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: Color(0xFFE69A27), size: 16),
                              const SizedBox(width: 3),
                              Text(
                                rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (distance != null) ...[
                                const SizedBox(width: 8),
                                const Text('•',
                                    style: TextStyle(color: Color(0xFF94A3B8))),
                                const SizedBox(width: 8),
                                Text(
                                  '${distance.toStringAsFixed(1)} km away',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (score != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Text(
                          '$score% Match',
                          style: const TextStyle(
                            color: Color(0xFF047857),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // Skills & Wage
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Skills: $skills',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    if (wage != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '₹$wage/day',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                if (reasons.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: reasons.map((r) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          r,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 18),

                // Request Worker Button
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B4D3E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _isRequesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.person_add_rounded, size: 18),
                    label: Text(
                      _isRequesting ? 'Sending Request...' : 'Request Worker',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: _isRequesting
                        ? null
                        : () async {
                            final workerId = worker['id']?.toString();
                            if (workerId == null) return;
                            setSheetState(() => _isRequesting = true);
                            await _requestWorker(workerId);
                            if (ctx.mounted) {
                              setSheetState(() => _isRequesting = false);
                              Navigator.pop(ctx);
                            }
                          },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _requestWorker(String labourerId) async {
    if (widget.jobId == null || widget.jobId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or post a job first to request a worker.'),
        ),
      );
      return;
    }
    try {
      final response =
          await _jobService.requestWorker(widget.jobId!, labourerId);
      final msg = response.data['message']?.toString() ?? 'Request sent';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to request worker. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.near_me_rounded,
                  size: 19,
                  color: Color(0xFF1B4D3E),
                ),
                const SizedBox(width: 6),
                Text(
                  'Nearby Workers Map',
                  style: AppTextStyles.heading3.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: widget.onViewOnMap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B4D3E).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fullscreen_rounded,
                        size: 15, color: Color(0xFF1B4D3E)),
                    const SizedBox(width: 4),
                    Text(
                      'Full Map',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xFF1B4D3E),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 185,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1B4D3E),
                          strokeWidth: 2.5,
                        ),
                      )
                    : FlutterMap(
                        options: MapOptions(
                          initialCenter: _center,
                          initialZoom: 12.0,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.pinchZoom |
                                InteractiveFlag.drag,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.krishiment.farmer',
                          ),
                          MarkerLayer(
                            markers: [
                              // Farm / Job Location Pin
                              Marker(
                                point: _center,
                                width: 38,
                                height: 38,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1B4D3E),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 2.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.agriculture_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),

                              // Nearby Worker Markers
                              ..._workers.where((worker) {
                                final lat = (worker['latitude'] as num?)?.toDouble();
                                final lng = (worker['longitude'] as num?)?.toDouble();
                                return LocationService.isValidCoordinate(lat, lng);
                              }).map<Marker>((worker) {
                                final lat = (worker['latitude'] as num).toDouble();
                                final lng = (worker['longitude'] as num).toDouble();
                                return Marker(
                                  point: LatLng(lat, lng),
                                  width: 40,
                                  height: 40,
                                  child: GestureDetector(
                                    onTap: () => _showWorkerDetails(worker),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF236B54),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 2.2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.25),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.person_rounded,
                                        color: Colors.white,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),

                // Bottom banner overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 46,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black87],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isLoading
                                  ? 'Finding nearby workers...'
                                  : '${_workers.length} Available workers',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: widget.onViewOnMap,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore Map',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  color: Colors.white, size: 11),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
