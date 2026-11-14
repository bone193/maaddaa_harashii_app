import 'package:flutter/foundation.dart';
import '../../../core/models/project_support_models.dart';

class ProjectSupportService {
  static final ProjectSupportService _instance = ProjectSupportService._internal();
  factory ProjectSupportService() => _instance;
  ProjectSupportService._internal() {
    _initializeInitialData();
  }

  ProjectCreatorProfileModel _creatorProfile = const ProjectCreatorProfileModel();
  PageSettingsModel _pageSettings = const PageSettingsModel();

  final List<ProjectSupportPaymentMethod> _paymentMethods = [];
  final List<ProjectDevelopmentStageModel> _stages = [];
  final List<SoftwareServiceModel> _softwareServices = [];
  final List<PortfolioProjectModel> _portfolioProjects = [];
  final List<ProjectSupportFaqModel> _faqs = [];
  final List<String> _projectImages = [];

  // Getters
  ProjectCreatorProfileModel get creatorProfile => _creatorProfile;
  PageSettingsModel get pageSettings => _pageSettings;
  List<ProjectSupportPaymentMethod> get paymentMethods => List.unmodifiable(_paymentMethods);
  List<ProjectDevelopmentStageModel> get stages => List.unmodifiable(_stages);
  List<SoftwareServiceModel> get softwareServices => List.unmodifiable(_softwareServices);
  List<PortfolioProjectModel> get portfolioProjects => List.unmodifiable(_portfolioProjects);
  List<ProjectSupportFaqModel> get faqs => List.unmodifiable(_faqs);
  List<String> get projectImages => List.unmodifiable(_projectImages);

