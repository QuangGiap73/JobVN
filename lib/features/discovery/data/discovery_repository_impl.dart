import '../../../core/storage/token_storage.dart';
import '../domain/discovery_repository.dart';
import '../domain/search_models.dart';
import 'discovery_mapper.dart';
import 'discovery_remote_data_source.dart';
import 'recent_search_storage.dart';

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  const DiscoveryRepositoryImpl(
    this._remote,
    this._tokens,
    this._recentStorage,
  );

  final DiscoveryRemoteDataSource _remote;
  final TokenStorage _tokens;
  final RecentSearchStorage _recentStorage;

  @override
  Future<JobSearchResult> searchJobs(JobSearchQuery query) async {
    final tokens = await _tokens.read();
    final json = await _remote.searchJobs(
      query.toQueryParameters(),
      token: tokens?.accessToken,
    );
    return DiscoveryMapper.searchResult(json);
  }

  @override
  Future<List<String>> getSuggestions(String q) async {
    final trimmed = q.trim();
    if (trimmed.isEmpty) return const [];
    return DiscoveryMapper.suggestions(await _remote.getSuggestions(trimmed));
  }

  @override
  Future<List<ProvinceArea>> getProvinces() async =>
      DiscoveryMapper.provinces(await _remote.getProvinces());

  @override
  Future<List<JobCategory>> getCategories() async =>
      DiscoveryMapper.categories(await _remote.getCategories());

  @override
  Future<List<String>> getRecentSearches() => _recentStorage.read();

  @override
  Future<List<String>> saveRecentSearch(String term) =>
      _recentStorage.add(term);

  @override
  Future<List<String>> removeRecentSearch(String term) =>
      _recentStorage.remove(term);

  @override
  Future<void> clearRecentSearches() => _recentStorage.clear();
}
