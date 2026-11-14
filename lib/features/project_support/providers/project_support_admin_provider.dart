import 'package:flutter/foundation.dart';
import '../../../core/models/project_support_models.dart';
import '../services/client_review_service.dart';
import '../services/project_request_service.dart';
import '../services/project_support_backup_service.dart';
import '../services/project_support_service.dart';

class ProjectSupportAdminProvider extends ChangeNotifier {
  final ProjectSupportService _supportService = ProjectSupportService();
  final ProjectRequestService _requestService = ProjectRequestService();
  final ClientReviewService _reviewService = ClientReviewService();
  final ProjectSupportBackupService _backupService = ProjectSupportBackupService();

  // Getters
  ProjectCreatorProfileModel get creatorProfile => _supportService.creatorProfile;
  PageSettingsModel get pageSettings => _supportService.pageSettings;
  List<ProjectSupportPaymentMethod> get paymentMethods => _supportService.paymentMethods;
  List<ProjectDevelopmentStageModel> get stages => _supportService.stages;
  List<SoftwareServiceModel> get softwareServices => _supportService.softwareServices;
  List<PortfolioProjectModel> get portfolioProjects => _supportService.portfolioProjects;
  List<ProjectSupportFaqModel> get faqs => _supportService.faqs;
  List<ProjectRequestModel> get allRequests => _requestService.allRequests;
  List<ClientReviewModel> get allReviews => _reviewService.allReviews;
  List<SupportBackupVersionModel> get backups => _backupService.backups;

  double get calculatedProgress => _supportService.calculateOverallProgress();
  double get totalStageWeights => _supportService.totalStageWeights;

  // Overview metrics
  int get newRequestsCount =>
      allRequests.where((r) => r.status == RequestStatus.newRequest).length;
  int get pendingReviewsCount =>
      allReviews.where((r) => r.status == ReviewStatus.pendingApproval).length;
  int get configuredPaymentMethodsCount =>
      paymentMethods.where((p) => p.isConfigured).length;

  // Update creator profile & availability
  void updateCreatorProfile(ProjectCreatorProfileModel updated) {
    _supportService.updateCreatorProfile(updated);
    notifyListeners();
  }

  // Update payment method (configure verified bank details)
  void configurePaymentMethod({
    required String providerId,
    required String accountHolderName,
    required String accountNumberOrId,
    required String instructions,
  }) {
    final existing = paymentMethods.firstWhere((p) => p.providerId == providerId);
    final updated = existing.copyWith(
      accountHolderName: accountHolderName.trim(),
      accountNumberOrId: accountNumberOrId.trim(),
      instructions: instructions.trim(),
      isConfigured: true,
    );
    _supportService.updatePaymentMethod(updated);
    notifyListeners();
  }

  // Deconfigure/reset payment method to unconfigured state
  void resetPaymentMethod(String providerId) {
    final existing = paymentMethods.firstWhere((p) => p.providerId == providerId);
    final updated = existing.copyWith(
      accountHolderName: null,
      accountNumberOrId: null,
      isConfigured: false,
    );
    _supportService.updatePaymentMethod(updated);
    notifyListeners();
  }

  // Page lifecycle update
  void setPageLifecycle(PageLifecycleStatus status, {String? maintenanceMsg, String? archivedNotice}) {
    _supportService.setPageLifecycle(
      status,
      maintenanceMsg: maintenanceMsg,
      archivedNotice: archivedNotice,
    );
    notifyListeners();
  }

  // Toggle section visibility
  void toggleSection(String sectionKey, bool isVisible) {
    _supportService.toggleSectionVisibility(sectionKey, isVisible);
    notifyListeners();
  }

  // Reorder sections
  void reorderSections(List<String> newOrder) {
    _supportService.setSectionOrder(newOrder);
    notifyListeners();
  }

  // FAQ CRUD
  void addFaq(String question, String answer, String category) {
    final faq = ProjectSupportFaqModel(
      id: 'faq_${DateTime.now().millisecondsSinceEpoch}',
      question: question.trim(),
      answer: answer.trim(),
      orderIndex: faqs.length,
      category: category,
    );
    _supportService.addFaq(faq);
    notifyListeners();
  }

  void updateFaq(ProjectSupportFaqModel faq) {
    _supportService.updateFaq(faq);
    notifyListeners();
  }

  void deleteFaq(String id) {
    _supportService.deleteFaq(id);
    notifyListeners();
  }

  // Stage CRUD
  void updateStage(ProjectDevelopmentStageModel stage) {
    _supportService.updateStage(stage);
    notifyListeners();
  }

  // Request Management
  Future<bool> updateRequestStatus({
    required String requestId,
    required RequestStatus newStatus,
    String? quotationNotes,
    double? quotedAmount,
  }) async {
    final res = await _requestService.updateRequestStatus(
      requestId: requestId,
      newStatus: newStatus,
      quotationNotes: quotationNotes,
      quotedAmount: quotedAmount,
    );
    notifyListeners();
    return res;
  }

  Future<String> inviteClientToPortal(String requestId) async {
    final code = await _requestService.inviteClientToPortal(requestId);
    notifyListeners();
    return code;
  }

  // Review Moderation
  void approveReview(String reviewId) {
    _reviewService.approveReview(reviewId);
    notifyListeners();
  }

  void rejectReview(String reviewId) {
    _reviewService.rejectReview(reviewId);
    notifyListeners();
  }

  void hideReview(String reviewId) {
    _reviewService.hideReview(reviewId);
    notifyListeners();
  }

  void deleteReview(String reviewId) {
    _reviewService.deleteReview(reviewId);
    notifyListeners();
  }

  // Backup & Version History
  Future<SupportBackupVersionModel> createBackup(String summary) async {
    final b = await _backupService.createBackup(
      creatorName: 'Qopheessaa Pirojektii',
      changeSummary: summary,
    );
    notifyListeners();
    return b;
  }

  Future<bool> restoreVersion(String versionId) async {
    final ok = await _backupService.restoreVersion(versionId);
    notifyListeners();
    return ok;
  }
}
