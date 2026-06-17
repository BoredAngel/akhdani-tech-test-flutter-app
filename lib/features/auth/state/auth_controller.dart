import 'package:reimbursement_form_app/features/auth/data/user_model.dart';
import '../data/auth_repository.dart';

class AuthController {
  AuthController(this._repository);

  final AuthRepository _repository;

  Future<AppUser> login({required String username, required String password}) {
    return _repository.login(username: username, password: password);
  }

  Future<bool> hasSession() {
    return _repository.hasSession();
  }

  Future<void> logout() {
    return _repository.logout();
  }
}
