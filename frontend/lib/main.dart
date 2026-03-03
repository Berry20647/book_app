import 'package:flutter/material.dart';
import 'app/service_locator/service_locator.dart' as di;
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initServiceLocator();
  runApp(const BookStoreApp());
}
