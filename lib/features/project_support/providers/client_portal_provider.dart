import 'package:flutter/material.dart';
import '../../../core/models/project_support_models.dart';
import '../services/client_portal_service.dart';
import '../services/project_request_service.dart';

class ClientPortalProvider extends ChangeNotifier {
  final ProjectRequestService _requestService = ProjectRequestService();
  final ClientPortalService _portalService = ClientPortalService();

  ProjectRequestModel? _currentRequest;
  ProjectRequestModel? get currentRequest => _currentRequest;
  bool get isAuthenticated => _currentRequest != null;

  List<ClientPortalUpdateModel> get messages {
    if (_currentRequest == null) return const [];
    return _portalService.getMessages(_currentRequest!.id);
  }

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Authenticate invited client with email/phone and portal access code
  bool loginClient({
    required String emailOrPhone,
    required String accessCode,
  }) {
    _errorMessage = null;
    final req = _requestService.authenticatePortalClient(
      emailOrPhone: emailOrPhone,
      accessCode: accessCode,
    );

    if (req != null) {
      _currentRequest = req;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Lakkoofsi seensaa ykn teessoon hin mirkanoofne. Maaloo irra deebi\'aa yaala.';
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentRequest = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Client sends message / file feedback to creator
  Future<bool> sendMessage(String text, {List<String> fileAttachmentUrls = const []}) async {
    if (_currentRequest == null || text.trim().isEmpty) return false;

    await _portalService.sendMessage(
      requestId: _currentRequest!.id,
      senderName: _currentRequest!.clientName,
      isFromCreator: false,
      message: text.trim(),
      fileAttachmentUrls: fileAttachmentUrls,
    );

    notifyListeners();
    return true;
  }
}
