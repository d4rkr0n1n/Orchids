import 'package:flutter_test/flutter_test.dart';
import 'package:orchids/data/models/user.dart';

void main() {
  final json = <String, dynamic>{
    'email': 'a@example.com',
    'userUid': 'uid-1',
    'phone': '+911234567890',
    'name': 'Test User',
    'address': '1 Main Street',
    'accVerified': true,
  };

  test('fromJson reads every profile field', () {
    final user = Users.fromJson(json);

    expect(user.email, 'a@example.com');
    expect(user.userUid, 'uid-1');
    expect(user.phone, '+911234567890');
    expect(user.name, 'Test User');
    expect(user.address, '1 Main Street');
    expect(user.accVerified, isTrue);
    expect(user.time, isNull);
  });

  test('toJson writes every field, including time', () {
    final data = Users(
      email: 'a@example.com',
      name: 'Test User',
      userUid: 'uid-1',
      phone: '+911234567890',
      accVerified: false,
      address: '1 Main Street',
    ).toJson();

    expect(data, {
      'name': 'Test User',
      'email': 'a@example.com',
      'userUid': 'uid-1',
      'address': '1 Main Street',
      'phone': '+911234567890',
      'time': null,
      'accVerified': false,
    });
  });

  test('toJson then fromJson keeps the profile fields', () {
    final copy = Users.fromJson(Users.fromJson(json).toJson());

    expect(copy.toJson(), Users.fromJson(json).toJson());
  });
}
