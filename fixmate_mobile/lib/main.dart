import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/storage/local_storage_service.dart';
import 'features/ads/data/services/admob_service.dart';
import 'features/notifications/data/datasources/firebase_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await LocalStorageService.init();
  await AdMobService.initialize();
  await FirebaseNotificationService.initialize();

  runApp(const FixMateApp());
}
