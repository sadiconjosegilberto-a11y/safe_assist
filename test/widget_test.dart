// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_assist/models/user_profile.dart';

void main() {
  test('UserProfile formats saved Maramag address', () {
    const profile = UserProfile(
      barangay: 'North Poblacion',
      purok: 'Purok 4',
      landmark: 'Barangay Chapel',
    );
    expect(
      profile.formattedLocation(),
      'North Poblacion, Purok 4, Near Barangay Chapel',
    );
  });
}