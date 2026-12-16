import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/core/config/env_config.dart';
import 'package:yyu_teknoloji_mobil/core/config/firebase_env_config.dart';
import 'package:yyu_teknoloji_mobil/core/config/firebase_initializer.dart';

void main() {
  group('FirebaseEnvConfig', () {
    test(
      'boş haritada sabit anahtar üretmez ve null FirebaseOptions döner',
      () {
        final config = FirebaseEnvConfig.fromMap(const <String, String>{});

        expect(config.hasAnyExplicitKey, isFalse);
        expect(config.hasCompleteExplicitOptions, isFalse);
        expect(config.validate(), isEmpty);
        expect(config.toFirebaseOptions(), isNull);
      },
    );

    test(
      'kısmi anahtarlarda eksik alan adlarını değer sızdırmadan bildirir',
      () {
        final config = FirebaseEnvConfig.fromMap(const <String, String>{
          'FIREBASE_API_KEY': 'test-dummy-key-value',
          'FIREBASE_PROJECT_ID': 'yyu-test-project',
        });

        final errors = config.validate();
        expect(config.hasAnyExplicitKey, isTrue);
        expect(config.hasCompleteExplicitOptions, isFalse);
        expect(errors, isNotEmpty);
        expect(errors.first, contains('FIREBASE_APP_ID'));
        expect(errors.first, contains('FIREBASE_MESSAGING_SENDER_ID'));
        expect(errors.first, isNot(contains('test-dummy-key-value')));
      },
    );

    test('tüm zorunlu anahtarlar doluysa FirebaseOptions üretir ve overrides önceliklidir', () {
      final config = FirebaseEnvConfig.fromMap(
        const <String, String>{
          'FIREBASE_API_KEY': 'env-key',
          'FIREBASE_APP_ID': '1:111:android:aaa',
          'FIREBASE_MESSAGING_SENDER_ID': '111',
          'FIREBASE_PROJECT_ID': 'env-project',
        },
        overrides: const <String, String>{
          'FIREBASE_PROJECT_ID': 'override-project',
          'FIREBASE_STORAGE_BUCKET': 'override-project.appspot.com',
        },
      );

      expect(config.hasCompleteExplicitOptions, isTrue);
      expect(config.validate(), isEmpty);

      final options = config.toFirebaseOptions();
      expect(options, isNotNull);
      expect(options!.apiKey, 'env-key');
      expect(options.projectId, 'override-project');
      expect(options.storageBucket, 'override-project.appspot.com');

      final diagnostic = config.toSafeDiagnosticMap();
      expect(diagnostic['hasApiKey'], isTrue);
      expect(diagnostic.values.join(','), isNot(contains('env-key')));
    });
  });

  group('FirebaseInitializer.initialize', () {
    test('ENABLE_FCM=false iken başlatmayı güvenli şekilde atlar', () async {
      var initCalled = false;
      var bgRegistered = false;

      final result = await FirebaseInitializer.initialize(
        envConfig: const EnvConfig(
          environment: AppEnvironment.development,
          apiBaseUrl: '',
          enableMockApi: true,
          apiTimeoutMs: 15000,
          enableFcm: false,
        ),
        firebaseEnvConfig: const FirebaseEnvConfig(),
        initializeApp: (_) async {
          initCalled = true;
        },
        registerBackgroundHandler: (_) {
          bgRegistered = true;
        },
        supportsNativeDefaultConfig: true,
      );

      expect(result.status, FirebaseBootstrapStatus.disabled);
      expect(result.isReady, isFalse);
      expect(initCalled, isFalse);
      expect(bgRegistered, isFalse);
    });

    test(
      'ENABLE_FCM=true ve açık ortam anahtarları ile Firebase başlatılır',
      () async {
        FirebaseOptions? receivedOptions;
        var bgRegistered = false;

        final result = await FirebaseInitializer.initialize(
          envConfig: const EnvConfig(
            environment: AppEnvironment.staging,
            apiBaseUrl: 'https://staging-api.example.edu.tr/api/v1',
            enableMockApi: false,
            apiTimeoutMs: 15000,
            enableFcm: true,
          ),
          firebaseEnvConfig: const FirebaseEnvConfig(
            apiKey: 'dummy-api-key',
            appId: '1:123456:android:abcdef',
            messagingSenderId: '123456',
            projectId: 'yyu-staging',
          ),
          initializeApp: (options) async {
            receivedOptions = options;
          },
          registerBackgroundHandler: (_) {
            bgRegistered = true;
          },
          supportsNativeDefaultConfig: true,
        );

        expect(result.status, FirebaseBootstrapStatus.initialized);
        expect(result.isReady, isTrue);
        expect(result.usedExplicitOptions, isTrue);
        expect(receivedOptions?.projectId, 'yyu-staging');
        expect(bgRegistered, isTrue);
      },
    );

    test('ENABLE_FCM=true ve yerel native yapılandırma varsa options=null ile başlatılır', () async {
      var initCalled = false;
      FirebaseOptions? receivedOptions;

      final result = await FirebaseInitializer.initialize(
        envConfig: const EnvConfig(
          environment: AppEnvironment.staging,
          apiBaseUrl: 'https://staging-api.example.edu.tr/api/v1',
          enableMockApi: false,
          apiTimeoutMs: 15000,
          enableFcm: true,
        ),
        firebaseEnvConfig: const FirebaseEnvConfig(),
        initializeApp: (options) async {
          initCalled = true;
          receivedOptions = options;
        },
        registerBackgroundHandler: (_) {},
        supportsNativeDefaultConfig: true,
      );

      expect(result.status, FirebaseBootstrapStatus.initialized);
      expect(result.isReady, isTrue);
      expect(result.usedExplicitOptions, isFalse);
      expect(initCalled, isTrue);
      expect(receivedOptions, isNull);
    });

    test(
      'native google-services.json eksik hatasında uygulama çökmeden atlar',
      () async {
        final result = await FirebaseInitializer.initialize(
          envConfig: const EnvConfig(
            environment: AppEnvironment.development,
            apiBaseUrl: '',
            enableMockApi: true,
            apiTimeoutMs: 15000,
            enableFcm: true,
          ),
          firebaseEnvConfig: const FirebaseEnvConfig(),
          initializeApp: (_) async {
            throw FirebaseException(
              plugin: 'firebase_core',
              code: 'no-app',
              message: 'Missing google-services.json',
            );
          },
          registerBackgroundHandler: (_) {},
          supportsNativeDefaultConfig: true,
        );

        expect(result.status, FirebaseBootstrapStatus.skippedNotConfigured);
        expect(result.isReady, isFalse);
      },
    );

    test('kısmi Firebase anahtarlarında başlatmayı çağrmadan skippedNotConfigured döner', () async {
      var initCalled = false;

      final result = await FirebaseInitializer.initialize(
        envConfig: const EnvConfig(
          environment: AppEnvironment.staging,
          apiBaseUrl: 'https://staging-api.example.edu.tr/api/v1',
          enableMockApi: false,
          apiTimeoutMs: 15000,
          enableFcm: true,
        ),
        firebaseEnvConfig: const FirebaseEnvConfig(apiKey: 'only-key'),
        initializeApp: (_) async {
          initCalled = true;
        },
        registerBackgroundHandler: (_) {},
        supportsNativeDefaultConfig: true,
      );

      expect(result.status, FirebaseBootstrapStatus.skippedNotConfigured);
      expect(initCalled, isFalse);
    });

    test('beklenmeyen hatalarda çökmeden failed durumu döndürür', () async {
      final result = await FirebaseInitializer.initialize(
        envConfig: const EnvConfig(
          environment: AppEnvironment.staging,
          apiBaseUrl: 'https://staging-api.example.edu.tr/api/v1',
          enableMockApi: false,
          apiTimeoutMs: 15000,
          enableFcm: true,
        ),
        firebaseEnvConfig: const FirebaseEnvConfig(),
        initializeApp: (_) async {
          throw StateError('Simulated init failure');
        },
        registerBackgroundHandler: (_) {},
        supportsNativeDefaultConfig: true,
      );

      expect(result.status, FirebaseBootstrapStatus.failed);
      expect(result.isReady, isFalse);
    });
  });
}
