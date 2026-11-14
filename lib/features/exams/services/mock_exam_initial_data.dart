import '../../../core/models/exam_model.dart';
import '../../../core/models/question_bank_model.dart';

class MockExamInitialData {
  /// The 10 Initial Foundational Mock Exam Questions for Course 1: Usuul As-Salaasah
  static final List<ExamQuestionModel> initialMockQuestions = [
    // 1. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_01',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Seensa: Usuul As-Salaasah',
      questionText:
          'Bu\'uuraalee gurguddoon sadan (Usuul As-Salaasah) muslimni hundi barachuun dirqama ta\'an kam fa\'a?',
      questionArabic:
          'مَا هِيَ الأُصُولُ الثَّلَاثَةُ الَّتِي يَجِبُ عَلَى كُلِّ مُسْلِمٍ مَعْرِفَتُهَا؟',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      marks: 1,
      options: [
        'Rabbii ofii beekuu, Diin Islaamaa ragaa wajjin beekuu, fi Nabiyyii keenya Muhammad (SAW) beekuu',
        'Seenaa biyyaa beekuu, qonna beekuu, fi daldala beekuu',
        'Afaanota adda addaa beekuu fi herrega baruu',
        'Barumsa saayinsii qofa barachuu',
      ],
      correctOptionIndex: 0,
      explanation:
          'Kitaabni Usuul As-Salaasah kan bu\'uureffame qabxiilee sadan: Rabbii ofii beekuu (Ma\'rifatur-Rabb), Amantii Islaamaa ragaa wajjin beekuu (Ma\'rifatud-Diin bil-adillah), fi Nabiyyii keenya Muhammad ﷺ beekuu irratti.',
      displayOrder: 1,
    ),