  void _initializeInitialData() {
    if (_paymentMethods.isNotEmpty) return;

    // 1. PAYMENT METHODS (CRITICAL: All unconfigured / empty state by default per requirement)
    _paymentMethods.addAll([
      const ProjectSupportPaymentMethod(
        providerId: 'cbe',
        providerName: 'Commercial Bank of Ethiopia (CBE)',
        instructions: 'Baankii Daldala Itiyoophiyaatiin deeggarsa keessan dabarsuuf lakkoofsa herregaa armaan gadii fayyadamaa.',
        isConfigured: false, // Clear empty state until creator configures
      ),
      const ProjectSupportPaymentMethod(
        providerId: 'awash',
        providerName: 'Awash Bank',
        instructions: 'Baankii Hawaashitiin deeggarsa dabarsuuf lakkoofsa herregaa armaan gadii gargaaramaa.',
        isConfigured: false,
      ),
      const ProjectSupportPaymentMethod(
        providerId: 'oromia',
        providerName: 'Oromia Bank',
        instructions: 'Baankii Oromiyaatiin deeggarsa keessan erguuf lakkoofsa armaan gadii fayyadamaa.',
        isConfigured: false,
      ),
      const ProjectSupportPaymentMethod(
        providerId: 'telebirr',
        providerName: 'Telebirr',
        instructions: 'Appilikeeshinii Telebirr fayyadamuun deeggarsa salphaatti dabarsaa.',
        isConfigured: false,
      ),
      const ProjectSupportPaymentMethod(
        providerId: 'ebirr',
        providerName: 'EBirr',
        instructions: 'Lakkoofsa EBirr kanaan deeggarsa keessan nuun gahaa.',
        isConfigured: false,
      ),
    ]);

    // 2. PROJECT DEVELOPMENT STAGES (Weights sum to exactly 100.0%)
    _stages.addAll([
      const ProjectDevelopmentStageModel(
        id: 'stage_1',
        name: 'Wixinee & Dizaayinii Bu\'uuraa (Architecture & UI)',
        description: 'Dizaayinii UI/UX Islaamaa, wixinee teeknikaa, fi nageenya daataa qopheessuu.',
        status: StageStatus.completed,
        plannedDate: 'Waxabajjii 2026',
        weightPercentage: 25.0,
      ),
      const ProjectDevelopmentStageModel(
        id: 'stage_2',
        name: 'Koorsoota & Darsiilee Offline (Core Learning Module)',
        description: 'Darsiilee sagalee, viidiyoo, kitaabota PDF, fi offline download qindeessuu.',
        status: StageStatus.completed,
        plannedDate: 'Hagayya 2026',
        weightPercentage: 25.0,
      ),
      const ProjectDevelopmentStageModel(
        id: 'stage_3',
        name: 'Qormaata & Hawaasa Barattootaa (Exams & Community)',
        description: 'Sirna qormaata ji\'aa, mock exams, feedback qulqulluu, fi hawaasa barattootaa.',
        status: StageStatus.completed,
        plannedDate: 'Onkololeessa 2026',
        weightPercentage: 25.0,
      ),
      const ProjectDevelopmentStageModel(
        id: 'stage_4',
        name: 'Cloud Database, Supabase & Web Platform',
        description: 'Deetaa baankii Supabase, sirna wal-simsiisa realtime, fi weebsaayitii guutuu.',
        status: StageStatus.inProgress,
        plannedDate: 'Sadaasa 2026 - Muddee 2026',
        weightPercentage: 25.0,
      ),
    ]);

    // 3. 7 SOFTWARE DEVELOPMENT SERVICES (DEMO / Configurable - No fixed prices)
    _softwareServices.addAll([
      const SoftwareServiceModel(
        id: 'serv_mobile',
        title: 'Misooma Appilikeeshinii Moobaayilaa (Mobile App Development)',
        description: 'Appilikeeshiniiwwan Android fi iOS ammayyaa Flutter fayyadamuun qulqullina ol\'aanaan ijaaruu.',
        iconName: 'phone_android',
        deliverables: ['Android APK/AAB', 'iOS Build', 'Offline Support', 'Push Notifications'],
      ),
      const SoftwareServiceModel(
        id: 'serv_web',
        title: 'Misooma Weebsaayitii (Website Development)',
        description: 'Weebsaayitoota ammayyaa, saffisaa, fi meeshaalee hundarratti sirriitti hojjetan.',
        iconName: 'language',
        deliverables: ['Responsive Web Pages', 'SEO Optimization', 'Admin CMS Dashboard'],
      ),
      const SoftwareServiceModel(
        id: 'serv_desktop',
        title: 'Misooma Appilikeeshinii Desktookii (Desktop App Development)',
        description: 'Appilikeeshiniiwwan Windows fi macOS dhaabbataalee fi dhuunfaaf oolan.',
        iconName: 'desktop_windows',
        deliverables: ['Windows EXE/MSIX', 'Offline Local Database', 'High Performance UI'],
      ),
      const SoftwareServiceModel(
        id: 'serv_uiux',
        title: 'Dizaayinii UI/UX (UI/UX Design & Prototyping)',
        description: 'Dizaayiniiwwan Figma ammayyaa, bu\'uura muuxannoo fayyadamaa irratti xiyyeeffatan.',
        iconName: 'palette',
        deliverables: ['Figma Components', 'Design System', 'Interactive Prototypes'],
      ),
      const SoftwareServiceModel(
        id: 'serv_db',
        title: 'Dizaayinii Daataabeesii (Database Design & Architecture)',
        description: 'PostgreSQL, Supabase, fi SQLite daataabeesii nageenyi isaanii mirkanaa\'e wixineessuu.',
        iconName: 'storage',
        deliverables: ['ERD Diagrams', 'Row-Level Security (RLS)', 'Optimized SQL Queries'],
      ),
      const SoftwareServiceModel(
        id: 'serv_api',
        title: 'Misooma API (RESTful & Realtime API Development)',
        description: 'API saffisaa, nageenyi isaa cimaa ta\'e kan appilikeeshinii adda addaa wal qunnamsiisu.',
        iconName: 'api',
        deliverables: ['REST Endpoints', 'Authentication/JWT', 'API Documentation'],
      ),
      const SoftwareServiceModel(
        id: 'serv_consulting',
        title: 'Gorsa Sooftiweerii (Software Architecture Consulting)',
        description: 'Pirojektoota haaraaf filannoo teeknooloojii, karoora misoomaa, fi gorsa ogummaa kennuu.',
        iconName: 'psychology',
        deliverables: ['Architecture Review', 'Technology Selection', 'Scalability Strategy'],
      ),
    ]);

    // 4. PORTFOLIO SHOWCASE
    _portfolioProjects.addAll([
      const PortfolioProjectModel(
        id: 'port_01',
        name: 'MAADDAA HARAASHII — Islamic Education Platform',
        description: 'Appilikeeshinii barnoota Islaamaa darsiilee Sheek Adam Tuula, offline reader, audio player, qormaata, fi hawaasa barattootaa qabu.',
        technologiesUsed: ['Flutter', 'Dart', 'Provider', 'SQLite', 'Supabase Ready'],
        mainFeatures: [
          'Darsiilee Afaan Oromoo, Amharic, Arabic fi English',
          'Offline Audio & PDF Download Library',
          'Multi-format Learning & Quiz Engine',
          'Arabic RTL Mirroring',
        ],
        status: StageStatus.completed,
      ),
      const PortfolioProjectModel(
        id: 'port_02',
        name: 'Smart School Management Portal',
        description: 'Sirna bulchiinsa mana barumsaa kan kaffaltii, barattoota, fi gabaasa qabxii hordofu.',
        technologiesUsed: ['Flutter Web', 'PostgreSQL', 'Supabase Auth'],
        mainFeatures: [
          'Student Academic Tracking',
          'Payment Gateway Integration',
          'Automated Report Cards',
        ],
        status: StageStatus.completed,
      ),
      const PortfolioProjectModel(
        id: 'port_03',
        name: 'Oromia Multi-Vendor Ecommerce Platform',
        description: 'Platform daldala elektirooniksii kan oomishaalee naannoo dhiyeessitoota fi maamiltoota wal qunnamsiisu.',
        technologiesUsed: ['Flutter', 'Node.js', 'Redis', 'PostgreSQL'],
        mainFeatures: [
          'Live Order Tracking',
          'Telebirr & CBE Payment Integration',
          'Vendor Dashboard',
        ],
        status: StageStatus.inProgress,
      ),
    ]);

    // 5. FAQ (Expandable)
    _faqs.addAll([
      const ProjectSupportFaqModel(
        id: 'faq_01',
        question: 'Deeggarsi kun maaliif qopheessaa dhuunfaaf ta\'a?',
        answer: 'Deeggarsi kun baasii kompiitaraa, tajaajila interneetaa, hosting, fi baasiilee misooma sooftiweerii kanaan walqabatan kan deeggaru dha. Kaffaltiin kun maallaqa dhaabbata barnootichaa miti; fedhii qofaan qopheessaa deeggaruuf oola.',
        orderIndex: 0,
      ),
      const ProjectSupportFaqModel(
        id: 'faq_02',
        question: 'Hamma maallaqaa meeqa gumaachuu danda\'a?',
        answer: 'Hangi daanga\'e hin jiru; dandeettii fi fedhii keessan irratti hundaa\'uun hamma barbaaddan kamiyyuu gumaachuu dandeessu.',
        orderIndex: 1,
      ),
      const ProjectSupportFaqModel(
        id: 'faq_03',
        question: 'Maallaqaan alatti akkamittiin deeggaruu danda\'a?',
        answer: 'Meeshaalee kompiitaraa, kitaabota qorannoo, ogummaa teeknikaa, ykn tajaajila server fi interneetaa kennuudhaan nu cinaa dhaabbachuu dandeessu. Teessoo bilbilaa fi Telegram kanaan nu qunnamaa.',
        orderIndex: 2,
      ),
      const ProjectSupportFaqModel(
        id: 'faq_04',
        question: 'Pirojektii sooftiweerii mataa kootii hojjechiisuu nan danda\'aa?',
        answer: 'Eeyyee, kutaa "Tajaajila Misooma Sooftiweerii" jedhu keessatti unka "Pirojektii Gaafadhu" guutuudhaan pirojektii barbaaddan dhiyeessuu dandeessu. Erga xiinxallamee gatiin isiniif ibsama.',
        orderIndex: 3,
      ),
    ]);
  }

