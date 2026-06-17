import 'package:reimbursement_form_app/features/reimburse/data/reimburse_api.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';

class ReimbursementRepository {
  ReimbursementRepository(this._api);

  final ReimbursementApi _api;

  Future<void> submit({
    required String token,
    required ReimbursementDraft draft,
  }) {
    return _api.submit(token: token, draft: draft);
  }
}
