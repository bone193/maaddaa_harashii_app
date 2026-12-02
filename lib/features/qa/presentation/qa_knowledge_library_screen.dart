import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../providers/qa_provider.dart';

class QaKnowledgeLibraryScreen extends StatefulWidget {
  const QaKnowledgeLibraryScreen({super.key});

  @override
  State<QaKnowledgeLibraryScreen> createState() =>
      _QaKnowledgeLibraryScreenState();
}

class _QaKnowledgeLibraryScreenState extends State<QaKnowledgeLibraryScreen> {
  final _searchController = TextEditingController();
  String? _selectedSubjectId;
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<QaProvider>().loadKnowledgeLibrary();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final qa = context.watch<QaProvider>();
    final cardBg = AppColors.cardLight;
    final textColor = AppColors.textPrimary(context);
    const mutedColor = Colors.black54;
    final borderColor = Colors.grey.shade200;
    final inputBg = AppColors.surfaceLight;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: Text(
          loc.translate('qaKnowledgeLibrary'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showSearch ? Icons.search_off : Icons.search,
              color: Colors.white,
            ),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                controller: _searchController,
                cursorColor: AppColors.primaryGreen,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: loc.translate('search'),
                  hintStyle: TextStyle(color: mutedColor),
                  filled: true,
                  fillColor: inputBg,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primaryGreen,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      qa.loadKnowledgeLibrary(subjectId: _selectedSubjectId);
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primaryGreen,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (v) => qa.loadKnowledgeLibrary(
                  subjectId: _selectedSubjectId,
                  query: v,
                ),
              ),
            ),
          // Subject filter chips
          if (qa.subjects.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: qa.subjects.length + 1,
                itemBuilder: (_, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(loc.translate('all')),
                        selected: _selectedSubjectId == null,
                        selectedColor: AppColors.primaryGreen.withOpacity(0.15),
                        checkmarkColor: AppColors.primaryGreen,
                        labelStyle: TextStyle(
                          color: _selectedSubjectId == null
                              ? AppColors.primaryGreen
                              : mutedColor,
                          fontSize: 12,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedSubjectId = null);
                          qa.loadKnowledgeLibrary(
                            query: _searchController.text,
                          );
                        },
                      ),
                    );
                  }
                  final s = qa.subjects[i - 1];
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(s.name),
                      selected: _selectedSubjectId == s.id,
                      selectedColor: AppColors.primaryGreen.withOpacity(0.15),
                      checkmarkColor: AppColors.primaryGreen,
                      labelStyle: TextStyle(
                        color: _selectedSubjectId == s.id
                            ? AppColors.primaryGreen
                            : mutedColor,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedSubjectId = s.id);
                        qa.loadKnowledgeLibrary(
                          subjectId: s.id,
                          query: _searchController.text,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: qa.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  )
                : qa.knowledgeLibrary.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.library_books_outlined,
                          size: 64,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          loc.translate('qaKnowledgeLibrary'),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.translate('qaNoPublicQuestions'),
                          style: TextStyle(color: mutedColor, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: AppColors.primaryGreen,
                    onRefresh: () => qa.loadKnowledgeLibrary(
                      subjectId: _selectedSubjectId,
                      query: _searchController.text,
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: qa.knowledgeLibrary.length,
                      itemBuilder: (_, i) {
                        final entry = qa.knowledgeLibrary[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.green.withOpacity(0.4),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.verified,
                                          size: 12,
                                          color: Colors.green,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          loc.translate('qaVerifiedAnswer'),
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(
                                      Icons.share_outlined,
                                      color: mutedColor,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Share coming soon'),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              if (entry.subjectName != null ||
                                  entry.chapter != null) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    if (entry.subjectName != null)
                                      _chip(
                                        entry.subjectName!,
                                        AppColors.primaryGreen,
                                      ),
                                    if (entry.chapter != null)
                                      _chip(entry.chapter!, mutedColor),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 8),
                              _ExpandableText(
                                text: entry.verifiedAnswerText,
                                textColor: textColor,
                                maxLines: 3,
                              ),
                              if (entry.references.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  loc.translate('qaReferences'),
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: entry.references
                                      .map(
                                        (r) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryGreen
                                                .withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            r,
                                            style: const TextStyle(
                                              color: AppColors.primaryGreen,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                entry.verifiedAt.toLocal().toString().substring(
                                  0,
                                  10,
                                ),
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  const _ExpandableText({
    required this.text,
    required this.textColor,
    this.maxLines = 3,
  });

  final String text;
  final Color textColor;
  final int maxLines;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          style: TextStyle(color: widget.textColor, fontSize: 14, height: 1.5),
          maxLines: _expanded ? null : widget.maxLines,
          overflow: _expanded ? null : TextOverflow.ellipsis,
        ),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Text(
            _expanded ? 'Show less' : 'Show more',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