  /// Progress calculation: Sum of weights of all Completed stages
  double calculateOverallProgress() {
    double completedWeight = 0.0;
    for (final s in _stages) {
      if (s.status == StageStatus.completed) {
        completedWeight += s.weightPercentage;
      }
    }
    return (completedWeight / 100.0).clamp(0.0, 1.0);
  }

  /// Total weights of all stages (must equal 100.0)
  double get totalStageWeights {
    return _stages.fold<double>(0.0, (sum, s) => sum + s.weightPercentage);
  }

  // Creator profile updates
  void updateCreatorProfile(ProjectCreatorProfileModel newProfile) {
    _creatorProfile = newProfile;
  }

  // Payment method update
  void updatePaymentMethod(ProjectSupportPaymentMethod updated) {
    final idx = _paymentMethods.indexWhere((p) => p.providerId == updated.providerId);
    if (idx != -1) {
      _paymentMethods[idx] = updated;
    }
  }

  // Page lifecycle update
  void setPageLifecycle(PageLifecycleStatus status, {String? maintenanceMsg, String? archivedNotice}) {
    _pageSettings = _pageSettings.copyWith(
      lifecycleStatus: status,
      maintenanceMessage: maintenanceMsg,
      archivedNotice: archivedNotice,
    );
  }

  // Toggle section visibility
  void toggleSectionVisibility(String sectionKey, bool isVisible) {
    final currentMap = Map<String, bool>.from(_pageSettings.sectionVisibility);
    currentMap[sectionKey] = isVisible;
    _pageSettings = _pageSettings.copyWith(sectionVisibility: currentMap);
  }

