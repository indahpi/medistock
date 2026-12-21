import 'package:flutter_test/flutter_test.dart';
import 'package:medistock/controllers/navigation_controller.dart';
import 'package:medistock/models/user_model.dart';

void main() {
  test('Navigasi berpindah dan dapat direset', () {
    final navigation = NavigationController();
    expect(navigation.selectedIndex.value, 0);
    navigation.changeIndex(4);
    expect(navigation.selectedIndex.value, 4);
    navigation.changeIndex(8);
    expect(navigation.selectedIndex.value, 4);
    navigation.reset();
    expect(navigation.selectedIndex.value, 0);
  });

  test('Profil pengguna memiliki data tanpa password', () {
    final profile = UserModel.fromMap('test-uid', {
      'name': 'Petugas',
      'email': 'petugas@example.com',
      'pharmacyName': 'Apotek Sehat',
    });
    expect(profile.isComplete, isTrue);
    expect(profile.toMap().containsKey('password'), isFalse);
    expect(profile.uid, 'test-uid');
  });
}