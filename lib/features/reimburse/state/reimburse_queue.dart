import 'dart:convert';

import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/storage/secure_storage_service.dart';

class ReimbursementQueue {
  ReimbursementQueue(this._storage);

  final SecureStorageService _storage;

  Future<List<ReimbursementDraft>> pendingReimbursements() async {
    final raw = await _storage.read(StorageKeys.pendingReimbursements);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => ReimbursementDraft.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> savePending(ReimbursementDraft draft) async {
    final pending = await pendingReimbursements();
    await writePending([...pending, draft]);
  }

  Future<void> writePending(List<ReimbursementDraft> pending) async {
    await _storage.write(
      key: StorageKeys.pendingReimbursements,
      value: jsonEncode(pending.map((item) => item.toJson()).toList()),
    );
  }
}
