import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/user_model.dart';
import '../services/supabase_auth_service.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseAuthService _authService = SupabaseAuthService();

  UserModel? _currentUser;
  StudentProfileModel? _currentProfile;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<AuthState>? _authSubscription;
  bool _disposed = false;

  UserModel? get currentUser => _currentUser;
  StudentProfileModel? get currentProfile => _currentProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _currentUser != null && _currentUser!.role != UserRole.visitor;
  bool get isVisitor =>
      _currentUser == null || _currentUser!.role == UserRole.visitor;

  AuthProvider() {
    _currentUser = _visitor();
    final client = SupabaseConfig.client;
    if (client == null) return;

    _authSubscription = client.auth.onAuthStateChange.listen(
      _handleAuthState,
      onError: (Object _) {
        debugPrint('[AuthProvider] Auth state stream failed.');
        _setError('Haala seensaa mirkaneessuun hin danda\'amne.');
      },
    );
    final session = client.auth.currentSession;
    if (session != null) {
      unawaited(_restoreUser(session.user));
    }
  }

  static UserModel _visitor() => UserModel(
    id: 'guest_visitor',
    fullName: 'Keessummaa (Visitor)',
    phoneNumber: '',
    role: UserRole.visitor,
    subscriptionStatus: SubscriptionStatus.none,
  );

  void _handleAuthState(AuthState state) {
    if (state.event == AuthChangeEvent.initialSession) return;
    final user = state.session?.user;
    if (user == null) {
      _setVisitor();
    } else {
      unawaited(_restoreUser(user));
    }
  }

  Future<void> _restoreUser(User user) async {
    final result = await _authService.loadUser(user);
    if (_disposed) return;
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _currentProfile = result.profile;
      _errorMessage = null;
    } else {
      _currentUser = _visitor();
      _currentProfile = null;
      _errorMessage = result.errorMessage;
    }
    notifyListeners();
  }

  void _setVisitor() {
    if (_disposed) return;
    _currentUser = _visitor();
    _currentProfile = null;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    if (_disposed) return;
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String phoneNumber, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(
      phoneNumber: phoneNumber,
      password: password,
    );

    _isLoading = false;
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _currentProfile = result.profile;
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    _errorMessage = result.errorMessage ?? 'Galmi hin milkoofne.';
    notifyListeners();
    return false;
  }

  Future<bool> registerStudentWithProfile({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String gender,
    required String academicLevelId,
    required String academicYearId,
    required String kebeleId,
    required String villageId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.registerStudent(
      fullName: fullName,
      phoneNumber: phoneNumber,
      password: password,
      gender: gender,
      academicLevelId: academicLevelId,
      academicYearId: academicYearId,
      kebeleId: kebeleId,
      villageId: villageId,
    );

    _isLoading = false;
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _currentProfile = result.profile;
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    _errorMessage = result.errorMessage ?? 'Galmeen hin milkoofne.';
    notifyListeners();
    return false;
  }

  /// Legacy role registration has no trusted backend identity and is disabled.
  Future<bool> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) async {
    _errorMessage = 'Maaloo galmee barataa fayyadamaa.';
    notifyListeners();
    return false;
  }

  Future<bool> requestPasswordReset(String phoneNumber) =>
      _authService.requestPasswordReset(phoneNumber);

  void continueAsVisitor() {
    _setVisitor();
  }

  /// Advances a student to the next academic level and resets subscription
  /// status so the new level requires its own active subscription.
  void applyAcademicLevelPromotion({
    required String nextLevelId,
    required String nextLevelName,
  }) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        subscriptionStatus: SubscriptionStatus.none,
      );
    }
    if (_currentProfile != null) {
      _currentProfile = _currentProfile!.copyWith(
        academicLevelId: nextLevelId,
        academicLevelName: nextLevelName,
      );
    }
    notifyListeners();
  }

  Future<bool> logout() async {
    final client = SupabaseConfig.client;
    if (client == null) {
      _setVisitor();
      return true;
    }

    try {
      await client.auth.signOut();
      _setVisitor();
      return true;
    } catch (error) {
      debugPrint('[AuthProvider] Sign out failed (${error.runtimeType}).');
      _setError('Seensaa keessaa bahuun hin milkoofne. Deebisaa yaalaa.');
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }
}
