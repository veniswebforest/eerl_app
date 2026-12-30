import 'package:eerl_app/shared/widgets/supervisor_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

/// Seen on the phone, 30 Dec 2026: "QA Agent 1 (North)" was drawn as "Q(".
void main() {
  test('initials come from words that start with a letter or digit', () {
    expect(SupervisorAvatar.initials('QA Agent 1 (North)'), 'Q1');
    expect(SupervisorAvatar.initials('Webforest Test · Agent'), 'WA');
    expect(SupervisorAvatar.initials('Ramesh'), 'R');
    expect(SupervisorAvatar.initials('રમેશ પટેલ'), 'રપ');
    expect(SupervisorAvatar.initials(' · '), '?');
    expect(SupervisorAvatar.initials(null), '?');
  });
}
