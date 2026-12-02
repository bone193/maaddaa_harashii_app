import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:typed_data';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/content_block_model.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/lesson_model.dart';
import 'lesson_media_upload_rules.dart';

class SecureLessonResult {
  final bool isSuccess;
  final bool isLocked;
  final String? errorMessage;
  final LessonModel? lesson;

  const SecureLessonResult({
    required this.isSuccess,
    this.isLocked = false,
    this.errorMessage,
    this.lesson,
  });

  factory SecureLessonResult.success(LessonModel lesson) =>
      SecureLessonResult(isSuccess: true, lesson: lesson);

  factory SecureLessonResult.locked(
    String message,
    LessonModel redactedLesson,
  ) => SecureLessonResult(
    isSuccess: false,
    isLocked: true,
    errorMessage: message,
    lesson: redactedLesson,
  );

  factory SecureLessonResult.failure(String message) =>
      SecureLessonResult(isSuccess: false, errorMessage: message);

  /// Backend/configuration failures fail closed without pretending the lesson
  /// was authorized. The UI can render this as a locked/unavailable state.
  factory SecureLessonResult.unavailable(String message) => SecureLessonResult(
    isSuccess: false,
    isLocked: true,
    errorMessage: message,
  );
}

class AcademicService {
  SupabaseClient? get _client => SupabaseConfig.client;

  // Static demo levels for offline / development
  static final List<AcademicLevelModel> _demoLevels = [
    const AcademicLevelModel(
      id: 'al_01',
      name: 'Sadarkaa 1ffaa - Bu\'uura (Foundation Level)',
      code: 'LEVEL_1',
      description: 'Barattoota haaraa fi bu\'uura amantii baratan hundaaf.',
      isActive: true,
      displayOrder: 1,
    ),
    const AcademicLevelModel(
      id: 'al_02',
      name: 'Sadarkaa 2ffaa - Giddu-galeessa (Intermediate Level)',
      code: 'LEVEL_2',
      description: 'Fiqhii fi aqiidaa bal\'inaan barachuu.',
      isActive: true,
      displayOrder: 2,
    ),
    const AcademicLevelModel(
      id: 'al_03',
      name: 'Sadarkaa 3ffaa - Olaanaa (Advanced Sharia & Hadith)',
      code: 'LEVEL_3',
      description: 'Kitaabota gurguddoo fi seera Islaamaa gadi fageenyaan.',
      isActive: true,
      displayOrder: 3,
    ),
    const AcademicLevelModel(
      id: 'al_04',
      name: 'Waliigala - Barnoota Idilee (General)',
      code: 'LEVEL_GENERAL',
      description: 'Gorsa fi darsiiwwan waliigalaa.',
      isActive: true,
      displayOrder: 4,
    ),
  ];

