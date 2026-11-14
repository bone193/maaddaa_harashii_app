enum ContentBlockType {
  heading,
  afaanOromooParagraph,
  arabicRtlParagraph,
  arabicHighlightedQuotation,
  quranReference,
  hadithReference,
  translationOrExplanation,
  bulletList,
  numberedList,
  bookSourceReference,
}

class ContentBlockModel {
  final ContentBlockType type;
  final String text;
  final String? arabicText;
  final String? translationText;
  final String? sourceName;
  final String? pageOrReference;
  final List<String> items;

  const ContentBlockModel({
    required this.type,
    required this.text,
    this.arabicText,
    this.translationText,
    this.sourceName,
    this.pageOrReference,
    this.items = const [],
  });

  factory ContentBlockModel.heading(String title) {
    return ContentBlockModel(
      type: ContentBlockType.heading,
      text: title,
    );
  }

  factory ContentBlockModel.afaanOromoo(String paragraph) {
    return ContentBlockModel(
      type: ContentBlockType.afaanOromooParagraph,
      text: paragraph,
    );
  }

  factory ContentBlockModel.arabicRtl(String arabic) {
    return ContentBlockModel(
      type: ContentBlockType.arabicRtlParagraph,
      text: arabic,
      arabicText: arabic,
    );
  }

  factory ContentBlockModel.arabicHighlighted({
    required String arabic,
    String? translation,
    String? reference,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.arabicHighlightedQuotation,
      text: arabic,
      arabicText: arabic,
      translationText: translation,
      pageOrReference: reference,
    );
  }

  factory ContentBlockModel.quran({
    required String arabicVerse,
    required String translation,
    required String surahAndAyah,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.quranReference,
      text: arabicVerse,
      arabicText: arabicVerse,
      translationText: translation,
      sourceName: 'Qur\'aana Suuraa',
      pageOrReference: surahAndAyah,
    );
  }

  factory ContentBlockModel.quranReference({
    required String surahName,
    required String ayahNumber,
    required String arabicAyah,
    required String translation,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.quranReference,
      text: arabicAyah,
      arabicText: arabicAyah,
      translationText: translation,
      sourceName: surahName,
      pageOrReference: ayahNumber,
    );
  }

  factory ContentBlockModel.hadith({
    required String arabicText,
    required String translation,
    required String narratorAndSource,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.hadithReference,
      text: arabicText,
      arabicText: arabicText,
      translationText: translation,
      sourceName: narratorAndSource,
    );
  }

  factory ContentBlockModel.hadithReference({
    required String narrator,
    required String hadithArabic,
    required String hadithTranslation,
    required String referenceBook,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.hadithReference,
      text: hadithArabic,
      arabicText: hadithArabic,
      translationText: hadithTranslation,
      sourceName: narrator,
      pageOrReference: referenceBook,
    );
  }

  factory ContentBlockModel.bulletList(List<String> listItems) {
    return ContentBlockModel(
      type: ContentBlockType.bulletList,
      text: '',
      items: listItems,
    );
  }

  factory ContentBlockModel.numberedList(List<String> listItems) {
    return ContentBlockModel(
      type: ContentBlockType.numberedList,
      text: '',
      items: listItems,
    );
  }

  factory ContentBlockModel.sourceRef({
    required String bookTitle,
    required String authorOrPage,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.bookSourceReference,
      text: bookTitle,
      sourceName: bookTitle,
      pageOrReference: authorOrPage,
    );
  }

  factory ContentBlockModel.bookSource({
    required String bookTitle,
    required String author,
    required String editionOrPage,
  }) {
    return ContentBlockModel(
      type: ContentBlockType.bookSourceReference,
      text: bookTitle,
      sourceName: '$bookTitle ($author)',
      pageOrReference: editionOrPage,
    );
  }

  factory ContentBlockModel.fromJson(Map<String, dynamic> json) {
    return ContentBlockModel(
      type: ContentBlockType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ContentBlockType.afaanOromooParagraph,
      ),
      text: json['text'] as String? ?? '',
      arabicText: json['arabic_text'] as String?,
      translationText: json['translation_text'] as String?,
      sourceName: json['source_name'] as String?,
      pageOrReference: json['page_or_reference'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'text': text,
      if (arabicText != null) 'arabic_text': arabicText,
      if (translationText != null) 'translation_text': translationText,
      if (sourceName != null) 'source_name': sourceName,
      if (pageOrReference != null) 'page_or_reference': pageOrReference,
      if (items.isNotEmpty) 'items': items,
    };
  }
}
