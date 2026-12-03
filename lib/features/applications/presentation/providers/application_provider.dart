import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/application_remote_data_source.dart';
import '../../data/application_repository_impl.dart';
import '../../domain/application_form.dart';
import '../../domain/application_repository.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>(
  (ref) => ApplicationRepositoryImpl(
    ApplicationRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final applicationFormProvider = FutureProvider.autoDispose
    .family<ApplicationFormData, String>(
      (ref, jobId) => ref.read(applicationRepositoryProvider).getForm(jobId),
    );