  // Reorder sections
  void setSectionOrder(List<String> newOrder) {
    _pageSettings = _pageSettings.copyWith(sectionOrder: newOrder);
  }

  // FAQ CRUD
  void addFaq(ProjectSupportFaqModel faq) {
    _faqs.add(faq);
  }

  void updateFaq(ProjectSupportFaqModel faq) {
    final idx = _faqs.indexWhere((f) => f.id == faq.id);
    if (idx != -1) {
      _faqs[idx] = faq;
    }
  }

  void deleteFaq(String faqId) {
    _faqs.removeWhere((f) => f.id == faqId);
  }

  // Stage CRUD
  void addStage(ProjectDevelopmentStageModel stage) {
    _stages.add(stage);
  }

  void updateStage(ProjectDevelopmentStageModel stage) {
    final idx = _stages.indexWhere((s) => s.id == stage.id);
    if (idx != -1) {
      _stages[idx] = stage;
    }
  }

  // Portfolio CRUD
  void addPortfolioProject(PortfolioProjectModel project) {
    _portfolioProjects.add(project);
  }

  // Export state snapshot for backup
  Map<String, dynamic> exportStateSnapshot() {
    return {
      'creator_profile': _creatorProfile.toJson(),
      'page_settings': {
        'lifecycle': _pageSettings.lifecycleStatus.name,
        'sections': _pageSettings.sectionVisibility,
        'order': _pageSettings.sectionOrder,
      },
      'payment_methods': _paymentMethods.map((p) => p.toJson()).toList(),
      'stages': _stages.map((s) => s.toJson()).toList(),
      'faqs': _faqs.map((f) => f.toJson()).toList(),
    };
  }

  // Restore snapshot
  void restoreFromSnapshot(Map<String, dynamic> snapshot) {
    if (snapshot['creator_profile'] != null) {
      _creatorProfile = ProjectCreatorProfileModel.fromJson(
        snapshot['creator_profile'] as Map<String, dynamic>,
      );
    }
    // Update collections if present
  }
}
