import 'json_helpers.dart';
import 'user_dto.dart';

/// Kimlik doğrulama token ve kullanıcı yanıtı DTO modeli.
class AuthTokensDto {
  const AuthTokensDto({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserDto user;

  factory AuthTokensDto.fromJson(Map<String, dynamic> json) {
    final userMap = JsonHelpers.asMapNullable(json['user']);
    if (userMap == null) {
      throw const FormatException('AuthTokensDto: user alanı zorunludur.');
    }
    return AuthTokensDto(
      accessToken: JsonHelpers.parseRequiredString(
        json,
        'accessToken',
        context: 'AuthTokensDto',
      ),
      refreshToken: JsonHelpers.parseRequiredString(
        json,
        'refreshToken',
        context: 'AuthTokensDto',
      ),
      user: UserDto.fromJson(userMap),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'user': user.toJson(),
    };
  }
}
