import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/env_config.dart';
import 'core/config/firebase_env_config.dart';
import 'core/config/firebase_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: EnvConfig.defaultEnvFileName, isOptional: true);

  final envConfig = EnvConfig.fromDotEnv();
  final firebaseEnvConfig = FirebaseEnvConfig.fromDotEnv();
  final firebaseResult = await FirebaseInitializer.initialize(
    envConfig: envConfig,
    firebaseEnvConfig: firebaseEnvConfig,
  );

  runApp(
    ProviderScope(
      overrides: [
        envConfigProvider.overrideWithValue(envConfig),
        firebaseEnvConfigProvider.overrideWithValue(firebaseEnvConfig),
        firebaseBootstrapResultProvider.overrideWithValue(firebaseResult),
      ],
      child: const YyuTeknolojiApp(),
    ),
  );
}
