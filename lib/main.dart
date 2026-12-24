import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/notifications/reminder_service.dart';
import 'core/update/update_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Không chờ: hẹn thông báo không được làm chậm lúc mở app.
  unawaited(reminderService.start());
  runApp(const FinVaultApp());
  // Sau khung hình đầu, vì hộp thoại của Play cần app đã hiện lên.
  WidgetsBinding.instance.addPostFrameCallback((_) => updateService.check());
}