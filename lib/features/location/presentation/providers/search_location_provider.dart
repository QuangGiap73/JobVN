import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/location_repository_impl.dart';
import '../../domain/location_repository.dart';
import '../../domain/search_location.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (_) => const LocationRepositoryImpl(),
);

final searchLocationProvider = FutureProvider.autoDispose<SearchLocation>((
  ref,
) {
  final cache = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), cache.close);
  ref.onDispose(timer.cancel);
  return ref.watch(locationRepositoryProvider).getCurrentLocation();
});
