import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:reimbursement_form_app/core/errors/app_exception.dart';
import 'package:reimbursement_form_app/features/auth/data/auth_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_repository.dart';
import 'package:reimbursement_form_app/features/reimburse/state/reimburse_queue.dart';

class ReimbursementSubmitService {
  ReimbursementSubmitService(
    this._authRepository,
    this._reimbursementRepository,
    this._queue,
    this._connectivity,
    this._logger,
    this._notify,
  );

  final AuthRepository _authRepository;
  final ReimbursementRepository _reimbursementRepository;
  final ReimbursementQueue _queue;
  final Connectivity _connectivity;
  final Logger _logger;
  final void Function() _notify;

  Future<SyncStatus> submit({
    required DateTime date,
    required String placeName,
    required int totalCost,
    String? notes,
  }) async {
    final draft = ReimbursementDraft(
      localId: DateTime.now().microsecondsSinceEpoch.toString(),
      date: date,
      placeName: placeName.trim(),
      totalCost: totalCost,
      notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
      status: SyncStatus.pending,
      createdAt: DateTime.now(),
    );

    final connectivity = await _connectivity.checkConnectivity();
    if (_isOffline(connectivity)) {
      _logger.i('Device offline, saving reimbursement locally');
      await _savePending(draft);
      return SyncStatus.pending;
    }

    try {
      _logger.i('Submitting reimbursement to backend');
      await _submitDraft(draft);
      _logger.i('Reimbursement submitted online');
      _notify();
      return SyncStatus.synced;
    } on DioException catch (error) {
      _logger.w('Online submission failed, saving for retry: ${error.message}');
      await _savePending(draft.copyWith(status: SyncStatus.failed));
      return SyncStatus.failed;
    }
  }

  Future<void> _submitDraft(ReimbursementDraft draft) async {
    final token = await _authRepository.authToken();
    if (token == null) throw const AppException('Session tidak ditemukan.');
    await _reimbursementRepository.submit(token: token, draft: draft);
  }

  Future<void> _savePending(ReimbursementDraft draft) async {
    await _queue.savePending(draft);
    _logger.i('Saved pending reimbursement ${draft.localId}');
    _notify();
  }

  bool _isOffline(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((result) => result == ConnectivityResult.none);
  }
}
