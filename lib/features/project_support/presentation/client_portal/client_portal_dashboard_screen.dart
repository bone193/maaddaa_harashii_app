import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/project_support_models.dart';
import '../../providers/client_portal_provider.dart';
import '../widgets/client_review_dialog.dart';

class ClientPortalDashboardScreen extends StatefulWidget {
  const ClientPortalDashboardScreen({super.key});

  @override
  State<ClientPortalDashboardScreen> createState() =>
      _ClientPortalDashboardScreenState();
}

class _ClientPortalDashboardScreenState
    extends State<ClientPortalDashboardScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;

    context.read<ClientPortalProvider>().sendMessage(text);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final portalProv = context.watch<ClientPortalProvider>();
    final req = portalProv.currentRequest;

    if (req == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Poortaalii Maamilaa')),
        body: const Center(child: Text('Koodiin seensaa hin argamne.')),
      );
    }

    final isCompleted = req.status == RequestStatus.completed;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Poortaalii Pirojektii Koo',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(
              'Maamila: ${req.clientName}',
              style: const TextStyle(color: Color(0xFFDDF5E6), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
            tooltip: 'Ba\'i (Logout)',
            onPressed: () {
              portalProv.logout();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. PROJECT STATUS OVERVIEW CARD
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                req.projectType,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: req.status.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: req.status.color.withOpacity(0.4)),
                              ),
                              child: Text(
                                loc.translate(req.status.key),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: req.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          req.projectDescription,
                          style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondaryLight),
                        ),
                        const SizedBox(height: 14),

                        // Project Details Grid
                        Wrap(
                          spacing: 16,
                          runSpacing: 10,
                          children: [
                            _buildInfoChip(
                              Icons.calendar_today_rounded,
                              'Yeroo Eegamu',
                              req.expectedDeliveryTime,
                            ),
                            if (req.quotedAmount != null)
                              _buildInfoChip(
                                Icons.payments_outlined,
                                'Gatii Quoted',
                                'ETB ${req.quotedAmount!.toStringAsFixed(0)}',
                              ),
                            _buildInfoChip(
                              Icons.tag_rounded,
                              'Request ID',
                              req.id,
                            ),
                          ],
                        ),

                        // If completed, prompt review
                        if (isCompleted) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, color: AppColors.goldAccent, size: 24),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pirojektiin kun milkaa\'inaan xumurameera!',
                                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
                                      ),
                                      Text(
                                        'Yaada fi sadarkaa (Review) keessan nuuf qoodaa.',
                                        style: TextStyle(fontSize: 11, color: Color(0xFF047857)),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  onPressed: () => ClientReviewDialog.show(
                                    context,
                                    projectRequestId: req.id,
                                    clientName: req.clientName,
                                  ),
                                  child: const Text('Yaada Kenni', style: TextStyle(fontSize: 11.5)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. MILESTONES PROGRESS
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.timeline_rounded, color: AppColors.primary, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Marsaalee Pirojektichaa (Project Milestones)',
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (req.milestones.isEmpty)
                          const Text(
                            'Marsaaleen pirojektii qopheessaan qophaa\'aa jiru.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                          )
                        else
                          ...req.milestones.map((m) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    m.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                    color: m.isCompleted ? AppColors.emeraldGreen : const Color(0xFF94A3B8),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.title,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            decoration: m.isCompleted ? TextDecoration.lineThrough : null,
                                            color: m.isCompleted ? const Color(0xFF64748B) : AppColors.textPrimaryLight,
                                          ),
                                        ),
                                        Text(
                                          '${m.description} • Yeroo: ${m.deadline}',
                                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. SECURE COMMUNICATION & FILE UPDATES
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.forum_rounded, color: AppColors.primary, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Ergaa fi Ragaalee Waljijjiirraa (Direct Updates)',
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Message List
                        ...portalProv.messages.map((msg) {
                          final isMe = !msg.isFromCreator;
                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              constraints: const BoxConstraints(maxWidth: 550),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFFDDF5E6) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isMe ? const Color(0xFFA7F3D0) : const Color(0xFFCBD5E1),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        msg.senderName,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isMe ? AppColors.primary : const Color(0xFF334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    msg.message,
                                    style: const TextStyle(fontSize: 12.5, height: 1.35),
                                  ),
                                  if (msg.fileAttachmentUrls.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      children: msg.fileAttachmentUrls.map((url) {
                                        return ActionChip(
                                          avatar: const Icon(Icons.attachment_rounded, size: 14),
                                          label: const Text('Ragaa Buufadhu (Download)', style: TextStyle(fontSize: 10.5)),
                                          onPressed: () {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Faayila buufachuuf: $url')),
                                            );
                                          },
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),

                        const SizedBox(height: 12),
                        // Send input
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                decoration: InputDecoration(
                                  hintText: 'Gaaffii ykn yaada qopheessaaf barreessaa...',
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                ),
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                              onPressed: _sendMessage,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF64748B)),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }
}
