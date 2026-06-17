import 'package:dio/dio.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';

class ReimbursementApi {
  ReimbursementApi(this._dio);

  final Dio _dio;

  Future<void> submit({
    required String token,
    required ReimbursementDraft draft,
  }) async {
    await _dio.post(
      '/reimbursements',
      data: draft.toApiJson(),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
