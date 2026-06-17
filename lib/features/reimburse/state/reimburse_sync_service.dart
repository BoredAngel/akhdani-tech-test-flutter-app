import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:reimbursement_form_app/features/auth/data/auth_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/state/reimburse_queue.dart';

class ReimbursementSyncService {
  ReimbursementSyncService(
    this._authRepository,
    this._reimbursementRepository,
    this._queue,
    this._connectivity,
    this._dio,
    this._logger,
    this._notify,
  );

  final AuthRepository _authRepository;
  final ReimbursementRepository _reimbursementRepository;
  final ReimbursementQueue _queue;
  final Connectivity _connectivity;
  final Dio _dio;
  final Logger _logger;
  final void Function() _notify;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _retryTimer;
  bool _syncing = false;

  Future<void> start() async {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      _logger.i('Connectivity changed: $results');
      if (!_isOffline(results)) sync();
    });
    _retryTimer ??= Timer.periodic(const Duration(seconds: 15), (_) => sync());
    await sync();
  }

  Future<void> sync() async {
    if (_syncing || !(await _authRepository.hasSession())) return;

    final pending = await _queue.pendingReimbursements();
    if (pending.isEmpty) return;

    final connectivity = await _connectivity.checkConnectivity();
    if (_isOffline(connectivity)) {
      _logger.i('Skip sync: device offline');
      await _queue.writePending(
        pending
            .map((item) => item.copyWith(status: SyncStatus.pending))
            .toList(),
      );
      _notify();
      return;
    }

    final token = await _authRepository.authToken();
    if (token == null) return;

    _syncing = true;
    _logger.i('Auto sync started for ${pending.length} reimbursement(s)');
    await _queue.writePending(
      pending.map((item) => item.copyWith(status: SyncStatus.syncing)).toList(),
    );
    _notify();

    final remaining = <ReimbursementDraft>[];
    try {
      await _dio.get('/health');
      for (final item in pending) {
        await _reimbursementRepository.submit(token: token, draft: item);
        _logger.i('Synced local reimbursement ${item.localId}');
      }
    } on DioException catch (error) {
      _logger.w('Backend unavailable during auto sync: ${error.message}');
      remaining.addAll(
        pending.map((item) => item.copyWith(status: SyncStatus.failed)),
      );
    } finally {
      await _queue.writePending(remaining);
      _syncing = false;
      _notify();
    }
  }

  void dispose() {
    _subscription?.cancel();
    _retryTimer?.cancel();
  }

  bool _isOffline(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none);
  }
}
