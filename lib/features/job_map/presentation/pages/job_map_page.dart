import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre/maplibre.dart';

import '../../../jobs/presentation/widgets/job_summary_card.dart';
import '../../../location/presentation/providers/search_location_provider.dart';
import '../../domain/job_map_models.dart';
import '../providers/job_map_provider.dart';
import '../state/job_map_state.dart';
import '../widgets/job_map_marker.dart';

class JobMapPage extends ConsumerStatefulWidget {
  const JobMapPage({super.key});

  @override
  ConsumerState<JobMapPage> createState() => _JobMapPageState();
}

class _JobMapPageState extends ConsumerState<JobMapPage> {
  static const _hanoi = Geographic(lon: 105.8542, lat: 21.0285);
  static const _maxClusterMarkers = 40;
  static const _maxJobMarkers = 24;
  static const _defaultGoongStyle =
      'https://tiles.goong.io/assets/goong_map_web.json?api_key={key}';

  final TextEditingController searchController = TextEditingController();
  MapController? mapController;
  Geographic? currentLocation;
  bool mapReady = false;
  bool _isCameraMoving = false;
  bool goongConfigLoading = true;
  String? goongConfigError;
  String goongKey = '';
  String goongStyleTemplate = _defaultGoongStyle;

  String get _goongStyleUrl => goongStyleTemplate.replaceAll(
    '{key}',
    Uri.encodeQueryComponent(goongKey),
  );

