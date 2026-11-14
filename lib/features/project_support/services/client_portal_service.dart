import '../../../core/models/project_support_models.dart';

class ClientPortalService {
  static final ClientPortalService _instance = ClientPortalService._internal();
  factory ClientPortalService() => _instance;
  ClientPortalService._internal() {
    _initializeDemoMessages();
  }

  final Map<String, List<ClientPortalUpdateModel>> _messagesByRequestId = {};

  void _initializeDemoMessages() {
    final now = DateTime.now();
    _messagesByRequestId['req_001'] = [
      ClientPortalUpdateModel(
        id: 'msg_01',
        projectRequestId: 'req_001',
        senderName: 'Qopheessaa Pirojektii',
        isFromCreator: true,
        message: 'Baga nagaan dhuftan! Pirojektiin keessan milkaa\'inaan xumurameera. Ragaalee gabaasaa fi APK armaan gadii buufachuu dandeessu.',
        fileAttachmentUrls: ['https://example.com/build/release-v1.apk', 'https://example.com/docs/handover.pdf'],
        sentAt: now.subtract(const Duration(days: 5)),
      ),
      ClientPortalUpdateModel(
        id: 'msg_02',
        projectRequestId: 'req_001',
        senderName: 'Abdulsalam Jibriil',
        isFromCreator: false,
        message: 'Galatoomaa, hojichi baay\'ee nu gammachiiseera. Dabalataan darsiilee haaraa dabaluuf wal qunnamna.',
        sentAt: now.subtract(const Duration(days: 4)),
      ),
    ];

    _messagesByRequestId['req_002'] = [
      ClientPortalUpdateModel(
        id: 'msg_03',
        projectRequestId: 'req_002',
        senderName: 'Qopheessaa Pirojektii',
        isFromCreator: true,
        message: 'Milestone 1 (UI Design) xumurameera. Marsaa 2ffaa kan Database & Booking eegalleerra.',
        fileAttachmentUrls: ['https://example.com/designs/figma_v1.png'],
        sentAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  /// Get messages strictly for the given project request
  List<ClientPortalUpdateModel> getMessages(String requestId) {
    return List.unmodifiable(_messagesByRequestId[requestId] ?? []);
  }

  /// Send message in client portal (from client or creator)
  Future<ClientPortalUpdateModel> sendMessage({
    required String requestId,
    required String senderName,
    required bool isFromCreator,
    required String message,
    List<String> fileAttachmentUrls = const [],
  }) async {
    final update = ClientPortalUpdateModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      projectRequestId: requestId,
      senderName: senderName.trim(),
      isFromCreator: isFromCreator,
      message: message.trim(),
      fileAttachmentUrls: fileAttachmentUrls,
      sentAt: DateTime.now(),
    );

    _messagesByRequestId.putIfAbsent(requestId, () => []).add(update);
    return update;
  }
}
