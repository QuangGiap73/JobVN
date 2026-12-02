import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../location/domain/search_location.dart';
import '../../../location/presentation/providers/search_location_provider.dart';
import '../../data/job_detail_remote_data_source.dart';
import '../../data/job_detail_repository_impl.dart';
import '../../domain/job_detail.dart';
import '../../domain/job_detail_repository.dart';

final jobDetailRepositoryProvider = Provider<JobDetailRepository>(
  (ref) => JobDetailRepositoryImpl(
    JobDetailRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final jobDetailProvider = FutureProvider.autoDispose.family<JobDetail, String>((
  ref,
  jobId,
) async {
  final location = switch (ref.watch(searchLocationProvider)) {
    AsyncData(:final value) when value.status == SearchLocationStatus.ready =>
      value,
    _ => null,
  };
  return ref
      .read(jobDetailRepositoryProvider)
      .getDetail(
        jobId,
        latitude: location?.latitude,
        longitude: location?.longitude,
      );
});
