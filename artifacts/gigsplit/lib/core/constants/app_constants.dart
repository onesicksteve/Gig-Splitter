/// App-wide constants.
class AppConstants {
  AppConstants._();

  // Hive box names
  static const String gigsBox = 'gigs';
  static const String membersBox = 'members';
  static const String settingsBox = 'settings';

  // Settings keys
  static const String themeKey = 'theme_mode';

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animMedium = Duration(milliseconds: 250);
  static const Duration animSlow = Duration(milliseconds: 400);

  // Member avatar colours for random assignment
  static const List<String> avatarColors = [
    '#7C5CFC',
    '#F87171',
    '#34D399',
    '#60A5FA',
    '#FBBF24',
    '#F472B6',
    '#A78BFA',
    '#34D3D3',
  ];
}
