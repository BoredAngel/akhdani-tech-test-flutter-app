import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';
import 'package:reimbursement_form_app/core/network/dio_client.dart';
import 'package:reimbursement_form_app/core/storage/secure_storage_service.dart';
import 'package:reimbursement_form_app/features/auth/data/auth_api.dart';
import 'package:reimbursement_form_app/features/auth/data/auth_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_api.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/state/reimburse_queue.dart';
import 'package:reimbursement_form_app/features/reimburse/state/reimburse_sync_service.dart';
import 'package:reimbursement_form_app/features/reimburse/state/reimbursement_submit_service.dart';

class AppDependencies {
  AppDependencies._();

  static final logger = Logger();
  static final connectivity = Connectivity();
  static final storage = SecureStorageService.instance;
  static final _updates = StreamController<void>.broadcast();

  static final authRepository = AuthRepository(
    AuthApi(DioClient.instance),
    storage,
  );

  static final reimbursementRepository = ReimbursementRepository(
    ReimbursementApi(DioClient.instance),
  );

  static final reimbursementQueue = ReimbursementQueue(storage);

  static final reimbursementSubmitService = ReimbursementSubmitService(
    authRepository,
    reimbursementRepository,
    reimbursementQueue,
    connectivity,
    logger,
    notify,
  );

  static final reimbursementSyncService = ReimbursementSyncService(
    authRepository,
    reimbursementRepository,
    reimbursementQueue,
    connectivity,
    DioClient.instance,
    logger,
    notify,
  );

  static Stream<void> get updates => _updates.stream;

  static Future<void> initialize() async {
    logger.i('App dependencies initializing');
    await reimbursementSyncService.start();
  }

  static void notify() {
    if (!_updates.isClosed) _updates.add(null);
  }
}
