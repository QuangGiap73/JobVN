import 'search_models.dart';

abstract interface class DiscoveryRepository {
  Future<JobSearchResult> searchJobs(JobSearchQuery query);
  Future<List<String>> getSuggestions(String q);
  Future<List<ProvinceArea>> getProvinces();
  Future<List<JobCategory>> getCategories();
  Future<List<String>> getRecentSearches();
  Future<List<String>> saveRecentSearch(String term);
  Future<List<String>> removeRecentSearch(String term);
  Future<void> clearRecentSearches();
}
