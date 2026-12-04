import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../location/presentation/providers/search_location_provider.dart';
import '../../domain/search_models.dart';
import '../providers/job_search_provider.dart';

class SearchLocationSheet extends ConsumerStatefulWidget {
  const SearchLocationSheet({super.key});

  static Future<SearchLocationSelection?> show(BuildContext context) =>
      showModalBottomSheet<SearchLocationSelection>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => const SearchLocationSheet(),
      );

  @override
  ConsumerState<SearchLocationSheet> createState() =>
      _SearchLocationSheetState();
}

class _SearchLocationSheetState extends ConsumerState<SearchLocationSheet> {
  String query = '';
  late final Future<List<ProvinceArea>> provinces = ref
      .read(discoveryRepositoryProvider)
      .getProvinces();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * .82,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 8, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Chọn địa điểm',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: Navigator.of(context).pop,
                icon: const Icon(Icons.close_rounded, size: 28),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: 'Nhập tỉnh thành',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: const Color(0xFFF5F5F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _LocationTile(
          icon: AppIcons.currentLocation,
          label: 'Vị trí hiện tại của bạn',
          onTap: _selectCurrentLocation,
        ),
        const Divider(height: 1, indent: 14, endIndent: 14),
        _LocationTile(
          label: 'Tất cả',
          onTap: () =>
              Navigator.pop(context, const SearchLocationSelection.all()),
        ),
        Expanded(
          child: FutureBuilder<List<ProvinceArea>>(
            future: provinces,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final normalized = normalizeSearchText(query);
              final items = snapshot.data!
                  .where(
                    (item) =>
                        normalized.isEmpty ||
                        normalizeSearchText(item.name).contains(normalized),
                  )
                  .toList(growable: false);
              return ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 14, endIndent: 14),
                itemBuilder: (_, index) {
                  final province = items[index];
                  return _LocationTile(
                    label: province.name,
                    onTap: () => Navigator.pop(
                      context,
                      SearchLocationSelection.province(
                        provinceCode: province.code,
                        provinceName: province.name,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );

  Future<void> _selectCurrentLocation() async {
    final location = await ref
        .read(locationRepositoryProvider)
        .getCurrentLocation();
    if (!mounted) return;
    if (location.hasCoordinates) {
      Navigator.pop(
        context,
        SearchLocationSelection.currentLocation(
          latitude: location.latitude!,
          longitude: location.longitude!,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(location.errorMessage ?? 'Không thể lấy vị trí.')),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: icon == null ? null : Icon(icon, size: 20),
    title: Text(
      label,
      style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
    ),
    onTap: onTap,
  );
}
