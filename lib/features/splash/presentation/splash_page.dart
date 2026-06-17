import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:reimbursement_form_app/core/constants/app_constants.dart';
import 'package:reimbursement_form_app/core/di/app_dependencies.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    final sessionFuture = AppDependencies.authRepository.hasSession();
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    final hasSession = await sessionFuture;

    if (!mounted) return;
    context.go(hasSession ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryOrange,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(10),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Spacer(),
                Container(
                  width: 138,
                  height: 138,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Image.asset(logoAsset, fit: BoxFit.contain),
                ),
                SizedBox(height: 34),
                Text(
                  appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'All your office needs in one app',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedGrey, fontSize: 18),
                ),
                SizedBox(height: 62),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
                Spacer(),
                Text(
                  appVersion,
                  style: TextStyle(color: mutedGrey, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
