import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/application_detail_remote_data_source.dart';
import '../../data/application_detail_repository_impl.dart';
import '../../domain/application_detail.dart';
import '../../domain/application_detail_repository.dart';

final applicationDetailRepositoryProvider =
    Provider<ApplicationDetailRepository>(
      (ref) => ApplicationDetailRepositoryImpl(
        ApplicationDetailRemoteDataSource(ref.watch(apiClientProvider)),
        ref.watch(tokenStorageProvider),
      ),
    );

final applicationDetailProvider = FutureProvider.autoDispose
    .family<ApplicationDetail, String>(
      (ref, applicationId) => ref
          .read(applicationDetailRepositoryProvider)
          .getDetail(applicationId),
    );
