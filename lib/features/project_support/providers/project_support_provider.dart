import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/project_support_models.dart';
import '../services/client_review_service.dart';
import '../services/project_request_service.dart';
import '../services/project_support_service.dart';

class ProjectSupportProvider extends ChangeNotifier {
  final ProjectSupportService _supportService = ProjectSupportService();
  final ProjectRequestService _requestService = ProjectRequestService();
  final ClientReviewService _reviewService = ClientReviewService();

  // Accessibility: Font scale adjustment (-2, 0, +2, +4)
  double _fontScaleDelta = 0.0;
  double get fontScaleDelta => _fontScaleDelta;

  void adjustFontSize(double delta) {
    _fontScaleDelta = (_fontScaleDelta + delta).clamp(-2.0, 4.0);
    notifyListeners();
  }

  void resetFontSize() {
    _fontScaleDelta = 0.0;
    notifyListeners();
  }

  // Voluntary financial amount
  double? _voluntaryAmount;
  double? get voluntaryAmount => _voluntaryAmount;

  void setVoluntaryAmount(double? amount) {
    _voluntaryAmount = amount;
    notifyListeners();
  }

  // Getters from services
  ProjectCreatorProfileModel get creatorProfile => _supportService.creatorProfile;
  PageSettingsModel get pageSettings => _supportService.pageSettings;
  List<ProjectSupportPaymentMethod> get paymentMethods => _supportService.paymentMethods;
  List<ProjectDevelopmentStageModel> get stages => _supportService.stages;
  List<SoftwareServiceModel> get softwareServices => _supportService.softwareServices;
  List<PortfolioProjectModel> get portfolioProjects => _supportService.portfolioProjects;
  List<ProjectSupportFaqModel> get faqs => _supportService.faqs;
  List<ClientReviewModel> get approvedReviews => _reviewService.getPublicApprovedReviews();

  double get calculatedProgress => _supportService.calculateOverallProgress();
  double get totalStageWeights => _supportService.totalStageWeights;

  // Copy payment account to clipboard
  Future<bool> copyPaymentInfo(String textToCopy) async {
    if (textToCopy.isEmpty) return false;
    await Clipboard.setData(ClipboardData(text: textToCopy));
    return true;
  }

  // Submit client project request
  Future<ProjectRequestModel> submitProjectRequest({
    required String clientName,
    required String clientEmail,
    required String clientPhone,
    required String projectType,
    required String projectDescription,
    required String expectedDeliveryTime,
    String? budget,
    String desiredFeatures = '',
    String additionalInfo = '',
  }) async {
    final req = await _requestService.submitRequest(
      clientName: clientName,
      clientEmail: clientEmail,
      clientPhone: clientPhone,
      projectType: projectType,
      projectDescription: projectDescription,
      expectedDeliveryTime: expectedDeliveryTime,
      budget: budget,
      desiredFeatures: desiredFeatures,
      additionalInfo: additionalInfo,
    );
    notifyListeners();
    return req;
  }

  // Submit client review
  Future<ClientReviewModel> submitClientReview({
    required String projectRequestId,
    required String clientName,
    required int rating,
    required String writtenFeedback,
    required bool allowPublicDisplay,
  }) async {
    final rev = await _reviewService.submitReview(
      projectRequestId: projectRequestId,
      clientName: clientName,
      rating: rating,
      writtenFeedback: writtenFeedback,
      allowPublicDisplay: allowPublicDisplay,
    );
    notifyListeners();
    return rev;
  }

  bool canSubmitReview(String requestId) {
    return _reviewService.canClientSubmitReview(requestId);
  }
}