  @override
  void initState() {
    super.initState();
    _loadGoongConfig();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLocation());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobMapControllerProvider);
    final notifier = ref.read(jobMapControllerProvider.notifier);
    ref.listen(jobMapControllerProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          RepaintBoundary(child: _map(state, notifier)),
          _topSearch(notifier),
          if (state.needsAreaSearch)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 78,
              left: 0,
              right: 0,
              child: Center(
                child: FilledButton.icon(
                  onPressed: notifier.load,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Tìm trong khu vực này'),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.sizeOf(context).height * .27 + 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _radiusButton(state, notifier),
                const SizedBox(width: 8),
                Material(
                  color: const Color(0xFF6155F5),
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: const Color(0x336155F5),
                  child: InkWell(
                    onTap: _moveToCurrentLocation,
                    customBorder: const CircleBorder(),
                    child: const SizedBox.square(
                      dimension: 42,
                      child: Icon(
                        Icons.gps_fixed_rounded,
                        size: 23,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _jobsSheet(state, notifier),
          if (state.status == JobMapStatus.loading)
            const Positioned(
              top: 112,
              right: 18,
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _map(JobMapState state, JobMapController notifier) {
    if (goongConfigLoading) {
      return const ColoredBox(
        color: Color(0xFFF5F3FA),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (goongKey.isEmpty || goongConfigError != null) {
      return ColoredBox(
        color: Color(0xFFF5F3FA),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              goongConfigError ?? 'Chưa cấu hình GOONG_MAPTILES_KEY.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return MapLibreMap(
      options: MapOptions(
        initStyle: _goongStyleUrl,
        initCenter: _hanoi,
        initZoom: 14,
        minZoom: 5,
        maxZoom: 19,
        androidTextureMode: false,
        androidMode: AndroidPlatformViewMode.hc,
        androidForegroundLoadColor: const Color(0xFFF5F3FA),
      ),
      onMapCreated: (controller) => mapController = controller,
      onStyleLoaded: (_) {
        mapReady = true;
        final location = currentLocation;
        if (location == null) {
          _reportViewport(notifier, initial: true);
        } else {
          _fitRadius(state.radiusKm).then((_) {
            if (!mounted) return;
            _reportViewport(notifier, initial: true);
          });
        }
      },
      onEvent: (event) {
        if (event is MapEventStartMoveCamera || event is MapEventMoveCamera) {
          _setCameraMoving(true);
        } else if (event is MapEventCameraIdle) {
          _setCameraMoving(false);
          _reportViewport(notifier);
        } else if (event is MapEventClick) {
          _handleMapTap(event, state);
        }
      },
      layers: _nativeLayers(state),
      children: [
        if (!_isCameraMoving) _markerLayer(state),
        const Align(
          alignment: Alignment.topRight,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(top: 82, right: 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xCCFFFFFF),
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                  child: Text('© Goong', style: TextStyle(fontSize: 9)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Layer> _nativeLayers(JobMapState state) => [
    if (currentLocation case final location?) ...[
      PolygonLayer(
        polygons: [
          Feature(
            geometry: Polygon.from([_radiusRing(location, state.radiusKm)]),
          ),
        ],
        color: const Color(0x146155F5),
        outlineColor: const Color(0x996155F5),
      ),
      PolylineLayer(
        polylines: [
          Feature(
            geometry: LineString.from(_radiusRing(location, state.radiusKm)),
          ),
        ],
        color: const Color(0xCC6155F5),
        width: 2,
      ),
    ],
    // Keep the user's location above job points when coordinates overlap.
    if (currentLocation case final location?)
      CircleLayer(
        points: [Feature(geometry: Point(location))],
        radius: 8,
        color: const Color(0xFF1597F4),
        strokeWidth: 3,
        strokeColor: Colors.white,
      ),
  ];

  void _setCameraMoving(bool value) {
    if (!mounted || _isCameraMoving == value) return;
    setState(() => _isCameraMoving = value);
  }

  Widget _markerLayer(JobMapState state) {
    final jobsById = {for (final job in state.jobs) job.id: job};
    final points = [...state.points]
      ..sort(
        (a, b) => (a.distanceKm ?? double.infinity).compareTo(
          b.distanceKm ?? double.infinity,
        ),
      );

    return WidgetLayer(
      allowInteraction: true,
      markers: [
        for (final cluster in state.clusters.take(_maxClusterMarkers))
          Marker(
            point: Geographic(lon: cluster.longitude, lat: cluster.latitude),
            size: const Size.square(38),
            child: RepaintBoundary(
              child: JobMapClusterMarker(
                count: cluster.count,
                onTap: () => _openCluster(cluster),
              ),
            ),
          ),
        for (final point in points.take(_maxJobMarkers))
          Marker(
            point: Geographic(lon: point.longitude, lat: point.latitude),
            size: const Size(142, 62),
            alignment: Alignment.bottomCenter,
            child: RepaintBoundary(
              child: JobMapMarkerBubble(
                point: point,
                job: jobsById[point.id],
                onTap: () => context.push('/jobs/${point.id}'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _topSearch(JobMapController notifier) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            shadowColor: const Color(0x26000000),
            child: IconButton(
              onPressed: context.pop,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.chevron_left_rounded, size: 30),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Material(
              elevation: 2,
              shadowColor: const Color(0x26000000),
              borderRadius: BorderRadius.circular(30),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 48,
                child: TextField(
                  controller: searchController,
                  onChanged: notifier.keywordChanged,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Tìm việc theo vị trí',
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Color(0x801A1A1A),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 23,
                      color: Color(0x991A1A1A),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 48,
                    ),
                    contentPadding: const EdgeInsets.only(right: 18),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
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

  Widget _radiusButton(JobMapState state, JobMapController notifier) =>
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showRadiusSheet(state.radiusKm, notifier),
          borderRadius: BorderRadius.circular(21),
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF6155F5),
              borderRadius: BorderRadius.circular(21),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x336155F5),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Phạm vi: ${state.radiusKm}km',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 7),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> _showRadiusSheet(
    int selectedRadius,
    JobMapController notifier,
  ) async {
    final result = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAFAFC),
      barrierColor: const Color(0x52000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _RadiusSelectionSheet(
        selectedRadius: selectedRadius,
        onClose: () => Navigator.of(sheetContext).pop(),
        onSelected: (radius) => Navigator.of(sheetContext).pop(radius),
      ),
    );
    if (result != null && mounted) {
      await _fitRadius(result);
      await notifier.radiusChanged(result);
    }
  }

  List<Geographic> _radiusRing(Geographic center, int radiusKm) {
    const earthRadiusKm = 6371.0088;
    const segmentCount = 72;
    final angularDistance = radiusKm / earthRadiusKm;
    final centerLatitude = center.lat * math.pi / 180;
    final centerLongitude = center.lon * math.pi / 180;
    final coordinates = <Geographic>[];

    for (var index = 0; index <= segmentCount; index++) {
      final bearing = 2 * math.pi * index / segmentCount;
      final latitude = math.asin(
        math.sin(centerLatitude) * math.cos(angularDistance) +
            math.cos(centerLatitude) *
                math.sin(angularDistance) *
                math.cos(bearing),
      );
      final longitude =
          centerLongitude +
          math.atan2(
            math.sin(bearing) *
                math.sin(angularDistance) *
                math.cos(centerLatitude),
            math.cos(angularDistance) -
                math.sin(centerLatitude) * math.sin(latitude),
          );
      coordinates.add(
        Geographic(
          lon: longitude * 180 / math.pi,
          lat: latitude * 180 / math.pi,
        ),
      );
    }
    return coordinates;
  }

  Future<void> _fitRadius(int radiusKm) async {
    final center = currentLocation;
    final controller = mapController;
    if (center == null || controller == null) return;
    final latitudeDelta = radiusKm / 111.32;
    final longitudeScale = math.cos(center.lat * math.pi / 180).abs();
    final longitudeDelta = radiusKm / (111.32 * longitudeScale);
    await controller.fitBounds(
      bounds: LngLatBounds(
        longitudeWest: center.lon - longitudeDelta,
        longitudeEast: center.lon + longitudeDelta,
        latitudeSouth: center.lat - latitudeDelta,
        latitudeNorth: center.lat + latitudeDelta,
      ),
      padding: const EdgeInsets.fromLTRB(36, 130, 36, 210),
      nativeDuration: const Duration(milliseconds: 450),
    );
  }

  Widget _jobsSheet(JobMapState state, JobMapController notifier) =>
      DraggableScrollableSheet(
        initialChildSize: .27,
        minChildSize: .22,
        maxChildSize: .68,
        snap: true,
        snapSizes: const [.27, .68],
        builder: (context, controller) => DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFFF9F9FC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 12)],
          ),
          child: CustomScrollView(
            controller: controller,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0x241A1A1A),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${state.total} việc làm gần bạn',
                          style: const TextStyle(
                            color: Color(0xFF6155F5),
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.jobs.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('Chưa có việc làm trong khu vực này.'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 30),
                  sliver: SliverList.separated(
                    itemCount: state.jobs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final job = state.jobs[index];
                      return RepaintBoundary(
                        child: JobSummaryCard(
                          job: job,
                          saving: state.savingIds.contains(job.id),
                          onTap: () => context.push('/jobs/${job.id}'),
                          onSaveTap: () => notifier.toggleSaved(job.id),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );

  void _reportViewport(JobMapController notifier, {bool initial = false}) {
    final controller = mapController;
    if (!mapReady || controller == null) return;
    final camera = controller.getCamera();
    final bounds = controller.getVisibleRegion();
    notifier.viewportChanged(
      MapViewport(
        minLatitude: bounds.latitudeSouth,
        minLongitude: bounds.longitudeWest,
        maxLatitude: bounds.latitudeNorth,
        maxLongitude: bounds.longitudeEast,
        zoom: camera.zoom,
      ),
      initial: initial,
    );
  }

  Future<void> _loadLocation() async {
    final location = await ref
        .read(locationRepositoryProvider)
        .getCurrentLocation();
    if (!mounted || !location.hasCoordinates) return;
    final point = Geographic(lon: location.longitude!, lat: location.latitude!);
    setState(() => currentLocation = point);
    ref
        .read(jobMapControllerProvider.notifier)
        .currentLocationChanged(point.lat, point.lon);
    if (mapReady) {
      final mapState = ref.read(jobMapControllerProvider);
      await _fitRadius(mapState.radiusKm);
      final notifier = ref.read(jobMapControllerProvider.notifier);
      _reportViewport(notifier);
      await notifier.load();
    }
  }

  Future<void> _loadGoongConfig() async {
    try {
      final source = await rootBundle.loadString('config/goong.local.json');
      final json = jsonDecode(source) as Map<String, dynamic>;
      final key = (json['GOONG_MAPTILES_KEY'] as String?)?.trim() ?? '';
      final style = (json['GOONG_STANDARD_STYLE_URL'] as String?)?.trim() ?? '';
      if (!mounted) return;
      setState(() {
        goongKey = key;
        goongStyleTemplate = style.isEmpty ? _defaultGoongStyle : style;
        goongConfigLoading = false;
        goongConfigError = key.isEmpty
            ? 'GOONG_MAPTILES_KEY trong config/goong.local.json đang để trống.'
            : null;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        goongConfigLoading = false;
        goongConfigError =
            'Không đọc được config/goong.local.json. Hãy kiểm tra lại file cấu hình Goong.';
      });
    }
  }

  void _moveToCurrentLocation() {
    final location = currentLocation;
    if (location == null) return;
    final radius = ref.read(jobMapControllerProvider).radiusKm;
    _fitRadius(radius).ignore();
  }

  void _handleMapTap(MapEventClick event, JobMapState state) {
    final controller = mapController;
    if (controller == null) return;

    JobMapPoint? nearestPoint;
    var nearestPointDistance = double.infinity;
    for (final point in state.points) {
      final screen = controller.toScreenLocation(
        Geographic(lon: point.longitude, lat: point.latitude),
      );
      final distance = (screen - event.screenPoint).distance;
      if (distance < nearestPointDistance) {
        nearestPointDistance = distance;
        nearestPoint = point;
      }
    }
    if (nearestPoint != null && nearestPointDistance <= 24) {
      context.push('/jobs/${nearestPoint.id}');
      return;
    }

    JobMapCluster? nearestCluster;
    var nearestClusterDistance = double.infinity;
    for (final cluster in state.clusters) {
      final screen = controller.toScreenLocation(
        Geographic(lon: cluster.longitude, lat: cluster.latitude),
      );
      final distance = (screen - event.screenPoint).distance;
      if (distance < nearestClusterDistance) {
        nearestClusterDistance = distance;
        nearestCluster = cluster;
      }
    }
    if (nearestCluster != null && nearestClusterDistance <= 32) {
      _openCluster(nearestCluster);
    }
  }

  void _openCluster(JobMapCluster cluster) {
    final controller = mapController;
    if (controller == null) return;
    if (cluster.minLatitude == cluster.maxLatitude &&
        cluster.minLongitude == cluster.maxLongitude) {
      controller.animateCamera(
        center: Geographic(lon: cluster.longitude, lat: cluster.latitude),
        zoom: 17,
        nativeDuration: const Duration(milliseconds: 400),
      );
      return;
    }
    controller.fitBounds(
      bounds: LngLatBounds(
        longitudeWest: cluster.minLongitude,
        longitudeEast: cluster.maxLongitude,
        latitudeSouth: cluster.minLatitude,
        latitudeNorth: cluster.maxLatitude,
      ),
      padding: const EdgeInsets.all(70),
      nativeDuration: const Duration(milliseconds: 400),
    );
  }
}

class _RadiusSelectionSheet extends StatelessWidget {
  const _RadiusSelectionSheet({
    required this.selectedRadius,
    required this.onClose,
    required this.onSelected,
  });

  static const _radii = JobMapQuery.supportedRadiusKm;

  final int selectedRadius;
  final VoidCallback onClose;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 152,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(9, 8, 19, 0),
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Phạm vi tối đa từ vị trí của bạn',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded, size: 27),
                  color: const Color(0xCC1A1A1A),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              itemCount: _radii.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                thickness: 1,
                color: Color(0x141A1A1A),
              ),
              itemBuilder: (context, index) {
                final radius = _radii[index];
                final selected = radius == selectedRadius;
                return InkWell(
                  onTap: () => onSelected(radius),
                  child: SizedBox(
                    height: 42,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$radius km',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xE61A1A1A),
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_rounded,
                            size: 21,
                            color: Color(0xFF6155F5),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
