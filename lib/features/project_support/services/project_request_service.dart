import 'dart:math';
import '../../../core/models/project_support_models.dart';

class ProjectRequestService {
  static final ProjectRequestService _instance = ProjectRequestService._internal();
  factory ProjectRequestService() => _instance;
  ProjectRequestService._internal() {
    _initializeDemoRequests();
  }

  final List<ProjectRequestModel> _requests = [];

  List<ProjectRequestModel> get allRequests => List.unmodifiable(_requests);

  void _initializeDemoRequests() {
    if (_requests.isNotEmpty) return;
    final now = DateTime.now();

    // 1. Completed Project (Eligible for Review!)
    _requests.add(
      ProjectRequestModel(
        id: 'req_001',
        clientName: 'Abdulsalam Jibriil',
        clientEmail: 'abdulsalam@example.com',
        clientPhone: '+251911334455',
        projectType: 'Mobile Application Development',
        projectDescription: 'Appilikeeshinii barnoota Qur\'aanaa daa\'immaniif qophaa\'u.',
        expectedDeliveryTime: 'Ji\'a 2 keessatti',
        budget: 'ETB 45,000',
        desiredFeatures: 'Audio playback, Quiz, Badges',
        status: RequestStatus.completed,
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now.subtract(const Duration(days: 5)),
        quotedAmount: 45000,
        isPortalInvited: true,
        portalAccessCode: 'PORTAL-9821',
        portalInvitedAt: now.subtract(const Duration(days: 58)),
        milestones: [
          ProjectMilestoneModel(
            id: 'm1',
            title: 'Wixinee & UI Figma',
            description: 'Dizaayinii guutuu xumuruu',
            deadline: 'Guyyaa 15',
            isCompleted: true,
            completedAt: now.subtract(const Duration(days: 45)),
          ),
          ProjectMilestoneModel(
            id: 'm2',
            title: 'Flutter Coding & Audio Sync',
            description: 'Koodingii fi sagalee wal simsiisuu',
            deadline: 'Guyyaa 30',
            isCompleted: true,
            completedAt: now.subtract(const Duration(days: 15)),
          ),
          ProjectMilestoneModel(
            id: 'm3',
            title: 'Testing & Store Release',
            description: 'Qorannoo fi gabaasa dhumaa',
            deadline: 'Guyyaa 10',
            isCompleted: true,
            completedAt: now.subtract(const Duration(days: 5)),
          ),
        ],
      ),
    );

    // 2. In Progress Project
    _requests.add(
      ProjectRequestModel(
        id: 'req_002',
        clientName: 'Dr. Mukhtar Hassen',
        clientEmail: 'mukhtar@clinic.edu',
        clientPhone: '+251922445566',
        projectType: 'Website Development',
        projectDescription: 'Weebsaayitii kilinika fayyaa fi beellama online qabsiisu.',
        expectedDeliveryTime: 'Ji\'a 1 keessatti',
        budget: null, // Optional budget demonstrated!
        desiredFeatures: 'Doctor booking, SMS notification, Patient portal',
        status: RequestStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 2)),
        quotedAmount: 32000,
        isPortalInvited: true,
        portalAccessCode: 'PORTAL-4432',
        portalInvitedAt: now.subtract(const Duration(days: 18)),
        milestones: [
          ProjectMilestoneModel(
            id: 'm21',
            title: 'Dizaayinii Weebsaayitii',
            description: 'Responsive web templates',
            deadline: 'Guyyaa 10',
            isCompleted: true,
            completedAt: now.subtract(const Duration(days: 10)),
          ),
          ProjectMilestoneModel(
            id: 'm22',
            title: 'Booking Backend & Supabase',
            description: 'Sirna beellama qabsiisuu',
            deadline: 'Guyyaa 15',
            isCompleted: false,
          ),
        ],
      ),
    );

    // 3. New Request
    _requests.add(
      ProjectRequestModel(
        id: 'req_003',
        clientName: 'Fatima Mohammed',
        clientEmail: 'fatima@fashion.com',
        clientPhone: '+251933556677',
        projectType: 'UI/UX Design',
        projectDescription: 'Dizaayinii daldala uffataa fi meeshaalee aadaa Oromoo.',
        expectedDeliveryTime: 'Torban 3 keessatti',
        budget: 'ETB 20,000',
        desiredFeatures: 'Modern clean look, Dark/Light mode',
        status: RequestStatus.newRequest,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    );
  }

  /// Client submits new project request (budget is optional)
  Future<ProjectRequestModel> submitRequest({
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
    final newReq = ProjectRequestModel(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      clientName: clientName.trim(),
      clientEmail: clientEmail.trim(),
      clientPhone: clientPhone.trim(),
      projectType: projectType,
      projectDescription: projectDescription.trim(),
      expectedDeliveryTime: expectedDeliveryTime,
      budget: budget?.trim().isNotEmpty == true ? budget!.trim() : null,
      desiredFeatures: desiredFeatures.trim(),
      additionalInfo: additionalInfo.trim(),
      status: RequestStatus.newRequest,
      createdAt: DateTime.now(),
    );

    _requests.insert(0, newReq);
    return newReq;
  }

  /// Creator updates request status
  Future<bool> updateRequestStatus({
    required String requestId,
    required RequestStatus newStatus,
    String? quotationNotes,
    double? quotedAmount,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return false;

    _requests[idx] = _requests[idx].copyWith(
      status: newStatus,
      quotationNotes: quotationNotes,
      quotedAmount: quotedAmount,
      updatedAt: DateTime.now(),
    );
    return true;
  }

  /// Creator invites client to private Client Portal
  Future<String> inviteClientToPortal(String requestId) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) throw Exception('Request not found');

    final code = 'PORTAL-${1000 + Random().nextInt(9000)}';
    _requests[idx] = _requests[idx].copyWith(
      isPortalInvited: true,
      portalAccessCode: code,
      portalInvitedAt: DateTime.now(),
    );
    return code;
  }

  /// Strict Client Portal Authentication: Access code verification
  /// Guarantees strict client tenant isolation: returns ONLY the matching request!
  ProjectRequestModel? authenticatePortalClient({
    required String emailOrPhone,
    required String accessCode,
  }) {
    final cleanInput = emailOrPhone.trim().toLowerCase();
    final cleanCode = accessCode.trim().toUpperCase();

    for (final r in _requests) {
      if (!r.isPortalInvited || r.portalAccessCode == null) continue;
      final codeMatches = r.portalAccessCode!.toUpperCase() == cleanCode;
      final identityMatches = r.clientEmail.toLowerCase() == cleanInput ||
          r.clientPhone.replaceAll(' ', '') == cleanInput.replaceAll(' ', '');

      if (codeMatches && identityMatches) {
        return r;
      }
    }
    return null;
  }

  /// Get request by ID
  ProjectRequestModel? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}
