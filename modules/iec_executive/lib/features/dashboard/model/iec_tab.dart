/// Bottom-bar destinations of the IEC Executive, in Figma order.
enum IecTab {
  home('home', 'HOME'),
  myVisits('my-visits', 'OB_LEADS'),
  myRegistrations('my-registrations', 'OB_SOURCES'),
  profile('profile', 'PROFILE');

  const IecTab(this.pageKey, this.permission);

  final String pageKey;

  /// Module key in `me.roles[].modules` that opens the tab.
  final String permission;
}
