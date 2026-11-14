import '../../../core/models/project_support_models.dart';
import 'project_request_service.dart';

class ClientReviewService {
  static final ClientReviewService _instance = ClientReviewService._internal();
  factory ClientReviewService() => _instance;
  ClientReviewService._internal() {
    _initializeDemoReviews();
  }

  final ProjectRequestService _requestService = ProjectRequestService();
  final List<ClientReviewModel> _reviews = [];

  List<ClientReviewModel> get allReviews => List.unmodifiable(_reviews);

  void _initializeDemoReviews() {
    if (_reviews.isNotEmpty) return;
    final now = DateTime.now();

    // Approved & verified public review from completed client (DEMO)
    _reviews.add(
      ClientReviewModel(
        id: 'rev_01',
        projectRequestId: 'req_001',
        clientName: 'Abdulsalam Jibriil',
        rating: 5,
        writtenFeedback: 'Appilikeeshiniin daa\'immanii kun baay\'ee qulqullinaan hojjetameera. Yeroon kennameefitti xumuramee nuuf dhiyaate. Jazaakumullaahu Kheeyran!',
        allowPublicDisplay: true,
        status: ReviewStatus.approved,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    );
  }

  /// Verification check: Only clients whose project status is Completed can submit reviews
  bool canClientSubmitReview(String requestId) {
    final req = _requestService.getRequestById(requestId);
    if (req == null) return false;
    return req.status == RequestStatus.completed;
  }

  /// Submit a new review (pending manual creator review and approval)
  Future<ClientReviewModel> submitReview({
    required String projectRequestId,
    required String clientName,
    required int rating,
    required String writtenFeedback,
    required bool allowPublicDisplay,
  }) async {
    if (!canClientSubmitReview(projectRequestId)) {
      throw Exception('Only clients with Completed projects are eligible to submit reviews.');
    }

    final review = ClientReviewModel(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      projectRequestId: projectRequestId,
      clientName: clientName.trim(),
      rating: rating.clamp(1, 5),
      writtenFeedback: writtenFeedback.trim(),
      allowPublicDisplay: allowPublicDisplay,
      status: ReviewStatus.pendingApproval, // Creator must review before publication
      createdAt: DateTime.now(),
    );

    _reviews.insert(0, review);
    return review;
  }

  /// Publicly visible approved reviews (only approved + public display permission)
  List<ClientReviewModel> getPublicApprovedReviews() {
    return _reviews
        .where((r) => r.status == ReviewStatus.approved && r.allowPublicDisplay)
        .toList();
  }

  /// Creator moderation actions:
  void approveReview(String reviewId) {
    _updateReviewStatus(reviewId, ReviewStatus.approved);
  }

  void rejectReview(String reviewId) {
    _updateReviewStatus(reviewId, ReviewStatus.rejected);
  }

  void hideReview(String reviewId) {
    _updateReviewStatus(reviewId, ReviewStatus.hidden);
  }

  void deleteReview(String reviewId) {
    _reviews.removeWhere((r) => r.id == reviewId);
  }

  void editReviewContent(String reviewId, String newFeedback, int newRating) {
    final idx = _reviews.indexWhere((r) => r.id == reviewId);
    if (idx != -1) {
      _reviews[idx] = _reviews[idx].copyWith(
        writtenFeedback: newFeedback.trim(),
        rating: newRating.clamp(1, 5),
      );
    }
  }

  void _updateReviewStatus(String reviewId, ReviewStatus status) {
    final idx = _reviews.indexWhere((r) => r.id == reviewId);
    if (idx != -1) {
      _reviews[idx] = _reviews[idx].copyWith(status: status);
    }
  }
}
