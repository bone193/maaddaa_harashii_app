import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../providers/qa_provider.dart';
import 'ask_question_screen.dart';

class QaDraftsScreen extends StatefulWidget {
  const QaDraftsScreen({super.key});

  @override
  State<QaDraftsScreen> createState() => _QaDraftsScreenState();
}

class _QaDraftsScreenState extends State<QaDraftsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<QaProvider>().loadDrafts();
    });
  }

  Future<void> _confirmDelete(String draftId) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('delete')),
        content: Text('Delete this draft?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(loc.translate('cancel'))),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.translate('delete'),
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<QaProvider>().deleteDraft(draftId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final qa = context.watch<QaProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A202C);
    final mutedColor = isDark ? Colors.white60 : Colors.black54;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text(
          loc.translate('qaDraftTitle'),
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<QaProvider>().loadDrafts(),
          ),
        ],
      ),
      body: qa.drafts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_note,
                      size: 64, color: AppColors.primaryGreen),
                  const SizedBox(height: 12),
                  Text(
                    loc.translate('qaDrafts'),
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No saved drafts yet',
                    style: TextStyle(color: mutedColor),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: AppColors.primaryGreen,
              onRefresh: () => context.read<QaProvider>().loadDrafts(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: qa.drafts.length,
                itemBuilder: (_, i) {
                  final draft = qa.drafts[i];
                  final subject = qa.subjects
                      .where((s) => s.id == draft.subjectId)
                      .firstOrNull;

                  String syncStatus;
                  Color syncColor;
                  if (draft.isSyncing) {
                    syncStatus = loc.translate('qaPendingSync');
                    syncColor = Colors.orange;
                  } else if (draft.syncError != null) {
                    syncStatus = 'Sync failed';
                    syncColor = Colors.red;
                  } else {
                    syncStatus = 'Draft';
                    syncColor = Colors.grey;
                  }

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AskQuestionScreen(prefillDraft: draft),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: syncColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  syncStatus,
                                  style: TextStyle(
                                      color: syncColor, fontSize: 11),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 18),
                                onPressed: () => _confirmDelete(draft.id),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            draft.questionText.length > 100
                                ? '${draft.questionText.substring(0, 100)}…'
                                : draft.questionText,
                            style: TextStyle(
                                color: textColor, fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (subject != null)
                                Text(
                                  subject.name,
                                  style: const TextStyle(
                                      color: AppColors.primaryGreen,
                                      fontSize: 12),
                                ),
                              const Spacer(),
                              Text(
                                draft.createdAt
                                    .toLocal()
                                    .toString()
                                    .substring(0, 16),
                                style: TextStyle(
                                    color: mutedColor, fontSize: 11),
                              ),
                            ],
                          ),
                          if (draft.syncError != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              draft.syncError!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 11),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
