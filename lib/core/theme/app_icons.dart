import 'package:flutter/widgets.dart';
import 'package:solar_icons_flutter/solar_icons_flutter.dart';

/// Điểm truy cập icon dùng chung của JobVN.
///
/// Màn hình chỉ nên tham chiếu [AppIcons] để có thể đổi biến thể Solar ở một
/// nơi mà không phải sửa từng widget.
abstract final class AppIcons {
  static const IconData search = SolarIconsLinear.magnifier;
  static const IconData notification = SolarIconsLinear.bell;
  static const IconData location = SolarIconsLinear.mapPoint;
  static const IconData currentLocation = SolarIconsLinear.gps;
  static const IconData filter = SolarIconsLinear.tuning;
  static const IconData bookmark = SolarIconsLinear.bookmark;
  static const IconData home = SolarIconsLinear.home;

  static const IconData explore = SolarIconsLinear.home;
  static const IconData exploreSelected = SolarIconsBold.home;
  static const IconData saved = SolarIconsLinear.bookmark;
  static const IconData savedSelected = SolarIconsBold.bookmark;
  static const IconData savedRemove = SolarIconsLinear.bookmarkOpened;
  static const IconData applications = SolarIconsLinear.clipboardText;
  static const IconData applicationsSelected = SolarIconsBold.clipboardText;
  static const IconData profile = SolarIconsLinear.userRounded;
  static const IconData profileSelected = SolarIconsBold.userRounded;

  static const IconData contact = SolarIconsLinear.phone;
  static const IconData skills = SolarIconsLinear.magicStick;
  static const IconData experience = SolarIconsLinear.suitcase;
  static const IconData education = SolarIconsLinear.squareAcademicCap;
  static const IconData availability = SolarIconsLinear.calendar;
  static const IconData cv = SolarIconsLinear.clipboardText;
  static const IconData appliedJobs = SolarIconsLinear.clipboardText;
  static const IconData security = SolarIconsLinear.lockKeyhole;
  static const IconData terms = SolarIconsLinear.documentText;
  static const IconData rating = SolarIconsLinear.medalStarCircle;
  static const IconData logout = SolarIconsLinear.logout;
  static const IconData arrowLeft = SolarIconsLinear.altArrowLeft;
  static const IconData arrowRight = SolarIconsLinear.altArrowRight;
  static const IconData edit = SolarIconsLinear.pen;
  static const IconData verified = SolarIconsLinear.verifiedCheck;
  static const IconData flag = SolarIconsLinear.flag;
  static const IconData follow = SolarIconsLinear.userPlus;
  static const IconData employerType = SolarIconsLinear.widget;
  static const IconData website = SolarIconsLinear.global;
}
