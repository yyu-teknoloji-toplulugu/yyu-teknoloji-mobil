import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/shared/models/auth_tokens_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/user_dto.dart';

void main() {
  group('UserDto', () {
    test('login/register dar yanıtından nesne oluşturur ve toJson üretir', () {
      final json = {
        'id': 'usr_1',
        'email': 'ali@yyu.edu.tr',
        'fullName': 'Ali Yılmaz',
        'role': 'sample_role',
      };

      final user = UserDto.fromJson(json);

      expect(user.id, 'usr_1');
      expect(user.email, 'ali@yyu.edu.tr');
      expect(user.fullName, 'Ali Yılmaz');
      expect(user.role, 'sample_role');
      expect(user.department, isNull);
      expect(user.studentNumber, isNull);
      expect(user.avatarUrl, isNull);
      expect(user.createdAt, isNull);
      expect(user.toJson(), json);
    });

    test('/auth/me genişletilmiş yanıtından nesne oluşturur', () {
      final json = {
        'id': 'usr_1',
        'email': 'ali@yyu.edu.tr',
        'fullName': 'Ali Yılmaz',
        'role': 'sample_role',
        'department': 'Bilgisayar Mühendisliği',
        'studentNumber': '20231234',
        'avatarUrl': 'https://example.com/avatar.png',
        'createdAt': '2026-01-15T10:30:00.000Z',
      };

      final user = UserDto.fromJson(json);

      expect(user.department, 'Bilgisayar Mühendisliği');
      expect(user.studentNumber, '20231234');
      expect(user.avatarUrl, 'https://example.com/avatar.png');
      expect(user.createdAt, DateTime.utc(2026, 1, 15, 10, 30));
      expect(user.toJson(), json);
    });

    test('explicit null alanları güvenli işler ve toJson çıktısından çıkarır', () {
      final json = {
        'id': 'usr_1',
        'email': 'ali@yyu.edu.tr',
        'fullName': 'Ali Yılmaz',
        'role': 'sample_role',
        'department': null,
        'studentNumber': null,
        'avatarUrl': null,
        'createdAt': null,
      };

      final user = UserDto.fromJson(json);

      expect(user.department, isNull);
      expect(user.studentNumber, isNull);
      expect(user.avatarUrl, isNull);
      expect(user.createdAt, isNull);
      expect(user.toJson(), {
        'id': 'usr_1',
        'email': 'ali@yyu.edu.tr',
        'fullName': 'Ali Yılmaz',
        'role': 'sample_role',
      });
    });

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => UserDto.fromJson({
          'id': 'usr_1',
          'fullName': 'Ali Yılmaz',
          'role': 'sample_role',
        }),
        throwsFormatException,
      );
      expect(
        () => UserDto.fromJson({
          'id': 'usr_1',
          'email': null,
          'fullName': 'Ali Yılmaz',
          'role': 'sample_role',
        }),
        throwsFormatException,
      );
    });
  });

  group('AuthTokensDto', () {
    test('fromJson -> toJson dönüşümünü zorunlu user ile yapar', () {
      final json = {
        'accessToken': 'access.jwt.token',
        'refreshToken': 'refresh.jwt.token',
        'user': {
          'id': 'usr_1',
          'email': 'ali@yyu.edu.tr',
          'fullName': 'Ali Yılmaz',
          'role': 'sample_role',
        },
      };

      final tokens = AuthTokensDto.fromJson(json);

      expect(tokens.accessToken, 'access.jwt.token');
      expect(tokens.refreshToken, 'refresh.jwt.token');
      expect(tokens.user.id, 'usr_1');
      expect(tokens.toJson(), json);
    });

    test('user alanı eksik veya null ise FormatException fırlatır', () {
      final missingUserJson = {
        'accessToken': 'access.jwt.token',
        'refreshToken': 'refresh.jwt.token',
      };
      final nullUserJson = {
        'accessToken': 'access.jwt.token',
        'refreshToken': 'refresh.jwt.token',
        'user': null,
      };

      expect(
        () => AuthTokensDto.fromJson(missingUserJson),
        throwsFormatException,
      );
      expect(
        () => AuthTokensDto.fromJson(nullUserJson),
        throwsFormatException,
      );
      expect(
        () => AuthTokensDto.fromJson({
          'refreshToken': 'refresh.jwt.token',
          'user': {
            'id': 'usr_1',
            'email': 'ali@yyu.edu.tr',
            'fullName': 'Ali Yılmaz',
            'role': 'sample_role',
          },
        }),
        throwsFormatException,
      );
      expect(
        () => AuthTokensDto.fromJson({
          'accessToken': 'access.jwt.token',
          'refreshToken': null,
          'user': {
            'id': 'usr_1',
            'email': 'ali@yyu.edu.tr',
            'fullName': 'Ali Yılmaz',
            'role': 'sample_role',
          },
        }),
        throwsFormatException,
      );
    });
  });
}
