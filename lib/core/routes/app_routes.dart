import 'package:go_router/go_router.dart';
import 'package:reimbursement_form_app/features/auth/presentation/login_page.dart';
import 'package:reimbursement_form_app/features/home/presentation/home_page.dart';
import 'package:reimbursement_form_app/features/reimburse/presentation/reimbure_page.dart';
import 'package:reimbursement_form_app/features/splash/presentation/splash_page.dart';
import 'package:reimbursement_form_app/features/reimburse/presentation/pending_sync_page.dart';

final appRoutes = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/reimburse',
      builder: (context, state) => const ReimbursePage(),
    ),
    GoRoute(
      path: '/pending-sync',
      builder: (context, state) => const PendingSyncPage(),
    ),
  ],
);
