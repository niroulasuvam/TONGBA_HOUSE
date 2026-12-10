import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:liquor_shop/app.dart';
import 'package:liquor_shop/core/api/api_endpoints.dart';
import 'package:liquor_shop/core/services/hive/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await HiveService().init();

  // Must be called exactly once, before any other GoogleSignIn method.
  await GoogleSignIn.instance.initialize(serverClientId: ApiEndpoints.googleServerClientId);

  runApp(const ProviderScope(child: App()));
}
