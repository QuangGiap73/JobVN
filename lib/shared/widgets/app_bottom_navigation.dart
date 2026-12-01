import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = <_NavigationItemData>[
    _NavigationItemData(Icons.home_outlined, Icons.home_rounded, 'Khám phá'),
    _NavigationItemData(
      Icons.bookmark_border_rounded,
      Icons.bookmark_rounded,
      'Đã lưu',
    ),
    _NavigationItemData(Icons.search_rounded, Icons.search_rounded, ''),
    _NavigationItemData(
      Icons.work_outline_rounded,
      Icons.work_rounded,
      'Ứng tuyển',
    ),
    _NavigationItemData(
      Icons.person_outline_rounded,
      Icons.person_rounded,
      'Cá nhân',
    ),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.only(bottom: 8),
    child: SizedBox(
      height: 89,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(380.0, constraints.maxWidth - 22);
          return Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: width,
              height: 89,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 9,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x1A1A1A1A),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: const Color(0x99FFFFFF),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Center(child: _item(0))),
                          Expanded(child: Center(child: _item(1))),
                          const SizedBox(width: 74),
                          Expanded(child: Center(child: _item(3))),
                          Expanded(child: Center(child: _item(4))),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: _SearchButton(
                      selected: currentIndex == 2,
                      onTap: () => onTap(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _item(int index) => _NavigationItem(
    data: _items[index],
    selected: currentIndex == index,
    onTap: () => onTap(index),
  );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavigationItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF6155F5) : const Color(0xFF1A1A1A);
    return Semantics(
      button: true,
      selected: selected,
      label: data.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 58,
          height: 54,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? data.selectedIcon : data.icon,
                size: 21,
                color: color,
              ),
              const SizedBox(height: 4),
              Text(
                data.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1,
                  letterSpacing: 0,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: 'Tìm kiếm',
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 74,
        height: 74,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6248FF),
              Color(0xFF6248FF),
              Color(0xFFFF4848),
              Color(0xFFFF7448),
            ],
            stops: [0, .36, .72, 1],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80B67AFE),
              blurRadius: 10,
              offset: Offset.zero,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.search_rounded, size: 31, color: Colors.white),
      ),
    ),
  );
}

class _NavigationItemData {
  const _NavigationItemData(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