    // 2. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_02',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 1: Qabxiilee Dirqamaa Afur',
      questionText:
          'Qabxiilee dirqamaa afran (Masaa\'il Al-Arba\'a) kanneen Suurat Al-Asr keessatti caqasaman keessaa inni duraa maali?',
      questionArabic: 'مَا هِيَ الْمَسْأَلَةُ الأُولَى مِنْ الْمَسَائِلِ الأَرْبَعِ؟',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      marks: 1,
      options: [
        'Al-Amal (Hojiirra oolchuu)',
        'Al-Ilm (Beekumsa amantii barachuu)',
        'Ad-Da\'wah (Gara amantiitti waamuu)',
        'As-Sabr (Obsa qabaachuu)',
      ],
      correctOptionIndex: 1,
      explanation:
          'Qabxiin duraa Al-Ilm (Beekumsa): Rabbii kee beekuu, Nabiyyii kee beekuu, fi Diin Islaamaa ragaa wajjin beekuudha. Hojiin kamuu beekumsa dura bu\'uu qaba.',
      displayOrder: 2,
    ),

    // 3. True / False
    const ExamQuestionModel(
      id: 'mock_q_03',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 2: Tawhiid Al-Uluuhiyyah',
      questionText:
          'Rabbii oltahe malee wanta biraatiif (kan akka malaaykaa, qabrii, ykn jinniif) ibaadaa gochuun shirkii guddaa nama Islaamummaa keessaa baasudha.',
      questionArabic: 'صَرْفُ شَيْءٍ مِنْ أَنْوَاعِ الْعِبَادَةِ لِغَيْرِ اللَّهِ شِرْكٌ أَكْبَرُ.',
      questionType: QuestionType.trueFalse,
      difficulty: DifficultyLevel.medium,
      marks: 1,
      options: ['Dhugaa (True)', 'Soba (False)'],
      correctOptionIndex: 0,
      correctBooleanAnswer: true,
      explanation:
          'Tawhiidni uluuhiyyaa ibaadaa hunda Rabbiif qofa qulqulleessuu dha. Ibaadaa keessaa homaa tokko Rabbii gadiitiif dabarsanii kennuun shirkii guddaadha.',
      displayOrder: 3,
    ),

    // 4. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_04',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 2: Gosa Tawhiidaa',
      questionText:
          'Gosti Tawhiidaa kan Rabbii qofti uumaa, qoodaa, fi jiraachisaa ta\'uu amanuu maalin beekkama?',
      questionArabic:
          'إِفْرَادُ اللَّهِ بِأَفْعَالِهِ كَالْخَلْقِ وَالرِّزْقِ وَالتَّدْبِيرِ يُسَمَّى:',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.medium,
      marks: 1,
      options: [
        'Tawhiid Al-Uluuhiyyah',
        'Tawhiid Ar-Rubuubiyyah',
        'Tawhiid Al-Asmaa was-Sifaat',
        'Tawhiid Al-Ibaadah',
      ],
      correctOptionIndex: 1,
      explanation:
          'Tawhiid Ar-Rubuubiyyah jechuun Rabbii oltahe hojiiwwan isaa kanneen akka uumuu, sooruu, du\'a kennuu, fi jiraachisuu keessatti tokkicha godhuudha.',
      displayOrder: 4,
    ),

    // 5. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_05',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 4: Sadarkaalee Amantii',
      questionText:
          'Sadarkaaleen Diin Islaamaa gurguddoon sadan wal-faana yommuu tartiibeffaman akkamitti ta\'u?',
      questionArabic: 'مَرَاتِبُ الدِّينِ الثَّلَاثُ هِيَ:',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.medium,
      marks: 1,
      options: [
        'Al-Islaam, Al-Iimaan, Al-Ihsaan',
        'Al-Iimaan, Al-Islaam, Al-Ihsaan',
        'Al-Ihsaan, Al-Islaam, Al-Iimaan',
        'As-Salaah, Az-Zakaah, As-Sawm',
      ],
      correctOptionIndex: 0,
      explanation:
          'Hadiisa Jibriil beekkamaa keessatti sadarkaaleen diin sadan: 1ffaa Al-Islaam (arkaanota 5), 2ffaa Al-Iimaan (arkaanota 6), fi 3ffaa Al-Ihsaan (sadarkaa olaanaa).',
      displayOrder: 5,
    ),

    // 6. True / False
    const ExamQuestionModel(
      id: 'mock_q_06',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 4: Al-Ihsaan',
      questionText:
          'Sadarkaan Al-Ihsaan jechuun: "Rabbiin akkuma isa agartutti gadi jettee gabbaruu, yoo ati isa arguu baattes inni akka si argu beekuudha."',
      questionArabic:
          'الْإِحْسَانُ: أَنْ تَعْبُدَ اللَّهَ كَأَنَّكَ تَرَاهُ، فَإِنْ لَمْ تَكُنْ تَرَاهُ فَإِنَّهُ يَرَاكَ.',
      questionType: QuestionType.trueFalse,
      difficulty: DifficultyLevel.easy,
      marks: 1,
      options: ['Dhugaa (True)', 'Soba (False)'],
      correctOptionIndex: 0,
      correctBooleanAnswer: true,
      explanation:
          'Kun ibsa Nabiyyiin ﷺ Hadiisa Jibriil irratti ihsaanaaf kennaniidha. Ibaadaan sadarkaa kanaan dhihaatu qulqullina olaanaa qaba.',
      displayOrder: 6,
    ),

    // 7. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_07',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 4: Arkaanul Iimaan',
      questionText: 'Arkaanota Iimaanaa jahan keessaa inni xumuraa maali?',
      questionArabic: 'الرُّكْنُ السَّادِسُ مِنْ أَرْكَانِ الإِيمَانِ هُوَ:',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.medium,
      marks: 1,
      options: [
        'Malaaykotaan amanuu',
        'Kitaabotan amanuu',
        'Qadara (murtee Rabbii) tolaa fi hamaa isaatiin amanuu',
        'Guyyaa Qiyaamaatiin amanuu',
      ],
      correctOptionIndex: 2,
      explanation:
          'Arkaanota Iimaanaa jahan: Rabbiin amanuu, Malaaykotatti amanuu, Kitaabotan amanuu, Ergamtottootatti amanuu, Guyyaa Qiyaamaatti amanuu, fi Qadara tolaa fi hamaa isaatiin amanuudha.',
      displayOrder: 7,
    ),

    // 8. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_08',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 6: Seenaa Nabiyyii (SAW)',
      questionText:
          'Nabiyyiin keenya Muhammad ﷺ eessatti dhalatanii eessatti godaanan (hijrah godhan)?',
      questionArabic: 'أَيْنَ وُلِدَ النَّبِيُّ ﷺ وَإِلَى أَيْنَ هَاجَرَ؟',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.easy,
      marks: 1,
      options: [
        'Makkatti dhalatanii gara Madiinaatti godaanan',
        'Madiinatti dhalatanii gara Makkaatti godaanan',
        'Shaamitti dhalatanii gara Makkatti godaanan',
        'Yamanitti dhalatanii gara Madiinaatti godaanan',
      ],
      correctOptionIndex: 0,
      explanation:
          'Ergamaan Rabbii ﷺ Makka keessatti dhalatanii waggaa 53 Makka turanii, ergasii gara Madiinaa Al-Munawwarah tti hijrah godhanii waggaa 10 turanii achitti boqotan.',
      displayOrder: 8,
    ),

    // 9. True / False
    const ExamQuestionModel(
      id: 'mock_q_09',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 3: Ibaadaa fi Du\'aa\'ii',
      questionText:
          'Du\'aa\'iin gosa ibaadaa keessaa isa tokkodha; kanaafuu Rabbiin alatti waamicha fi du\'aa\'ii gochuun hin hayyamamu.',
      questionArabic: 'الدُّعَاءُ هُوَ الْعِبَادَةُ، وَلَا يَجُوزُ دُعَاءُ غَيْرِ اللَّهِ.',
      questionType: QuestionType.trueFalse,
      difficulty: DifficultyLevel.easy,
      marks: 1,
      options: ['Dhugaa (True)', 'Soba (False)'],
      correctOptionIndex: 0,
      correctBooleanAnswer: true,
      explanation:
          'Hadiisa keessatti "Ad-Du\'aa\'u huwal-ibaadah" (Du\'aa\'iin mataan isaa ibaadaadha) waan jedhameef, du\'aa\'ii Rabbiin alatti nama biraatiif gochuun shirkii dha.',
      displayOrder: 9,
    ),

    // 10. Multiple Choice
    const ExamQuestionModel(
      id: 'mock_q_10',
      examId: 'mock_exam_01',
      courseId: 'c_01',
      chapterOrLesson: 'Darsii 3: Sagalee Tawhiidaa',
      questionText:
          'Hiikkaan sagalee Tawhiidaa "Laa Ilaaha Illallaah" inni sirriin maali?',
      questionArabic: 'مَعْنَى «لَا إِلَهَ إِلَّا اللَّهُ» حَقًّا هُوَ:',
      questionType: QuestionType.multipleChoice,
      difficulty: DifficultyLevel.hard,
      marks: 1,
      options: [
        'Rabbii malee uumaan hin jiru',
        'Rabbii malee kan dhugaan gabbaramu / ibaadaan maluuf hin jiru',
        'Rabbii malee sooraan hin jiru',
        'Wanti hundi Rabbii dha',
      ],
      correctOptionIndex: 1,
      explanation:
          'Hiikkaan "Laa Ilaaha Illallaah" inni qulqulluun: "Laa Ma\'buuda bi-haqqin illallaah" (Rabbii oltahe malee kan dhugaan ibaadaan maluuf hin jiru) jechuudha. Gabbaramtoonni sobaa hedduminaan jiru, kan dhugaan gabbaramu garuu Rabbii tokkicha qofa.',
      displayOrder: 10,
    ),
  ];

  /// Initial Mock Exam Model (Exactly 10 questions)
  static final ExamModel initialMockExam = ExamModel(
    id: 'mock_exam_01',
    title: 'Qormaata Yaalii: Usuul Sadan (Mock Exam 1)',
    courseId: 'c_01',
    courseTitle: 'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
    academicLevelId: 'al_01',
    type: ExamType.mock,
    durationMinutes: 15,
    totalQuestions: 10,
    totalMarks: 10,
    passingScore: 70, // 7/10
    instructions:
        'Qormaanni yaalii kun beekumsa keessan madaaluuf qophaa\'e. Gaaffilee 10 of keessaa qaba. Deebii keessan erga xumurtanii battalumatti bu\'aa fi ibsa bal\'aa argattu. Irra deebitanii yaaluu ni dandeessu.',
    status: ExamStatus.published,
    allowRetry: true,
    maxAttempts: 0,
    questions: initialMockQuestions,
  );

  /// Initial Official Monthly Exam Model
  static final ExamModel initialOfficialExam = ExamModel(
    id: 'official_exam_01',
    title: 'Qormaata Ji\'a 1ffaa: Usuul As-Salaasah (Official Monthly)',
    courseId: 'c_01',
    courseTitle: 'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
    academicLevelId: 'al_01',
    type: ExamType.officialMonthly,
    durationMinutes: 30,
    totalQuestions: 8,
    totalMarks: 50,
    passingScore: 70, // 35/50
    instructions:
        'Qormaata Idilee Ji\'a 1ffaa. Yeroon qormaataa daqiiqaa 30 dha. Yeroon erga dhumee ofumaan ergama. Gaaffiilee deebii barreeffamaa qaban barsiisaan ilaalee qabxii kenna.',
    startDate: DateTime.now().subtract(const Duration(days: 2)),
    endDate: DateTime.now().add(const Duration(days: 5)),
    status: ExamStatus.published,
    allowRetry: false,
    maxAttempts: 1,
    questions: [
      // 5 MCQs from mock + 2 True/False + 1 Written Question
      initialMockQuestions[0].copyWith(id: 'off_q_01', marks: 5),
      initialMockQuestions[1].copyWith(id: 'off_q_02', marks: 5),
      initialMockQuestions[2].copyWith(id: 'off_q_03', marks: 5),
      initialMockQuestions[3].copyWith(id: 'off_q_04', marks: 5),
      initialMockQuestions[4].copyWith(id: 'off_q_05', marks: 5),
      initialMockQuestions[5].copyWith(id: 'off_q_06', marks: 5),
      initialMockQuestions[6].copyWith(id: 'off_q_07', marks: 5),
      // Short Answer question (Teacher-graded)
      const ExamQuestionModel(
        id: 'off_q_08',
        examId: 'official_exam_01',
        courseId: 'c_01',
        chapterOrLesson: 'Darsii 1: Qabxiilee Dirqamaa Afur',
        questionText:
          'Qabxiilee afran bu\'uura amantii (Al-Ilm, Al-Amal, Ad-Da\'wah, As-Sabr) gabaabinaan maaliif akka dirqama ta\'an ibsaa.',
        questionArabic: 'اذْكُرِ الْمَسَائِلَ الأَرْبَعَ الَّتِي يَدُلُّ عَلَيْهَا سُورَةُ الْعَصْرِ بِإِيجَازٍ.',
        questionType: QuestionType.shortAnswer,
        difficulty: DifficultyLevel.medium,
        marks: 15,
        explanation:
          'Qabxiileen afran kun sababa Suurat Al-Asr keessatti namoonni hojii afran kana hin qabne kasaaraa keessa jiru jedhameefi: Beekumsa, Hojiirra oolchuu, Gara isaatti waamuu, fi Rakkoo keessatti obsuudha.',
        displayOrder: 8,
      ),
    ],
  );

  /// Demo Question Bank repository for Teachers and Admins
  static List<QuestionBankItemModel> generateInitialQuestionBank() {
    return initialMockQuestions.map((q) {
      return QuestionBankItemModel(
        id: 'qb_${q.id}',
        courseId: q.courseId ?? 'c_01',
        courseTitle: 'Aqiidaa: Usuul Al-Thalaatha',
        academicLevelId: 'al_01',
        subjectTopic: q.chapterOrLesson ?? 'Bu\'uuraalee Sadan',
        chapterOrLesson: q.chapterOrLesson ?? 'Darsii 1',
        questionText: q.questionText,
        questionArabic: q.questionArabic,
        questionType: q.questionType,
        difficulty: q.difficulty,
        marks: q.marks,
        options: q.options,
        correctOptionIndex: q.correctOptionIndex,
        correctBooleanAnswer: q.correctBooleanAnswer,
        correctTextAnswer: q.correctTextAnswer,
        explanation: q.explanation,
        language: 'om',
        publicationStatus: ExamStatus.published,
        createdBy: 'teacher_dawid',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      );
    }).toList();
  }
}