  // Static demo courses & structured multi-resource lessons
  static final List<CourseModel> _demoCourses = [
    CourseModel(
      id: 'c_01',
      academicLevelId: 'al_01',
      title: 'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
      instructor: 'Sheikh Dawid Mohammed Shune',
      description: 'Bu\'uuraalee amantii Islaamaa sadan: Rabbii kee beekuu, Diin kee beekuu, fi Nabiyyii kee beekuu ragaa wajjin.',
      academicYear: '2026/2027',
      monthIndex: 1,
      category: 'Aqiidaa',
      isProtected: true,
      isActive: true,
      totalMonths: 10,
      availableMonths: const [1, 2, 3],
      lessons: [
        // MONTH 1, LESSON 1: All 4 formats available (Text, PDF, Audio, Video)
        LessonModel(
          id: 'l_01_1',
          courseId: 'c_01',
          title: 'Darsii 1: [DEMO] Seensa fi Qabxiilee Dirqamaa Afur',
          description: 'Barbaachisummaa beekumsa amantii fi qabxii afran hunda irratti dirqama ta\'e.',
          monthNumber: 1,
          lessonNumber: 1,
          contentType: LessonContentType.text,
          storagePath: 'https://audio.maaddaaharashii.org/aqidah/lesson1.mp3',
          duration: '28:40',
          publicationStatus: PublicationStatus.published,
          accessLevel: LessonAccessLevel.publicFree,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: true,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/usul_sadan_d1.pdf',
          pdfPageCount: 4,
          pdfFileSize: '1.2 MB',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson1.mp3',
          audioFileSize: '16.4 MB',
          videoStorageUrl:
              'https://video.maaddaaharashii.org/aqidah/lesson1_video.mp4',
          videoDuration: '15:20',
          videoFileSize: '48.5 MB',
          isDownloaded: true,
          textBlocks: [
            ContentBlockModel.heading('Bismillaahir Rahmaanir Rahiim'),
            ContentBlockModel.afaanOromoo(
              'Kitaabni kun "Usuul As-Salaasah" (Bu\'uuraalee Sadan) jedhama. Sheikhul Islaam Muhammad Ibn Abdil Wahhab (Rabbiin isa haa mararfatu) kan qopheessedha. Darsiin kun seensa bal\'aa fi qabxiilee gurguddoo amantii ibsa.',
            ),
            ContentBlockModel.arabicRtl(
              'اعْلَمْ رَحِمَكَ اللهُ أَنَّهُ يَجِبُ عَلَيْنَا تَعَلُّمُ أَرْبَعِ مَسَائِلَ: الْأُولَى: الْعِلْمُ، الثَّانِيَةُ: الْعَمَلُ بِهِ، الثَّالِثَةُ: الدَّعْوَةُ إِلَيْهِ، الرَّابِعَةُ: الصَّبْرُ عَلَى الْأَذَى فِيهِ.',
            ),
            ContentBlockModel.afaanOromoo(
              'Hiikkaan isaa: Rabbiin si haa mararfatuu beeki! Qabxiilee afran kana barachuun hunda keenya irratti waajib (dirqama):',
            ),
            ContentBlockModel.bulletList([
              'Qabxii 1ffaa — Al-Ilm: Rabbii kee beekuu, Nabiyyii kee (SAW) beekuu, fi Diin Islaamaa ragaa wajjin beekuu.',
              'Qabxii 2ffaa — Al-Amal: Beekumsa baratan saniin hojjechuu fi qabatamaan jireenya keessatti mul\'isuu.',
              'Qabxii 3ffaa — Ad-Da\'wah: Wanta baratan sanitti namoota biroo yaamuu fi barsiisuu.',
              'Qabxii 4ffaa — As-Sabr: Rakkinaa fi gufuuwwan karaa kana keessatti nama mudatan irratti obsuu.',
            ]),
            ContentBlockModel.quranReference(
              surahName: 'Suurat Al-Asr (Akkuma Qur\'aana keessatti ibsame)',
              ayahNumber: '1 - 3',
              arabicAyah: 'وَالْعَصْرِ ﴿١﴾ إِنَّ الْإِنسَانَ لَفِي خُسْرٍ ﴿٢﴾ إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ ﴿٣﴾',
              translation: 'Yeroon nan kakadha! Dhugumatti ilmi namaa hundi hoonga\'aa keessa jira. Warra amananii, toltuu hojjetanii, haqa walii dhaamanii fi obsa waliif dhaaman malee.',
            ),
            ContentBlockModel.bookSource(
              bookTitle: 'Kitaaba Usuul As-Salaasah',
              author: 'Sheikhul Islaam Muhammad Ibn Abdil Wahhab',
              editionOrPage: 'Fuula 3-5 (Qajeelcha Maaddaa Haraashii)',
            ),
          ],
        ),
        // MONTH 1, LESSON 2: Text, Audio, PDF
        LessonModel(
          id: 'l_01_2',
          courseId: 'c_01',
          title: 'Darsii 2: [DEMO] Qabxii 1ffaa: Al-Ilm (Ragaalee Beekumsaa)',
          description: 'Beekumsa jechuun maal akka ta\'e fi ragaalee amantii.',
          monthNumber: 1,
          lessonNumber: 2,
          contentType: LessonContentType.audio,
          duration: '32:15',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: false,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/usul_sadan_d2.pdf',
          pdfPageCount: 3,
          pdfFileSize: '980 KB',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson2.mp3',
          audioFileSize: '18.2 MB',
          textBlocks: [
            ContentBlockModel.heading('Beekumsa (Al-Ilm) Barbaaduu'),
            ContentBlockModel.afaanOromoo(
              'Beekumsi duraan dursa waan hundaati. Namni osoo hin beekin hojjete faayidaa mannaa miidhaan isaa caala.',
            ),
            ContentBlockModel.arabicRtl(
              'قَالَ الْبُخَارِيُّ رَحِمَهُ اللهُ: بَابُ الْعِلْمِ قَبْلَ الْقَوْلِ وَالْعَمَلِ، وَالدَّلِيلُ قَوْلُهُ تَعَالَى: ﴿فَاعْلَمْ أَنَّهُ لَا إِلَٰهَ إِلَّا اللَّهُ وَاسْتَغْفِرْ لِذَنبِكَ﴾ [محمد: ١٩].',
            ),
            ContentBlockModel.afaanOromoo(
              'Imaamu Al-Bukhaariin (Rabbi isa haa mararfatu) kitaaba isaa keessatti: "Kutaa: Dubbii fi hojii duratti beekumsa dura buusuu" jedhan. Ragaan jecha Rabbii olta\'eeti: "Beeki dhugaan gabbartamuu qabu Rabbi malee hin jiru, dilii keetiifis araarama kadhadhu" (Suuraa Muhammad: 19).',
            ),
            ContentBlockModel.hadithReference(
              narrator: 'Mu\'aawiyaa Ibn Abii Sufyaan (RA)',
              hadithArabic:
                  'مَنْ يُرِدِ اللَّهُ بِهِ خَيْرًا يُفَقِّهْهُ فِي الدِّينِ',
              hadithTranslation: 'Namni Rabbiin khayrii isaaf fedhe, amantii keessatti hubannoo bal\'aa isaaf kenna.',
              referenceBook: 'Sahih Al-Bukhari (71) fi Muslim (1037)',
            ),
          ],
        ),
        // MONTH 1, LESSON 3: Audio, Video, PDF (No text)
        LessonModel(
          id: 'l_01_3',
          courseId: 'c_01',
          title: 'Darsii 3: [DEMO] Qabxii 2ffaa fi 3ffaa: Al-Amal wal-Da\'wah',
          description: 'Hojii fi gara dhugaatti namoota yaamuu.',
          monthNumber: 1,
          lessonNumber: 3,
          contentType: LessonContentType.video,
          duration: '35:00',
          publicationStatus: PublicationStatus.published,
          hasText: false,
          hasPdf: true,
          hasAudio: true,
          hasVideo: true,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/usul_sadan_d3.pdf',
          pdfPageCount: 6,
          pdfFileSize: '1.8 MB',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson3.mp3',
          audioFileSize: '20.1 MB',
          videoStorageUrl:
              'https://video.maaddaaharashii.org/aqidah/lesson3_video.mp4',
          videoDuration: '35:00',
          videoFileSize: '95.0 MB',
        ),
        // MONTH 2, LESSON 1: Text, Audio, PDF
        LessonModel(
          id: 'l_01_4',
          courseId: 'c_01',
          title: 'Darsii 4: [DEMO] Bu\'uura 1ffaa: Rabbii Kee Beekuu (Ma\'rifatullah)',
          description: 'Rabbii olta\'aa maqaalee fi sifaata Isaan beekuu.',
          monthNumber: 2,
          lessonNumber: 1,
          contentType: LessonContentType.audio,
          duration: '38:10',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: false,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/usul_sadan_m2_d1.pdf',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson4.mp3',
          audioFileSize: '22.0 MB',
          textBlocks: [
            ContentBlockModel.heading('Rabbii Kee Akkamitti Beekta?'),
            ContentBlockModel.arabicRtl(
              'فَإِذَا قِيلَ لَكَ: مَنْ رَبُّكَ؟ فَقُلْ: رَبِّيَ اللهُ الَّذِي رَبَّانِي وَرَبَّى جَمِيعَ الْعَالَمِينَ بِنِعَمِهِ، وَهُوَ مَعْبُودِي لَيْسَ لِي مَعْبُودٌ سِوَاهُ.',
            ),
            ContentBlockModel.afaanOromoo(
              'Yoo "Rabbiin kee eenyu?" jedhamte, deebiin kee: "Rabbiin koo isa ni\'imaa isaatiin na guddisee fi uumama hunda qananiiseedha. Inni gabbartamaa kooti, Isaa malee gabbartamni biraa naaf hin jiru."',
            ),
          ],
        ),
        // MONTH 2, LESSON 2: Audio, Video
        LessonModel(
          id: 'l_01_5',
          courseId: 'c_01',
          title: 'Darsii 5: [DEMO] Mallattoolee fi Uumamaalee Rabbii',
          description:
              'Halkan, guyyaa, aduu, ji\'a fi uumamaalee samii fi dachee.',
          monthNumber: 2,
          lessonNumber: 2,
          contentType: LessonContentType.video,
          duration: '29:30',
          publicationStatus: PublicationStatus.published,
          hasText: false,
          hasPdf: false,
          hasAudio: true,
          hasVideo: true,
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson5.mp3',
          videoStorageUrl:
              'https://video.maaddaaharashii.org/aqidah/lesson5_video.mp4',
        ),
        // MONTH 3, LESSON 1: Text, Audio, PDF
        LessonModel(
          id: 'l_01_6',
          courseId: 'c_01',
          title: 'Darsii 6: [DEMO] Qoodama Ibaadaa fi Tawhiida',
          description: 'Du\'aa\'ii, sodaachuun, kajeeluun, fi tawakkulli hundi Rabbii qofaaf.',
          monthNumber: 3,
          lessonNumber: 1,
          contentType: LessonContentType.text,
          duration: '31:00',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: false,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/usul_sadan_m3_d1.pdf',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/aqidah/lesson6.mp3',
          textBlocks: [
            ContentBlockModel.heading('Ibaadaan Hundi Rabbii Qofaaf Ta\'uu'),
            ContentBlockModel.arabicRtl(
              'وَأَنَّ الْمَسَاجِدَ لِلَّهِ فَلَا تَدْعُوا مَعَ اللَّهِ أَحَدًا',
            ),
            ContentBlockModel.afaanOromoo(
              'Masjiidonni hundi kan Rabbiiti, kanaafuu Rabbii wajjin eenyuyyuu hin yaaminaa hin gabbarinaa! (Suuraa Al-Jinn: 18).',
            ),
          ],
        ),
      ],
    ),
    CourseModel(
      id: 'c_02',
      academicLevelId: 'al_01',
      title: 'Fiqhii: Safiinatu An-Najaa (Qulqullina fi Salaata)',
      instructor: 'Sheikh Dawid Mohammed Shune',
      description: 'Seerota bu\'uuraa wudhuu, dhiqannaa, qulqullinaa (Tahaarah), fi salaata haala sirriin raawwachuu.',
      academicYear: '2026/2027',
      monthIndex: 1,
      category: 'Fiqhii',
      isProtected: true,
      isActive: true,
      totalMonths: 10,
      availableMonths: const [1, 2],
      lessons: [
        // MONTH 1, LESSON 1: All 4 formats available (Text, PDF, Audio, Video)
        LessonModel(
          id: 'l_02_1',
          courseId: 'c_02',
          title: 'Darsii 1: [DEMO] Utubaalee Islaamaa fi Iimaanaa',
          description:
              'Seensa kitaaba Safiinaa, arkaanul Islaam fi arkaanul Iimaan.',
          monthNumber: 1,
          lessonNumber: 1,
          contentType: LessonContentType.text,
          duration: '26:50',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: true,
          pdfStorageUrl: 'https://files.maaddaaharashii.org/docs/safina_d1.pdf',
          pdfPageCount: 3,
          pdfFileSize: '850 KB',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/fiqh/safina_lesson1.mp3',
          audioFileSize: '15.3 MB',
          videoStorageUrl:
              'https://video.maaddaaharashii.org/fiqh/safina_lesson1_video.mp4',
          videoDuration: '18:30',
          videoFileSize: '54.0 MB',
          textBlocks: [
            ContentBlockModel.heading('Seensa Kitaaba Safiinatu An-Najaa'),
            ContentBlockModel.afaanOromoo(
              'Kitaabni kun mataduree "Safiinatu An-Najaa fiimaa yajibu ala al-abdi li-Mawlaah" (Wabii Badhaadhadhummaa Wanta Gabrichi Gooftaa Isaatiif Raawwachuun Dirqama Ta\'e Keessatti) jedhamuun beekama.',
            ),
            ContentBlockModel.arabicRtl(
              'فَصْلٌ: أَرْكَانُ الْإِسْلَامِ خَمْسَةٌ: شَهَادَةُ أَنْ لَا إِلٰهَ إِلَّا اللهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللهِ، وَإِقَامُ الصَّلَاةِ، وَإِيتَاءُ الزَّكَاةِ، وَصَوْمُ رَمَضَانَ، وَحَجُّ الْبَيْتِ مَنِ اسْتَطَاعَ إِلَيْهِ سَبِيلًا.',
            ),
            ContentBlockModel.afaanOromoo(
              'Utubaaleen Islaamaa shan: \n1. Lailaha illallah Muhammadur Rasulullah jechuun ragaa ba\'uu\n2. Salaata dhaabuu\n3. Zakaa kennuu\n4. Soomana Ramadaanaa soomuu\n5. Mana Rabbii (Hajjii) godhuu nama danda\'eef.',
            ),
            ContentBlockModel.hadithReference(
              narrator: 'Abdullah Ibn Umar (RA)',
              hadithArabic: 'بُنِيَ الْإِسْلَامُ عَلَى خَمْسٍ...',
              hadithTranslation:
                  'Islaamni bu\'uuraalee shan irratti ijaarame...',
              referenceBook: 'Sahih Al-Bukhari (8) fi Sahih Muslim (16)',
            ),
          ],
        ),
        // MONTH 1, LESSON 2: Text, Audio, Video
        LessonModel(
          id: 'l_02_2',
          courseId: 'c_02',
          title: 'Darsii 2: [DEMO] Akkaataa Wudhuu fi Fardiiwwan Isaa Ja\'an',
          description: 'Fardiiwwan wudhuu akka mazhaba Shaafi\'iitti.',
          monthNumber: 1,
          lessonNumber: 2,
          contentType: LessonContentType.video,
          duration: '31:15',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: false,
          hasAudio: true,
          hasVideo: true,
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/fiqh/safina_lesson2.mp3',
          videoStorageUrl:
              'https://video.maaddaaharashii.org/fiqh/wudhu_guide.mp4',
          videoDuration: '24:00',
          textBlocks: [
            ContentBlockModel.heading(
              'Fardiiwwan Wudhuu Ja\'an (Furudul Wudhuu)',
            ),
            ContentBlockModel.arabicRtl(
              'فُصُولُ الْوُضُوءِ سِتَّةٌ: الْأَوَّلُ: النِّيَّةُ عِنْدَ غَسْلِ الْوَجْهِ، الثَّانِي: غَسْلُ الْوَجْهِ، الثَّالِثُ: غَسْلُ الْيَدَيْنِ مَعَ الْمِرْفَقَيْنِ، الرَّابِعُ: مَسْحُ بَعْضِ الرَّأْسِ، الْخَامِسُ: غَسْلُ الرِّجْلَيْنِ مَعَ الْكَعْبَيْنِ، السَّادِسُ: التَّرْتِيبُ.',
            ),
            ContentBlockModel.bulletList([
              '1. Niyyaa (yeroo fuula dhiqan garaatti qabachuu)',
              '2. Fuula guutuu dhiqachuu',
              '3. Harka lamaan ciqilee wajjin dhiqachuu',
              '4. Mataa irraa muraasa haquu (mas-hii godhuu)',
              '5. Miila lamaan kookkewwan wajjin dhiqachuu',
              '6. Tartiiba eeguu (akkuma qajeelfametti tokko tokkoon hojjechuu)',
            ]),
          ],
        ),
        // MONTH 2, LESSON 1: Audio, PDF, Text
        LessonModel(
          id: 'l_02_3',
          courseId: 'c_02',
          title: 'Darsii 3: [DEMO] Waan Wudhuu Balleessan (Nawaaqidul Wudhuu)',
          description: 'Wanta wudhuu namaa cabsanii fi deebisanii dhiqachuu dirqama godhan.',
          monthNumber: 2,
          lessonNumber: 1,
          contentType: LessonContentType.audio,
          duration: '27:40',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: false,
          pdfStorageUrl:
              'https://files.maaddaaharashii.org/docs/safina_m2_d1.pdf',
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/fiqh/safina_lesson3.mp3',
          textBlocks: [
            ContentBlockModel.heading('Wanta Wudhuu Balleessan Afran'),
            ContentBlockModel.afaanOromoo(
              'Wanti wudhuu balleessu afuri: \n1. Karaa lamaan (duraa fi duubaa) waanti bahe kamiyyuu\n2. Sammuun baduu (hirriba rafuu ykn fayyaa dhabuun)\n3. Gogaan dhiiraa fi dubartii ajnabiyyaa wal tuquu\n4. Qaama saalaa qullaa harkaatiin tuquu.',
            ),
          ],
        ),
      ],
    ),
    CourseModel(
      id: 'c_03',
      academicLevelId: 'al_02',
      title: 'Siiraa fi Akhlaaqa Islaamaa (Year 2)',
      instructor: 'Sheikh Dawid Mohammed Shune',
      description: 'Seenaa dhalootaa fi jireenya Nabiyyii (SAW) fi amala gaarii horachuu.',
      academicYear: '2026/2027',
      monthIndex: 1,
      category: 'Siiraa',
      isProtected: true,
      isActive: true,
      totalMonths: 10,
      availableMonths: const [1],
      lessons: [
        LessonModel(
          id: 'l_03_1',
          courseId: 'c_03',
          title: 'Darsii 1: [DEMO] Haala Addunyaa Dhaloota Nabiyyiin Duraa',
          description: 'Jahiliyyaa fi haala ummata Arabootaa dhaloota Nabiyyiin dura turan.',
          monthNumber: 1,
          lessonNumber: 1,
          contentType: LessonContentType.audio,
          duration: '34:00',
          publicationStatus: PublicationStatus.published,
          hasText: true,
          hasPdf: true,
          hasAudio: true,
          hasVideo: false,
          audioStorageUrl:
              'https://audio.maaddaaharashii.org/seerah/lesson1.mp3',
          pdfStorageUrl: 'https://files.maaddaaharashii.org/docs/seerah_d1.pdf',
          textBlocks: [
            ContentBlockModel.heading('Addunyaan Dukkana Keessa Turte'),
            ContentBlockModel.afaanOromoo(
              'Osoo Nabiyyiin (SAW) hin ergamin dura addunyaan dukkana keessa turte. Shirkiin, cunqursaan, fi gidiramuun bakka hunda wal gahee ture. Rabbiin Nabiyyii (SAW) rahmata godhee addunyaaf erge.',
            ),
          ],
        ),
      ],
    ),
  ];

