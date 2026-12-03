import 'my_application.dart';

abstract interface class MyApplicationsRepository {
  Future<MyApplicationsPageData> list({
    required int page,
    int limit = 20,
    String query = '',
    ApplicationStatus? status,
    ApplicationSort sort = ApplicationSort.newest,
  });
}
