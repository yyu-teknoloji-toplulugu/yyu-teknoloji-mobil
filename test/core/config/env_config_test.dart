import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/core/config/env_config.dart';

void main() {
  tearDown(() {
    dotenv.clean();
  });

  group('AppEnvironment.fromString', () {
    test('bilinen ortam değerlerini büyük/küçük harften bağımsız çözümler', () {
      expect(
        AppEnvironment.fromString('development'),
        AppEnvironment.development,
      );
      expect(AppEnvironment.fromString(' STAGING '), AppEnvironment.staging);
      expect(
        AppEnvironment.fromString('Production'),
        AppEnvironment.production,
      );
    });

    test('tanımsız değerlerde development ortamına düşer', () {
      expect(AppEnvironment.fromString(''), AppEnvironment.development);
      expect(AppEnvironment.fromString('qa'), AppEnvironment.development);
    });
  });

  group('EnvConfig.fromMap', () {
    test('verilen ortam değerlerini doğru şekilde ayrıştırır', () {
      final config = EnvConfig.fromMap(const <String, String>{
        'APP_ENV': 'staging',
        'API_BASE_URL': 'https://staging-api.example.edu.tr/api/v1',
        'ENABLE_MOCK_API': 'false',
        'API_TIMEOUT_MS': '20000',
      });

      expect(config.environment, AppEnvironment.staging);
      expect(config.isStaging, isTrue);
      expect(config.isDevelopment, isFalse);
      expect(config.isProduction, isFalse);
      expect(config.apiBaseUrl, 'https://staging-api.example.edu.tr/api/v1');
      expect(config.enableMockApi, isFalse);
      expect(config.apiTimeoutMs, 20000);
      expect(config.apiTimeout, const Duration(milliseconds: 20000));
      expect(config.isValid, isTrue);
    });

    test('overrides (--dart-define) değerleri .env değerlerini ezer', () {
      final config = EnvConfig.fromMap(
        const <String, String>{
          'APP_ENV': 'development',
          'API_BASE_URL': 'http://10.0.2.2:3001/api/v1',
          'ENABLE_MOCK_API': 'true',
          'API_TIMEOUT_MS': '15000',
        },
        overrides: const <String, String>{
          'APP_ENV': 'staging',
          'API_BASE_URL': 'https://staging-api.example.edu.tr/api/v1',
          'ENABLE_MOCK_API': 'false',
          'API_TIMEOUT_MS': '10000',
        },
      );

      expect(config.environment, AppEnvironment.staging);
      expect(config.apiBaseUrl, 'https://staging-api.example.edu.tr/api/v1');
      expect(config.enableMockApi, isFalse);
      expect(config.apiTimeoutMs, 10000);
    });

    test('production ortamında mock API güvenlik gereği daima kapalıdır', () {
      final config = EnvConfig.fromMap(const <String, String>{
        'APP_ENV': 'production',
        'API_BASE_URL': 'https://api.example.edu.tr/api/v1',
        'ENABLE_MOCK_API': 'true',
        'API_TIMEOUT_MS': '15000',
      });

      expect(config.isProduction, isTrue);
      expect(config.enableMockApi, isFalse);
      expect(config.isValid, isTrue);
    });

    test('geçersiz veya negatif timeout değerinde varsayılan süreye döner', () {
      final invalidConfig = EnvConfig.fromMap(const <String, String>{
        'API_TIMEOUT_MS': 'abc',
      });
      final negativeConfig = EnvConfig.fromMap(const <String, String>{
        'API_TIMEOUT_MS': '-500',
      });

      expect(invalidConfig.apiTimeoutMs, EnvConfig.defaultApiTimeoutMs);
      expect(negativeConfig.apiTimeoutMs, EnvConfig.defaultApiTimeoutMs);
    });

    test('API_BASE_URL verilmediğinde sabit (hardcoded) URL enjekte etmez', () {
      final config = EnvConfig.fromMap(const <String, String>{});

      expect(config.apiBaseUrl, isEmpty);
      expect(config.enableMockApi, isTrue);
      expect(config.isValid, isTrue);
    });
  });

  group('EnvConfig.validate', () {
    test('canlı API modunda boş veya geçersiz URL için hata üretir', () {
      const missingUrl = EnvConfig(
        environment: AppEnvironment.development,
        apiBaseUrl: '',
        enableMockApi: false,
        apiTimeoutMs: 15000,
      );
      const invalidUrl = EnvConfig(
        environment: AppEnvironment.staging,
        apiBaseUrl: 'ftp://example.edu.tr/api',
        enableMockApi: false,
        apiTimeoutMs: 15000,
      );

      expect(missingUrl.isValid, isFalse);
      expect(missingUrl.validate(), isNotEmpty);
      expect(invalidUrl.isValid, isFalse);
      expect(invalidUrl.validate(), isNotEmpty);
    });

    test('production ortamında yalnızca HTTPS adresini kabul eder', () {
      const insecureProd = EnvConfig(
        environment: AppEnvironment.production,
        apiBaseUrl: 'http://api.example.edu.tr/api/v1',
        enableMockApi: false,
        apiTimeoutMs: 15000,
      );
      const secureProd = EnvConfig(
        environment: AppEnvironment.production,
        apiBaseUrl: 'https://api.example.edu.tr/api/v1',
        enableMockApi: false,
        apiTimeoutMs: 15000,
      );

      expect(insecureProd.isValid, isFalse);
      expect(secureProd.isValid, isTrue);
    });
  });

  group('EnvConfig.fromDotEnv ve .env.example uyumluluğu', () {
    test(
      'dotenv başlatılmadığında hata fırlatmadan güvenli varsayılan döner',
      () {
        dotenv.clean();
        final config = EnvConfig.fromDotEnv();

        expect(config.environment, AppEnvironment.development);
        expect(config.enableMockApi, isTrue);
        expect(config.apiTimeoutMs, EnvConfig.defaultApiTimeoutMs);
      },
    );

    test(
      '.env.example dosyası tüm zorunlu anahtarları içerir ve geçerlidir',
      () {
        final envExampleFile = File('.env.example');
        expect(envExampleFile.existsSync(), isTrue);

        dotenv.loadFromString(envString: envExampleFile.readAsStringSync());

        for (final key in EnvConfig.requiredKeys) {
          expect(
            dotenv.env[key],
            isNotNull,
            reason: '.env.example içinde $key anahtarı tanımlı olmalıdır.',
          );
          expect(dotenv.env[key]!.trim(), isNotEmpty);
        }

        final config = EnvConfig.fromDotEnv();
        expect(config.isValid, isTrue);
      },
    );
  });
}
