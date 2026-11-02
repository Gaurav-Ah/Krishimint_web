import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/services/location_service.dart';
import '../../core/theme/app_colors.dart';
import '../dashboard/services/job_service.dart';
import '../dashboard/services/labour_service.dart';

/// Full-screen interactive Worker Map screen for Farmers.
///
/// Features:
/// - Real GPS / Job-centered navigation
/// - Live backend-backed worker markers and ranking
/// - Smooth camera moves and boundary auto-fitting
/// - Multi-radius filtering (5, 10, 20, 30, 50 km) with visual circle overlay
/// - Selected worker highlight and interactive detail card
/// - Direct "Request Worker" action with feedback
/// - OSM attribution and graceful empty/error states
class WorkerMapScreen extends StatefulWidget {
  final String? jobId;
  final String? jobTitle;
  final LatLng? initialCenter;

  const WorkerMapScreen({
    super.key,
    this.jobId,
    this.jobTitle,
    this.initialCenter,
  });

  @override
  State<WorkerMapScreen> createState() => _WorkerMapScreenState();
}

class _WorkerMapScreenState extends State<WorkerMapScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final JobService _jobService = JobService();
  final LabourService _labourService = LabourService();
  final LocationService _locationService = LocationService();

  // Search state
  int _activeRadius = 10;
  static const List<int> _radii = [5, 10, 20, 30, 50];

  LatLng _centerPosition = LocationService.defaultLocation;
  bool _isLoading = true;
  bool _isRequesting = false;
  String? _errorMessage;
  List<dynamic> _workers = [];
  dynamic _selectedWorker;

  // Debouncing / race-condition protection
  int _searchSequence = 0;

  // Animation controller for animated map moves
  AnimationController? _animController;

  @override
  void initState() {
    super.initState();
    if (widget.initialCenter != null &&
        LocationService.isValidCoordinate(
            widget.initialCenter!.latitude, widget.initialCenter!.longitude)) {
      _centerPosition = widget.initialCenter!;
    }
    _initLocationAndFetch();
  }

  @override
  void dispose() {
    _animController?.dispose();
    super.dispose();
  }

  Future<void> _initLocationAndFetch() async {
    // If no initialCenter was passed, try getting current GPS
    if (widget.initialCenter == null) {
      final loc = await _locationService.getCurrentPosition(
        timeout: const Duration(seconds: 4),
      );
      if (loc.isSuccess && loc.position != null) {
        if (mounted) {
          setState(() {
            _centerPosition = loc.position!;
          });
        }
      }
    }
    await _fetchWorkers();
  }

  Future<void> _fetchWorkers() async {
    final currentSeq = ++_searchSequence;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<dynamic> loaded = [];

      // 1. If jobId is available, use match-job endpoint
      if (widget.jobId != null && widget.jobId!.isNotEmpty) {
        final res = await _jobService.getNearbyWorkers(
          widget.jobId!,
          radius: _activeRadius,
        );
        if (res.data is Map && res.data['success'] == true) {
          loaded = List<dynamic>.from(res.data['data'] ?? []);
        } else {
          final msg = res.data?['message']?.toString();
          if (msg != null && msg.contains('Job location not set')) {
            // Fall back to general nearby-labour endpoint
            loaded = await _fetchGeneralNearbyLabour();
          }
        }
      } else {
        // 2. Otherwise use general nearby-labour endpoint
        loaded = await _fetchGeneralNearbyLabour();
      }

      if (currentSeq != _searchSequence || !mounted) return;

      setState(() {
        _workers = loaded;
        _isLoading = false;
        // Keep selected worker if still in results, otherwise null
        if (_selectedWorker != null) {
          final stillPresent = _workers.firstWhere(
            (w) => w['id']?.toString() == _selectedWorker['id']?.toString(),
            orElse: () => null,
          );
          _selectedWorker = stillPresent;
        }
      });

      // Fit bounds if workers found
      if (_workers.isNotEmpty) {
        _fitBoundsToResults();
      }
    } catch (e) {
      if (currentSeq != _searchSequence || !mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to fetch nearby workers. Check connection.';
      });
    }
  }

  Future<List<dynamic>> _fetchGeneralNearbyLabour() async {
    try {
      final res = await _labourService.getNearbyLabour(
        lat: _centerPosition.latitude,
        lng: _centerPosition.longitude,
        radius: _activeRadius,
      );
      if (res.data is Map && res.data['success'] == true) {
        return List<dynamic>.from(res.data['data'] ?? []);
      }
    } catch (_) {}
    return [];
  }

  void _fitBoundsToResults() {
    final validPoints = <LatLng>[_centerPosition];
    for (final w in _workers) {
      final lat = (w['latitude'] as num?)?.toDouble();
      final lng = (w['longitude'] as num?)?.toDouble();
      if (LocationService.isValidCoordinate(lat, lng)) {
        validPoints.add(LatLng(lat!, lng!));
      }
    }

    if (validPoints.length == 1) {
      _animatedMapMove(_centerPosition, 13.5);
      return;
    }

    final bounds = LatLngBounds.fromPoints(validPoints);
    final center = bounds.center;

    // Adjust zoom smoothly
    _animatedMapMove(center, 12.0);
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    _animController?.dispose();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    final latTween = Tween<double>(
      begin: _mapController.camera.center.latitude,
      end: destLocation.latitude,
    );
    final lngTween = Tween<double>(
      begin: _mapController.camera.center.longitude,
      end: destLocation.longitude,
    );
    final zoomTween = Tween<double>(
      begin: _mapController.camera.zoom,
      end: destZoom,
    );

    final animation = CurvedAnimation(
      parent: _animController!,
      curve: Curves.easeOutCubic,
    );

    _animController!.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });

    _animController!.forward();
  }

  Future<void> _requestCurrentWorker(dynamic worker) async {
    final labourId = worker['id']?.toString();
    if (labourId == null) return;

    if (widget.jobId == null || widget.jobId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or post a job to request this worker.'),
        ),
      );
      return;
    }

    setState(() => _isRequesting = true);
    try {
      final res = await _jobService.requestWorker(widget.jobId!, labourId);
      final msg = res.data?['message']?.toString() ?? 'Worker request sent successfully!';
      if (!mounted) return;
      setState(() => _isRequesting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRequesting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to send worker request. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: Stack(
        children: [
          // 1. The Map View
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _centerPosition,
              initialZoom: 12.5,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
              onTap: (_, p) {
                if (_selectedWorker != null) {
                  setState(() => _selectedWorker = null);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.krishiment.farmer',
              ),

              // Search radius circle overlay
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _centerPosition,
                    radius: _activeRadius * 1000.0, // meters
                    useRadiusInMeter: true,
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderColor: AppColors.primary.withValues(alpha: 0.45),
                    borderStrokeWidth: 1.8,
                  ),
                ],
              ),

              // Markers layer (Job/Center pin + Worker pins)
              MarkerLayer(
                markers: [
                  // Center / Farm Job Pin
                  Marker(
                    point: _centerPosition,
                    width: 52,
                    height: 52,
                    child: Tooltip(
                      message: widget.jobTitle ?? 'Job Location / Farm Center',
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B4D3E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.agriculture_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),

                  // Workers Markers
                  ..._workers.where((w) {
                    final lat = (w['latitude'] as num?)?.toDouble();
                    final lng = (w['longitude'] as num?)?.toDouble();
                    return LocationService.isValidCoordinate(lat, lng);
                  }).map<Marker>((worker) {
                    final lat = (worker['latitude'] as num).toDouble();
                    final lng = (worker['longitude'] as num).toDouble();
                    final isSelected = _selectedWorker != null &&
                        _selectedWorker['id']?.toString() ==
                            worker['id']?.toString();

                    final score = (worker['score'] as num?)?.toInt();

                    return Marker(
                      point: LatLng(lat, lng),
                      width: isSelected ? 56 : 46,
                      height: isSelected ? 56 : 46,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedWorker = worker);
                          _animatedMapMove(LatLng(lat, lng), 14.0);
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE69A27) // Sunrise gold
                                    : const Color(0xFF236B54), // Emerald
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: isSelected ? 3.0 : 2.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isSelected ? 0.4 : 0.25,
                                    ),
                                    blurRadius: isSelected ? 10 : 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: isSelected ? 26 : 21,
                                ),
                              ),
                            ),
                            if (score != null)
                              Positioned(
                                top: -4,
                                right: -4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1B4D3E),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    '$score%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // 2. Top Navigation Bar & Radius Pills
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Bar Row
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Color(0xFF1B4D3E)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.jobTitle != null &&
                                        widget.jobTitle!.isNotEmpty
                                    ? widget.jobTitle!
                                    : 'Nearby Workers Map',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _isLoading
                                    ? 'Searching nearby...'
                                    : '${_workers.length} workers within $_activeRadius km',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Refresh button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Color(0xFF1B4D3E),
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded,
                                  color: Color(0xFF1B4D3E)),
                          onPressed: _isLoading ? null : _fetchWorkers,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Radius Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _radii.map((radius) {
                        final isSelected = _activeRadius == radius;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () {
                                    if (_activeRadius == radius) return;
                                    setState(() => _activeRadius = radius);
                                    _fetchWorkers();
                                  },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF1B4D3E)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF1B4D3E)
                                      : const Color(0xFFCBD5E1),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                        alpha: isSelected ? 0.15 : 0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '$radius km',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF334155),
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Floating Action Controls (GPS & Fit Bounds)
          Positioned(
            right: 16,
            bottom: _selectedWorker != null ? 240 : 40,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fit bounds button
                FloatingActionButton.small(
                  heroTag: 'fit_bounds_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1B4D3E),
                  elevation: 4,
                  onPressed: _fitBoundsToResults,
                  child: const Icon(Icons.zoom_out_map_rounded, size: 20),
                ),
                const SizedBox(height: 10),
                // My location GPS button
                FloatingActionButton.small(
                  heroTag: 'my_loc_btn',
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1B4D3E),
                  elevation: 4,
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final res = await _locationService.getCurrentPosition();
                    if (!mounted) return;
                    if (res.isSuccess && res.position != null) {
                      setState(() => _centerPosition = res.position!);
                      _animatedMapMove(_centerPosition, 13.5);
                      _fetchWorkers();
                    } else {
                      messenger.showSnackBar(
                        SnackBar(content: Text(res.displayMessage)),
                      );
                    }
                  },
                  child: const Icon(Icons.my_location_rounded, size: 20),
                ),
              ],
            ),
          ),

          // 4. Attribution Note (OpenStreetMap)
          Positioned(
            left: 10,
            bottom: _selectedWorker != null ? 220 : 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
              ),
            ),
          ),

          // 5. Selected Worker Detail Bottom Card
          if (_selectedWorker != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 16,
              child: _buildWorkerDetailCard(_selectedWorker),
            ),

          // 6. Error Banner
          if (_errorMessage != null)
            Positioned(
              top: 130,
              left: 16,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: Color(0xFFDC2626), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                            color: Color(0xFF991B1B), fontSize: 12.5),
                      ),
                    ),
                    TextButton(
                      onPressed: _fetchWorkers,
                      child: const Text('Retry',
                          style: TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),

          // 7. Empty State Banner
          if (!_isLoading && _workers.isEmpty && _errorMessage == null)
            Positioned(
              top: 130,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_off_rounded,
                        color: Color(0xFF64748B), size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'No workers found within $_activeRadius km',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Try expanding the search radius using the pills above.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWorkerDetailCard(dynamic worker) {
    final name = worker['full_name'] ?? worker['name'] ?? 'Worker';
    final distance = (worker['distance'] as num?)?.toDouble();
    final rating = (worker['rating'] as num?)?.toDouble() ?? 5.0;
    final dailyWage = (worker['daily_wage'] as num?)?.toDouble() ?? 500.0;
    final score = (worker['score'] as num?)?.toInt();
    final skills = worker['skills']?.toString() ?? 'General Labour';
    final reasons = worker['reasons'] is List
        ? List<String>.from(worker['reasons'])
        : <String>[];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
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
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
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
                            color: Color(0xFF334155),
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
                              fontWeight: FontWeight.w500,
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              IconButton(
                icon: const Icon(Icons.close_rounded,
                    size: 20, color: Color(0xFF94A3B8)),
                onPressed: () => setState(() => _selectedWorker = null),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Skills & Wage info
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '₹${dailyWage.toInt()}/day',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),

          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: reasons.take(3).map((r) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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

          const SizedBox(height: 14),

          // Primary Request Action
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B4D3E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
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
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(
                _isRequesting ? 'Sending Request...' : 'Request Worker',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              onPressed:
                  _isRequesting ? null : () => _requestCurrentWorker(worker),
            ),
          ),
        ],
      ),
    );
  }
}
