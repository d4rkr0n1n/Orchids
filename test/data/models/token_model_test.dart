import 'package:flutter_test/flutter_test.dart';
import 'package:orchids/data/models/token_model.dart';

void main() {
  test('fromData and fromMap read the token', () {
    expect(TokenModel.fromData({'token': 'abc'}).token, 'abc');
    expect(TokenModel.fromMap({'token': 'abc'})!.token, 'abc');
  });

  test('toJson writes token and createdAt', () {
    expect(TokenModel(token: 'abc').toJson(), {
      'token': 'abc',
      'createdAt': null,
    });
  });
}
