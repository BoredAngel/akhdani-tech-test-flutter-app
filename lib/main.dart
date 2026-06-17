import 'package:flutter/material.dart';
import 'package:reimbursement_form_app/core/constants/app_constants.dart';
import 'package:reimbursement_form_app/core/di/app_dependencies.dart';
import 'package:reimbursement_form_app/core/routes/app_routes.dart';
import 'package:reimbursement_form_app/core/themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDependencies.initialize();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: appName,
      routerConfig: appRoutes,
      theme: appTheme,
    );
  }
}