  /// Fetch active academic levels from Supabase. Local fixtures require an
  /// explicit debug/test opt-in and are never an authorization source.
  Future<List<AcademicLevelModel>> fetchAcademicLevels() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return SupabaseConfig.demoDataEnabled
          ? _demoLevels.where((l) => l.isActive).toList()
          : [];
    }

    try {
      final data = await client
          .from('academic_levels')
          .select('*')
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (data as List<dynamic>)
          .map(
            (item) => AcademicLevelModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('⚠️ Error fetching academic levels: $e');
      return SupabaseConfig.demoDataEnabled
          ? _demoLevels.where((l) => l.isActive).toList()
          : [];
    }
  }

  /// Fetch courses strictly assigned to a student's registered academic level
  Future<List<CourseModel>> fetchCoursesForAcademicLevel(
    String? academicLevelId, {
    String? academicYearId,
    String? academicYearName,
    bool requireAcademicYear = false,
    bool publicOnly = false,
    bool isAdmin = false,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return [];
      if (isAdmin) {
        return _demoCourses;
      }
      if (requireAcademicYear &&
          (academicYearId == null || academicYearId.isEmpty) &&
          (academicYearName == null || academicYearName.trim().isEmpty)) {
        return [];
      }
      if (!isAdmin) {
        return _filterPublicCourses(
          _filterCoursesForStudent(
            _demoCourses.where((c) {
              if (!c.isActive) return false;
              if (academicLevelId == null || academicLevelId.isEmpty) {
                return c.academicLevelId == 'al_01';
              }
              return c.academicLevelId == academicLevelId ||
                  c.academicLevelId == 'LEVEL_1' ||
                  c.academicLevelId == 'al_01';
            }).toList()
              ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)),
            academicYearId: academicYearId,
            academicYearName: academicYearName,
          ),
          publicOnly: publicOnly,
        );
      }
      return List<CourseModel>.from(_demoCourses)
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    }

    try {
      dynamic query = client
          .from('courses')
          .select('*, academic_levels!inner(code, name)');

      if (!isAdmin) {
        query = query.eq('is_active', true);
      }

      if (!isAdmin && academicLevelId != null && academicLevelId.isNotEmpty) {
        query = query.eq('academic_level_id', academicLevelId);
      }

      final data = await query
          .order('display_order', ascending: true)
          .order('created_at', ascending: true);

      final List<CourseModel> courses = [];
      if (!isAdmin &&
          requireAcademicYear &&
          (academicYearId == null || academicYearId.isEmpty) &&
          (academicYearName == null || academicYearName.trim().isEmpty)) {
        return [];
      }
      for (final item in (data as List<dynamic>)) {
        final courseMap = item as Map<String, dynamic>;
        final course = CourseModel.fromJson(courseMap);
        if (!isAdmin &&
            !_courseMatchesAcademicYear(
              course,
              academicYearId: academicYearId,
              academicYearName: academicYearName,
            )) {
          continue;
        }
        final courseId = courseMap['id'] as String;

        // Fetch lessons for course
        var lessonsQuery = client
            .from('lessons')
            .select(
              'id, course_id, month_number, lesson_number, title, description, '
              'content_type, duration, publication_status, published_at, access_level',
            )
            .eq('course_id', courseId);

        // Students see only published lessons. Administrators must also see
        // archived/draft rows so new lesson numbering cannot collide with a
        // row that was hidden from the published-only list.
        if (!isAdmin) {
          lessonsQuery = lessonsQuery.eq('publication_status', 'published');
        }
        if (publicOnly) {
          lessonsQuery = lessonsQuery.eq('access_level', 'public_free');
        }

        final lessonsData = await lessonsQuery
            .order('month_number', ascending: true)
            .order('lesson_number', ascending: true);

        final lessons = (lessonsData as List<dynamic>)
            .map((l) => LessonModel.fromJson(l as Map<String, dynamic>))
            .toList();

        if (publicOnly && lessons.isEmpty) continue;

        courses.add(course.copyWith(lessons: lessons));
      }

      if (courses.isEmpty && SupabaseConfig.demoDataEnabled) {
        return _filterPublicCourses(
          _filterCoursesForStudent(
            _demoCourses
                .where(
                  (c) =>
                      isAdmin ||
                      academicLevelId == null ||
                      c.academicLevelId == academicLevelId ||
                      c.academicLevelId == 'al_01',
                )
                .toList(),
            academicYearId: academicYearId,
            academicYearName: academicYearName,
          ),
          publicOnly: publicOnly,
        );
      }
      return courses;
    } catch (e) {
      debugPrint('Course query failed (${e.runtimeType}).');
      if (!SupabaseConfig.demoDataEnabled) return [];
      if (isAdmin) {
        return _demoCourses;
      }
      return _filterPublicCourses(
        _filterCoursesForStudent(
          _demoCourses
              .where(
                (c) =>
                    academicLevelId == null ||
                    c.academicLevelId == academicLevelId ||
                    c.academicLevelId == 'al_01',
              )
              .toList(),
          academicYearId: academicYearId,
          academicYearName: academicYearName,
        ),
        publicOnly: publicOnly,
      );
    }
  }

  List<CourseModel> _filterPublicCourses(
    List<CourseModel> courses, {
    required bool publicOnly,
  }) {
    if (!publicOnly) return courses;
    return courses
        .map(
          (course) => course.copyWith(
            lessons: course.lessons
                .where(
                  (lesson) =>
                      lesson.publicationStatus == PublicationStatus.published &&
                      lesson.accessLevel == LessonAccessLevel.publicFree,
                )
                .toList(),
          ),
        )
        .where((course) => course.lessons.isNotEmpty)
        .toList();
  }

  List<CourseModel> _filterCoursesForStudent(
    List<CourseModel> courses, {
    String? academicYearId,
    String? academicYearName,
  }) {
    if ((academicYearId == null || academicYearId.isEmpty) &&
        (academicYearName == null || academicYearName.trim().isEmpty)) {
      return courses;
    }
    return courses
        .where(
          (course) => _courseMatchesAcademicYear(
            course,
            academicYearId: academicYearId,
            academicYearName: academicYearName,
          ),
        )
        .toList();
  }

  bool _courseMatchesAcademicYear(
    CourseModel course, {
    String? academicYearId,
    String? academicYearName,
  }) {
    final requestedId = academicYearId?.trim();
    final requestedName = academicYearName?.trim();
    final courseId = course.academicYearId?.trim();

    // Prefer the stable UUID whenever both sides have it. Legacy courses
    // without the UUID fall back to the existing academic_year label.
    if (requestedId != null && requestedId.isNotEmpty) {
      if (courseId != null && courseId.isNotEmpty) {
        return courseId == requestedId;
      }
      return requestedName != null &&
          requestedName.isNotEmpty &&
          course.academicYear.trim().toLowerCase() ==
              requestedName.toLowerCase();
    }

    return requestedName == null ||
        requestedName.isEmpty ||
        course.academicYear.trim().toLowerCase() == requestedName.toLowerCase();
  }

  /// Secure Lesson Content fetcher with Access Guard
  Future<SecureLessonResult> getSecureLessonContent({
    required String lessonId,
    required LessonModel metadata,
    required bool isStudentSubscribed,
    required bool isAdminOrTeacher,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      // Content authorization cannot be decided from demo data or client
      // booleans. The database must authorize both free and paid content.
      return SecureLessonResult.unavailable(
        'Barnoota argachuuf tajaajila seensaa barbaachisa.',
      );
    }

    // Metadata must come from the already-authorized lesson listing. Do not
    // perform a second direct table lookup here: the server-side RPC is the
    // only boundary allowed to return protected lesson fields.
    if (metadata.id != lessonId) {
      return SecureLessonResult.failure('Darsiin hin argamne.');
    }

    try {
      final data = await client.rpc(
        'get_lesson_secure_content',
        params: {'p_lesson_id': lessonId},
      );
      if (data is! Map) {
        return SecureLessonResult.failure('Barnoota argachuun hin milkoofne.');
      }
      final content = Map<String, dynamic>.from(data);
      content['month_number'] = metadata.monthNumber;
      content['lesson_number'] = metadata.lessonNumber;
      content['publication_status'] = metadata.publicationStatus.toDbString();
      return SecureLessonResult.success(
        LessonModel.fromJson(content).copyWith(isAuthorized: true),
      );
    } catch (e) {
      debugPrint('Secure lesson request denied (${e.runtimeType}).');
      return SecureLessonResult.failure(
        'Barnoota kana argachuuf mirga hin qabdan yookaan kaffaltiin hin mirkanoofne.',
      );
    }
  }

  /// Resolve a protected lesson media path only after the lesson RPC has
  /// authorized the current user. Production media must be a path inside the
  /// private lesson-media bucket; fixture URLs are allowed only in explicit
  /// demo/test mode.
  Future<String?> getAuthorizedLessonMediaUrl(LessonModel lesson) async {
    if (!lesson.isAuthorized) return null;

    final rawPath = lesson.storagePath?.trim();
    if (rawPath == null || rawPath.isEmpty) return null;

    final parsed = Uri.tryParse(rawPath);
    if (parsed != null && parsed.hasScheme) {
      return SupabaseConfig.demoDataEnabled && parsed.scheme == 'https'
          ? rawPath
          : null;
    }

    final expectedPrefix = 'lessons/${lesson.id}/';
    if (!rawPath.startsWith(expectedPrefix) ||
        rawPath.contains('..') ||
        rawPath.contains('?') ||
        rawPath.contains('#')) {
      return null;
    }

    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return null;

    try {
      return await client.storage
          .from('lesson-media')
          .createSignedUrl(rawPath, 3600);
    } catch (e) {
      debugPrint('Authorized lesson media URL unavailable (${e.runtimeType}).');
      return null;
    }
  }

  /// Administrator: Create a new Course
  Future<bool> createCourse(CourseModel course) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      _demoCourses.add(course);
      return true;
    }

    try {
      // Send only columns that exist in the hosted cloud schema. The Flutter
      // model also contains local/demo progress fields and must not be sent.
      await client.from('courses').insert({
        'academic_level_id': course.academicLevelId,
        if (course.academicYearId != null && course.academicYearId!.isNotEmpty)
          'academic_year_id': course.academicYearId,
        'title': course.title,
        'description': course.description,
        'instructor': course.instructor,
        'category': course.category,
        'academic_year': course.academicYear,
        'cover_image_url': course.coverImageUrl,
        'is_active': course.isActive,
        'display_order': course.displayOrder,
      });
      return true;
    } catch (e) {
      debugPrint('⚠️ Error creating course: $e');
      return false;
    }
  }

  /// Administrator: Create a new Lesson
  Future<String?> createLesson(LessonModel lesson) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return null;
      final courseIdx = _demoCourses.indexWhere((c) => c.id == lesson.courseId);
      if (courseIdx != -1) {
        final updatedLessons = List<LessonModel>.from(
          _demoCourses[courseIdx].lessons,
        )..add(lesson);
        _demoCourses[courseIdx] = _demoCourses[courseIdx].copyWith(
          lessons: updatedLessons,
        );
      }
      return lesson.id;
    }

    try {
      // UUIDs and timestamps are generated by PostgreSQL. Exclude local-only
      // model fields and the client-generated demo ID.
      final inserted = await client
          .from('lessons')
          .insert({
            'course_id': lesson.courseId,
            'month_number': lesson.monthNumber,
            'lesson_number': lesson.lessonNumber,
            'title': lesson.title,
            'description': lesson.description,
            'content_type': lesson.contentType.toDbString(),
            'content_text': lesson.contentText,
            'storage_path': lesson.storagePath,
            'external_url': lesson.externalUrl,
            'duration': lesson.duration,
            'publication_status': lesson.publicationStatus.toDbString(),
            'published_at': lesson.publishedAt?.toIso8601String(),
            'access_level': lesson.accessLevel.toDbString(),
          })
          .select('id')
          .single();
      return inserted['id']?.toString();
    } catch (e) {
      debugPrint('⚠️ Error creating lesson: $e');
      return null;
    }
  }

  Future<bool> uploadLessonFile({
    required String lessonId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return false;
    try {
      final safeFileName = fileName
          .split(RegExp(r'[\\/]'))
          .last
          .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      if (safeFileName.isEmpty || lessonId.isEmpty) return false;
      final path =
          'lessons/$lessonId/${DateTime.now().microsecondsSinceEpoch}_$safeFileName';
      final normalizedContentType =
          LessonMediaUploadRules.contentTypeForFileName(safeFileName);
      if (normalizedContentType == null) return false;
      await client.storage
          .from('lesson-media')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: normalizedContentType,
              upsert: false,
            ),
          );
      final updatedLessons = await client
          .from('lessons')
          .update({'storage_path': path})
          .eq('id', lessonId)
          .select('id');
      if (updatedLessons.isEmpty) {
        try {
          await client.storage.from('lesson-media').remove([path]);
        } catch (_) {}
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('⚠️ Error uploading lesson file: $e');
      return false;
    }
  }

  /// Administrator: Toggle lesson publication status
  Future<bool> toggleLessonPublicationStatus(
    String lessonId,
    PublicationStatus newStatus,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < _demoCourses.length; i++) {
        final course = _demoCourses[i];
        final lIdx = course.lessons.indexWhere((l) => l.id == lessonId);
        if (lIdx != -1) {
          final updated = List<LessonModel>.from(course.lessons);
          updated[lIdx] = updated[lIdx].copyWith(publicationStatus: newStatus);
          _demoCourses[i] = course.copyWith(lessons: updated);
          return true;
        }
      }
      return false;
    }

    try {
      final updatedLessons = await client
          .from('lessons')
          .update({'publication_status': newStatus.toDbString()})
          .eq('id', lessonId)
          .select('id');
      return updatedLessons.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error updating lesson status: $e');
      return false;
    }
  }

  /// Administrator: Update an existing Course
  Future<bool> updateCourse(CourseModel course) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoCourses.indexWhere((c) => c.id == course.id);
      if (idx == -1) return false;
      _demoCourses[idx] = course;
      return true;
    }

    try {
      final updated = await client
          .from('courses')
          .update({
            'academic_level_id': course.academicLevelId,
            if (course.academicYearId != null &&
                course.academicYearId!.isNotEmpty)
              'academic_year_id': course.academicYearId,
            'title': course.title,
            'description': course.description,
            'instructor': course.instructor,
            'category': course.category,
            'academic_year': course.academicYear,
            'cover_image_url': course.coverImageUrl,
            'is_active': course.isActive,
            'display_order': course.displayOrder,
          })
          .eq('id', course.id)
          .select('id');
      return updated.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error updating course: $e');
      return false;
    }
  }

  /// Administrator: Activate, deactivate, archive, or restore a Course
  Future<bool> setCourseActive(String courseId, bool isActive) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoCourses.indexWhere((c) => c.id == courseId);
      if (idx == -1) return false;
      _demoCourses[idx] = _demoCourses[idx].copyWith(isActive: isActive);
      return true;
    }

    try {
      final updated = await client
          .from('courses')
          .update({'is_active': isActive})
          .eq('id', courseId)
          .select('id');
      return updated.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error toggling course active state: $e');
      return false;
    }
  }

  /// Administrator: Delete a Course (only when safe or explicitly confirmed)
  Future<bool> deleteCourse(String courseId) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final before = _demoCourses.length;
      _demoCourses.removeWhere((c) => c.id == courseId);
      return _demoCourses.length < before;
    }

    try {
      await client.from('courses').delete().eq('id', courseId);
      return true;
    } catch (e) {
      debugPrint('⚠️ Error deleting course: $e');
      return false;
    }
  }

  /// Administrator: Persist course ordering within an education level
  Future<bool> reorderCoursesInLevel(
    String academicLevelId,
    List<CourseModel> orderedCourses,
  ) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < orderedCourses.length; i++) {
        final idx = _demoCourses.indexWhere((c) => c.id == orderedCourses[i].id);
        if (idx != -1) {
          _demoCourses[idx] = _demoCourses[idx].copyWith(
            academicLevelId: academicLevelId,
            displayOrder: i + 1,
          );
        }
      }
      return true;
    }

    try {
      for (int i = 0; i < orderedCourses.length; i++) {
        await client
            .from('courses')
            .update({
              'academic_level_id': academicLevelId,
              'display_order': i + 1,
            })
            .eq('id', orderedCourses[i].id);
      }
      return true;
    } catch (e) {
      debugPrint('⚠️ Error reordering courses: $e');
      return false;
    }
  }

  /// Administrator: Move a course to another education level while preserving lessons
  Future<bool> moveCourseToLevel({
    required String courseId,
    required String targetLevelId,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final idx = _demoCourses.indexWhere((c) => c.id == courseId);
      if (idx == -1) return false;
      final maxOrder = _demoCourses
          .where((c) => c.academicLevelId == targetLevelId && c.id != courseId)
          .fold<int>(0, (max, c) => c.displayOrder > max ? c.displayOrder : max);
      _demoCourses[idx] = _demoCourses[idx].copyWith(
        academicLevelId: targetLevelId,
        displayOrder: maxOrder + 1,
      );
      return true;
    }

    try {
      final existing = await client
          .from('courses')
          .select('display_order')
          .eq('academic_level_id', targetLevelId)
          .order('display_order', ascending: false)
          .limit(1);
      final maxOrder = (existing as List).isNotEmpty
          ? ((existing.first['display_order'] as num?)?.toInt() ?? 0)
          : 0;
      final updated = await client
          .from('courses')
          .update({
            'academic_level_id': targetLevelId,
            'display_order': maxOrder + 1,
          })
          .eq('id', courseId)
          .select('id');
      return updated.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error moving course to level: $e');
      return false;
    }
  }

  /// Administrator: Update an existing Lesson (including moving to another course)
  Future<bool> updateLesson(LessonModel lesson) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      LessonModel? updatedLesson = lesson;
      bool found = false;
      for (int i = 0; i < _demoCourses.length; i++) {
        final lessons = List<LessonModel>.from(_demoCourses[i].lessons);
        final lIdx = lessons.indexWhere((l) => l.id == lesson.id);
        if (lIdx != -1) {
          found = true;
          if (_demoCourses[i].id == lesson.courseId) {
            lessons[lIdx] = updatedLesson;
            _demoCourses[i] = _demoCourses[i].copyWith(lessons: lessons);
            return true;
          } else {
            lessons.removeAt(lIdx);
            _demoCourses[i] = _demoCourses[i].copyWith(lessons: lessons);
          }
        }
      }
      if (found) {
        final targetIdx = _demoCourses.indexWhere(
          (c) => c.id == lesson.courseId,
        );
        if (targetIdx != -1) {
          final targetLessons = List<LessonModel>.from(
            _demoCourses[targetIdx].lessons,
          )..add(updatedLesson);
          _demoCourses[targetIdx] = _demoCourses[targetIdx].copyWith(
            lessons: targetLessons,
          );
          return true;
        }
      }
      return false;
    }

    try {
      final updated = await client
          .from('lessons')
          .update({
            'course_id': lesson.courseId,
            'month_number': lesson.monthNumber,
            'lesson_number': lesson.lessonNumber,
            'title': lesson.title,
            'description': lesson.description,
            'content_type': lesson.contentType.toDbString(),
            'content_text': lesson.contentText,
            'external_url': lesson.externalUrl,
            'duration': lesson.duration,
            'publication_status': lesson.publicationStatus.toDbString(),
            'access_level': lesson.accessLevel.toDbString(),
          })
          .eq('id', lesson.id)
          .select('id');
      return updated.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error updating lesson: $e');
      return false;
    }
  }

  /// Administrator: Delete a Lesson
  Future<bool> deleteLesson(String lessonId) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < _demoCourses.length; i++) {
        final lessons = List<LessonModel>.from(_demoCourses[i].lessons);
        final before = lessons.length;
        lessons.removeWhere((l) => l.id == lessonId);
        if (lessons.length < before) {
          _demoCourses[i] = _demoCourses[i].copyWith(lessons: lessons);
          return true;
        }
      }
      return false;
    }

    try {
      await client.from('lessons').delete().eq('id', lessonId);
      return true;
    } catch (e) {
      debugPrint('⚠️ Error deleting lesson: $e');
      return false;
    }
  }

  /// Administrator: Remove attached media file from a lesson
  Future<bool> removeLessonMedia(String lessonId, String? storagePath) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < _demoCourses.length; i++) {
        final lessons = List<LessonModel>.from(_demoCourses[i].lessons);
        final lIdx = lessons.indexWhere((l) => l.id == lessonId);
        if (lIdx != -1) {
          lessons[lIdx] = LessonModel(
            id: lessons[lIdx].id,
            courseId: lessons[lIdx].courseId,
            title: lessons[lIdx].title,
            description: lessons[lIdx].description,
            monthNumber: lessons[lIdx].monthNumber,
            lessonNumber: lessons[lIdx].lessonNumber,
            contentType: lessons[lIdx].contentType,
            contentText: lessons[lIdx].contentText,
            storagePath: null,
            externalUrl: lessons[lIdx].externalUrl,
            duration: lessons[lIdx].duration,
            publicationStatus: lessons[lIdx].publicationStatus,
            accessLevel: lessons[lIdx].accessLevel,
            publishedAt: lessons[lIdx].publishedAt,
          );
          _demoCourses[i] = _demoCourses[i].copyWith(lessons: lessons);
          return true;
        }
      }
      return false;
    }

    try {
      if (storagePath != null && storagePath.isNotEmpty) {
        await client.storage.from('lesson-media').remove([storagePath]);
      }
      final updated = await client
          .from('lessons')
          .update({'storage_path': null})
          .eq('id', lessonId)
          .select('id');
      return updated.isNotEmpty;
    } catch (e) {
      debugPrint('⚠️ Error removing lesson media: $e');
      return false;
    }
  }

  /// Administrator: Persist lesson ordering within a course & month
  Future<bool> reorderLessonsInCourse({
    required String courseId,
    required int monthNumber,
    required List<LessonModel> orderedLessons,
  }) async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      final cIdx = _demoCourses.indexWhere((c) => c.id == courseId);
      if (cIdx == -1) return false;
      final lessons = List<LessonModel>.from(_demoCourses[cIdx].lessons);
      for (int i = 0; i < orderedLessons.length; i++) {
        final lIdx = lessons.indexWhere((l) => l.id == orderedLessons[i].id);
        if (lIdx != -1) {
          lessons[lIdx] = lessons[lIdx].copyWith(lessonNumber: i + 1);
        }
      }
      lessons.sort((a, b) {
        final m = a.monthNumber.compareTo(b.monthNumber);
        return m != 0 ? m : a.lessonNumber.compareTo(b.lessonNumber);
      });
      _demoCourses[cIdx] = _demoCourses[cIdx].copyWith(lessons: lessons);
      return true;
    }

    try {
      // Two-pass offset update avoids unique_course_month_lesson constraint collisions
      const offset = 10000;
      for (int i = 0; i < orderedLessons.length; i++) {
        await client
            .from('lessons')
            .update({'lesson_number': offset + i + 1})
            .eq('id', orderedLessons[i].id);
      }
      for (int i = 0; i < orderedLessons.length; i++) {
        await client
            .from('lessons')
            .update({'lesson_number': i + 1})
            .eq('id', orderedLessons[i].id);
      }
      return true;
    } catch (e) {
      debugPrint('⚠️ Error reordering lessons: $e');
      return false;
    }
  }

  /// Administrator: Bulk update publication status for multiple lessons
  Future<bool> bulkUpdateLessonStatus(
    List<String> lessonIds,
    PublicationStatus newStatus,
  ) async {
    if (lessonIds.isEmpty) return true;
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) {
      if (!SupabaseConfig.demoDataEnabled) return false;
      for (int i = 0; i < _demoCourses.length; i++) {
        final lessons = List<LessonModel>.from(_demoCourses[i].lessons);
        bool modified = false;
        for (int j = 0; j < lessons.length; j++) {
          if (lessonIds.contains(lessons[j].id)) {
            lessons[j] = lessons[j].copyWith(publicationStatus: newStatus);
            modified = true;
          }
        }
        if (modified) {
          _demoCourses[i] = _demoCourses[i].copyWith(lessons: lessons);
        }
      }
      return true;
    }

    try {
      await client
          .from('lessons')
          .update({'publication_status': newStatus.toDbString()})
          .inFilter('id', lessonIds);
      return true;
    } catch (e) {
      debugPrint('⚠️ Error bulk updating lessons: $e');
      return false;
    }
  }
}
