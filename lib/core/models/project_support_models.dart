import 'package:flutter/material.dart';

/// Availability status of the Project Creator
enum CreatorAvailability { available, busy, notAvailable }

extension CreatorAvailabilityExtension on CreatorAvailability {
  String get key {
    switch (this) {
      case CreatorAvailability.available:
        return 'availabilityAvailable';
      case CreatorAvailability.busy:
        return 'availabilityBusy';
      case CreatorAvailability.notAvailable:
        return 'availabilityNotAvailable';
    }
  }

  Color get color {
    switch (this) {
      case CreatorAvailability.available:
        return const Color(0xFF10B981); // Emerald Green
      case CreatorAvailability.busy:
        return const Color(0xFFF59E0B); // Amber
      case CreatorAvailability.notAvailable:
        return const Color(0xFFEF4444); // Red
    }
  }
}

/// Work Model supported for Software Development Services
enum WorkModel { remoteOnly, remoteAndInPerson }

/// Development Stage Status
enum StageStatus { completed, inProgress, planned }

extension StageStatusExtension on StageStatus {
  String get key {
    switch (this) {
      case StageStatus.completed:
        return 'stageCompleted';
      case StageStatus.inProgress:
        return 'stageInProgress';
      case StageStatus.planned:
        return 'stagePlanned';
    }
  }

  Color get color {
    switch (this) {
      case StageStatus.completed:
        return const Color(0xFF10B981);
      case StageStatus.inProgress:
        return const Color(0xFF3B82F6);
      case StageStatus.planned:
        return const Color(0xFF64748B);
    }
  }
}

/// Project Request Statuses (All 10 required statuses)
enum RequestStatus {
  newRequest,
  underReview,
  needMoreInformation,
  quoted,
  accepted,
  inProgress,
  onHold,
  completed,
  rejected,
  cancelled,
}

extension RequestStatusExtension on RequestStatus {
  String get key {
    switch (this) {
      case RequestStatus.newRequest:
        return 'reqStatusNew';
      case RequestStatus.underReview:
        return 'reqStatusUnderReview';
      case RequestStatus.needMoreInformation:
        return 'reqStatusNeedMoreInfo';
      case RequestStatus.quoted:
        return 'reqStatusQuoted';
      case RequestStatus.accepted:
        return 'reqStatusAccepted';
      case RequestStatus.inProgress:
        return 'reqStatusInProgress';
      case RequestStatus.onHold:
        return 'reqStatusOnHold';
      case RequestStatus.completed:
        return 'reqStatusCompleted';
      case RequestStatus.rejected:
        return 'reqStatusRejected';
      case RequestStatus.cancelled:
        return 'reqStatusCancelled';
    }
  }

  Color get color {
    switch (this) {
      case RequestStatus.newRequest:
        return const Color(0xFF6366F1); // Indigo
      case RequestStatus.underReview:
        return const Color(0xFF3B82F6); // Blue
      case RequestStatus.needMoreInformation:
        return const Color(0xFFF59E0B); // Amber
      case RequestStatus.quoted:
        return const Color(0xFF8B5CF6); // Purple
      case RequestStatus.accepted:
        return const Color(0xFF10B981); // Emerald
      case RequestStatus.inProgress:
        return const Color(0xFF0284C7); // Sky blue
      case RequestStatus.onHold:
        return const Color(0xFFEAB308); // Yellow
      case RequestStatus.completed:
        return const Color(0xFF059669); // Dark Green
      case RequestStatus.rejected:
      case RequestStatus.cancelled:
        return const Color(0xFFDC2626); // Red
    }
  }
}

/// Client Review Moderation Status
enum ReviewStatus { pendingApproval, approved, rejected, hidden }

/// Page Lifecycle Status
enum PageLifecycleStatus { active, maintenance, archived }

/// Project Creator Profile & Story
class ProjectCreatorProfileModel {
  final String publicTitle; // "Qopheessaa Pirojektii" / "Project Creator"
  final String roleBackground; // Software Engineering Student
  final String whyStarted;
  final String problemStatement;
  final String solutionStatement;
  final String constraintsAndChallenges;
  final String effortAndTimeCommitment;
  final String futureVision;
  final CreatorAvailability availability;
  final String estimatedResponseTime;
  final String nextProjectIntake;
  final WorkModel workModel;
  final List<String> supportedLanguages; // ['om', 'am', 'en', 'ar']
  final String contactPhone;
  final String contactWhatsApp;
  final String contactTelegram;
  final String contactEmail;

  const ProjectCreatorProfileModel({
    this.publicTitle = 'Qopheessaa Pirojektii',
    this.roleBackground = 'Barataa barnoota kompiitaraa',
    this.whyStarted = 'Appiin kun barattoonni darsiilee Islaamaa salphaatti akka argatan gargaaruuf qophaa\'e.',
    this.problemStatement =
        'Darsiilee Sheekh Adam Tuula bakka tokkotti argachuun rakkisaa ture.',
    this.solutionStatement = 'Appiin kun darsiilee sagalee, viidiyoo, fi barreeffamaa bakka tokkotti walitti qaba.',
    this.constraintsAndChallenges = 'Appii kana hojjechuun yeroo fi baasii gaafata. Haa ta\'u malee, hojii itti fufeera.',
    this.effortAndTimeCommitment = 'Ji\'oota darban keessatti yeroo baay\'een appii kana hojjeessuu fi fooyyessuuf kennameera.',
    this.futureVision = 'Fuulduratti barattoonni darsiilee biroo salphaatti akka argatan appii kana fooyyessuuf karoorfame.',
    this.availability = CreatorAvailability.available,
    this.estimatedResponseTime = 'Sa\'aatii 24 keessatti (Within 24 hours)',
    this.nextProjectIntake =
        'Yeroo ammaa banaadha (Currently accepting requests)',
    this.workModel = WorkModel.remoteOnly,
    this.supportedLanguages = const ['om', 'am', 'en', 'ar'],
    this.contactPhone = '+251 900 000000',
    this.contactWhatsApp = '+251 900 000000',
    this.contactTelegram = '@ProjectCreator_Support',
    this.contactEmail = 'creator.project@example.com',
  });

  Map<String, dynamic> toJson() => {
    'public_title': publicTitle,
    'role_background': roleBackground,
    'why_started': whyStarted,
    'problem_statement': problemStatement,
    'solution_statement': solutionStatement,
    'constraints_challenges': constraintsAndChallenges,
    'effort_commitment': effortAndTimeCommitment,
    'future_vision': futureVision,
    'availability': availability.name,
    'estimated_response_time': estimatedResponseTime,
    'next_project_intake': nextProjectIntake,
    'work_model': workModel.name,
    'supported_languages': supportedLanguages,
    'contact_phone': contactPhone,
    'contact_whatsapp': contactWhatsApp,
    'contact_telegram': contactTelegram,
    'contact_email': contactEmail,
  };

  factory ProjectCreatorProfileModel.fromJson(Map<String, dynamic> json) {
    return ProjectCreatorProfileModel(
      publicTitle: json['public_title'] as String? ?? 'Qopheessaa Pirojektii',
      roleBackground: json['role_background'] as String? ?? '',
      whyStarted: json['why_started'] as String? ?? '',
      problemStatement: json['problem_statement'] as String? ?? '',
      solutionStatement: json['solution_statement'] as String? ?? '',
      constraintsAndChallenges: json['constraints_challenges'] as String? ?? '',
      effortAndTimeCommitment: json['effort_commitment'] as String? ?? '',
      futureVision: json['future_vision'] as String? ?? '',
      availability: CreatorAvailability.values.firstWhere(
        (e) => e.name == json['availability'],
        orElse: () => CreatorAvailability.available,
      ),
      estimatedResponseTime:
          json['estimated_response_time'] as String? ?? 'Within 24 hours',
      nextProjectIntake:
          json['next_project_intake'] as String? ?? 'Currently accepting',
      workModel: WorkModel.values.firstWhere(
        (e) => e.name == json['work_model'],
        orElse: () => WorkModel.remoteOnly,
      ),
      supportedLanguages:
          (json['supported_languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['om', 'am', 'en', 'ar'],
      contactPhone: json['contact_phone'] as String? ?? '',
      contactWhatsApp: json['contact_whatsapp'] as String? ?? '',
      contactTelegram: json['contact_telegram'] as String? ?? '',
      contactEmail: json['contact_email'] as String? ?? '',
    );
  }
}

/// Personal Payment Method Details (CBE, Awash, Oromia Bank, Telebirr, EBirr)
class ProjectSupportPaymentMethod {
  final String providerId; // 'cbe', 'awash', 'oromia', 'telebirr', 'ebirr'
  final String providerName;
  final String? accountHolderName;
  final String? accountNumberOrId;
  final String instructions;
  final bool
  isConfigured; // CRITICAL: False until creator provides verified details

  const ProjectSupportPaymentMethod({
    required this.providerId,
    required this.providerName,
    this.accountHolderName,
    this.accountNumberOrId,
    required this.instructions,
    this.isConfigured = false,
  });

  ProjectSupportPaymentMethod copyWith({
    String? accountHolderName,
    String? accountNumberOrId,
    String? instructions,
    bool? isConfigured,
  }) {
    return ProjectSupportPaymentMethod(
      providerId: providerId,
      providerName: providerName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumberOrId: accountNumberOrId ?? this.accountNumberOrId,
      instructions: instructions ?? this.instructions,
      isConfigured: isConfigured ?? this.isConfigured,
    );
  }

  Map<String, dynamic> toJson() => {
    'provider_id': providerId,
    'provider_name': providerName,
    'account_holder_name': accountHolderName,
    'account_number_or_id': accountNumberOrId,
    'instructions': instructions,
    'is_configured': isConfigured,
  };

  factory ProjectSupportPaymentMethod.fromJson(Map<String, dynamic> json) {
    return ProjectSupportPaymentMethod(
      providerId: json['provider_id'] as String? ?? '',
      providerName: json['provider_name'] as String? ?? '',
      accountHolderName: json['account_holder_name'] as String?,
      accountNumberOrId: json['account_number_or_id'] as String?,
      instructions: json['instructions'] as String? ?? '',
      isConfigured: json['is_configured'] as bool? ?? false,
    );
  }
}

/// Project Development Journey Stage Model
class ProjectDevelopmentStageModel {
  final String id;
  final String name;
  final String description;
  final StageStatus status;
  final String plannedDate;
  final double weightPercentage; // 0.0 to 100.0 (Sum of all must equal 100.0)
  final List<String> evidenceMediaUrls;

  const ProjectDevelopmentStageModel({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.plannedDate,
    required this.weightPercentage,
    this.evidenceMediaUrls = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'status': status.name,
    'planned_date': plannedDate,
    'weight_percentage': weightPercentage,
    'evidence_media_urls': evidenceMediaUrls,
  };

  factory ProjectDevelopmentStageModel.fromJson(Map<String, dynamic> json) {
    return ProjectDevelopmentStageModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: StageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => StageStatus.planned,
      ),
      plannedDate: json['planned_date'] as String? ?? '',
      weightPercentage: (json['weight_percentage'] as num?)?.toDouble() ?? 0.0,
      evidenceMediaUrls:
          (json['evidence_media_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

/// Software Development Services (7 Standard Services)
class SoftwareServiceModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final List<String> deliverables;
  final bool isAvailable;

  const SoftwareServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    this.deliverables = const [],
    this.isAvailable = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'icon_name': iconName,
    'deliverables': deliverables,
    'is_available': isAvailable,
  };

  factory SoftwareServiceModel.fromJson(Map<String, dynamic> json) {
    return SoftwareServiceModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconName: json['icon_name'] as String? ?? 'code',
      deliverables:
          (json['deliverables'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }
}

/// Milestone in a Project Request / Agreement
class ProjectMilestoneModel {
  final String id;
  final String title;
  final String description;
  final String deadline;
  final bool isCompleted;
  final DateTime? completedAt;

  const ProjectMilestoneModel({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    this.isCompleted = false,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'deadline': deadline,
    'is_completed': isCompleted,
    'completed_at': completedAt?.toIso8601String(),
  };

  factory ProjectMilestoneModel.fromJson(Map<String, dynamic> json) {
    return ProjectMilestoneModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      deadline: json['deadline'] as String? ?? '',
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
    );
  }
}

/// Client Project Request Model
class ProjectRequestModel {
  final String id;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final String projectType; // Mobile, Website, Desktop, UI/UX, etc.
  final String projectDescription;
  final String expectedDeliveryTime;
  final String? budget; // Optional! Can submit without budget
  final String desiredFeatures;
  final String additionalInfo;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? quotationNotes;
  final double? quotedAmount;
  final bool hasNda;
  final List<ProjectMilestoneModel> milestones;
  final bool isPortalInvited;
  final String? portalAccessCode;
  final DateTime? portalInvitedAt;

  const ProjectRequestModel({
    required this.id,
    required this.clientName,
    required this.clientEmail,
    required this.clientPhone,
    required this.projectType,
    required this.projectDescription,
    required this.expectedDeliveryTime,
    this.budget,
    this.desiredFeatures = '',
    this.additionalInfo = '',
    this.status = RequestStatus.newRequest,
    required this.createdAt,
    this.updatedAt,
    this.quotationNotes,
    this.quotedAmount,
    this.hasNda = false,
    this.milestones = const [],
    this.isPortalInvited = false,
    this.portalAccessCode,
    this.portalInvitedAt,
  });

  ProjectRequestModel copyWith({
    String? clientName,
    String? clientEmail,
    String? clientPhone,
    String? projectType,
    String? projectDescription,
    String? expectedDeliveryTime,
    String? budget,
    String? desiredFeatures,
    String? additionalInfo,
    RequestStatus? status,
    DateTime? updatedAt,
    String? quotationNotes,
    double? quotedAmount,
    bool? hasNda,
    List<ProjectMilestoneModel>? milestones,
    bool? isPortalInvited,
    String? portalAccessCode,
    DateTime? portalInvitedAt,
  }) {
    return ProjectRequestModel(
      id: id,
      clientName: clientName ?? this.clientName,
      clientEmail: clientEmail ?? this.clientEmail,
      clientPhone: clientPhone ?? this.clientPhone,
      projectType: projectType ?? this.projectType,
      projectDescription: projectDescription ?? this.projectDescription,
      expectedDeliveryTime: expectedDeliveryTime ?? this.expectedDeliveryTime,
      budget: budget ?? this.budget,
      desiredFeatures: desiredFeatures ?? this.desiredFeatures,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      quotationNotes: quotationNotes ?? this.quotationNotes,
      quotedAmount: quotedAmount ?? this.quotedAmount,
      hasNda: hasNda ?? this.hasNda,
      milestones: milestones ?? this.milestones,
      isPortalInvited: isPortalInvited ?? this.isPortalInvited,
      portalAccessCode: portalAccessCode ?? this.portalAccessCode,
      portalInvitedAt: portalInvitedAt ?? this.portalInvitedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'client_name': clientName,
    'client_email': clientEmail,
    'client_phone': clientPhone,
    'project_type': projectType,
    'project_description': projectDescription,
    'expected_delivery_time': expectedDeliveryTime,
    'budget': budget,
    'desired_features': desiredFeatures,
    'additional_info': additionalInfo,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'quotation_notes': quotationNotes,
    'quoted_amount': quotedAmount,
    'has_nda': hasNda,
    'milestones': milestones.map((m) => m.toJson()).toList(),
    'is_portal_invited': isPortalInvited,
    'portal_access_code': portalAccessCode,
    'portal_invited_at': portalInvitedAt?.toIso8601String(),
  };

  factory ProjectRequestModel.fromJson(Map<String, dynamic> json) {
    return ProjectRequestModel(
      id: json['id'] as String? ?? '',
      clientName: json['client_name'] as String? ?? '',
      clientEmail: json['client_email'] as String? ?? '',
      clientPhone: json['client_phone'] as String? ?? '',
      projectType: json['project_type'] as String? ?? '',
      projectDescription: json['project_description'] as String? ?? '',
      expectedDeliveryTime: json['expected_delivery_time'] as String? ?? '',
      budget: json['budget'] as String?,
      desiredFeatures: json['desired_features'] as String? ?? '',
      additionalInfo: json['additional_info'] as String? ?? '',
      status: RequestStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RequestStatus.newRequest,
      ),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      quotationNotes: json['quotation_notes'] as String?,
      quotedAmount: (json['quoted_amount'] as num?)?.toDouble(),
      hasNda: json['has_nda'] as bool? ?? false,
      milestones:
          (json['milestones'] as List<dynamic>?)
              ?.map(
                (m) =>
                    ProjectMilestoneModel.fromJson(m as Map<String, dynamic>),
              )
              .toList() ??
          [],
      isPortalInvited: json['is_portal_invited'] as bool? ?? false,
      portalAccessCode: json['portal_access_code'] as String?,
      portalInvitedAt: json['portal_invited_at'] != null
          ? DateTime.tryParse(json['portal_invited_at'] as String)
          : null,
    );
  }
}

/// Portfolio Project Item
class PortfolioProjectModel {
  final String id;
  final String name;
  final String description;
  final List<String> mediaUrls;
  final List<String> technologiesUsed;
  final List<String> mainFeatures;
  final StageStatus status;
  final String? demoUrl;
  final String? storeUrl;

  const PortfolioProjectModel({
    required this.id,
    required this.name,
    required this.description,
    this.mediaUrls = const [],
    this.technologiesUsed = const [],
    this.mainFeatures = const [],
    required this.status,
    this.demoUrl,
    this.storeUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'media_urls': mediaUrls,
    'technologies_used': technologiesUsed,
    'main_features': mainFeatures,
    'status': status.name,
    'demo_url': demoUrl,
    'store_url': storeUrl,
  };

  factory PortfolioProjectModel.fromJson(Map<String, dynamic> json) {
    return PortfolioProjectModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      mediaUrls:
          (json['media_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      technologiesUsed:
          (json['technologies_used'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      mainFeatures:
          (json['main_features'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      status: StageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => StageStatus.completed,
      ),
      demoUrl: json['demo_url'] as String?,
      storeUrl: json['store_url'] as String?,
    );
  }
}

/// Client Review and Testimonial
class ClientReviewModel {
  final String id;
  final String projectRequestId;
  final String clientName;
  final int rating; // 1 to 5
  final String writtenFeedback;
  final bool allowPublicDisplay;
  final ReviewStatus status;
  final DateTime createdAt;

  const ClientReviewModel({
    required this.id,
    required this.projectRequestId,
    required this.clientName,
    required this.rating,
    required this.writtenFeedback,
    required this.allowPublicDisplay,
    this.status = ReviewStatus.pendingApproval,
    required this.createdAt,
  });

  ClientReviewModel copyWith({
    ReviewStatus? status,
    String? writtenFeedback,
    int? rating,
  }) {
    return ClientReviewModel(
      id: id,
      projectRequestId: projectRequestId,
      clientName: clientName,
      rating: rating ?? this.rating,
      writtenFeedback: writtenFeedback ?? this.writtenFeedback,
      allowPublicDisplay: allowPublicDisplay,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'project_request_id': projectRequestId,
    'client_name': clientName,
    'rating': rating,
    'written_feedback': writtenFeedback,
    'allow_public_display': allowPublicDisplay,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
  };

  factory ClientReviewModel.fromJson(Map<String, dynamic> json) {
    return ClientReviewModel(
      id: json['id'] as String? ?? '',
      projectRequestId: json['project_request_id'] as String? ?? '',
      clientName: json['client_name'] as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      writtenFeedback: json['written_feedback'] as String? ?? '',
      allowPublicDisplay: json['allow_public_display'] as bool? ?? false,
      status: ReviewStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ReviewStatus.pendingApproval,
      ),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// FAQ Item for the Project Support Page
class ProjectSupportFaqModel {
  final String id;
  final String question;
  final String answer;
  final int orderIndex;
  final String category;

  const ProjectSupportFaqModel({
    required this.id,
    required this.question,
    required this.answer,
    required this.orderIndex,
    this.category = 'general',
  });

  ProjectSupportFaqModel copyWith({
    String? question,
    String? answer,
    int? orderIndex,
    String? category,
  }) {
    return ProjectSupportFaqModel(
      id: id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      orderIndex: orderIndex ?? this.orderIndex,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'answer': answer,
    'order_index': orderIndex,
    'category': category,
  };

  factory ProjectSupportFaqModel.fromJson(Map<String, dynamic> json) {
    return ProjectSupportFaqModel(
      id: json['id'] as String? ?? '',
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'general',
    );
  }
}

/// Page Settings & Lifecycle
class PageSettingsModel {
  final PageLifecycleStatus lifecycleStatus;
  final String maintenanceMessage;
  final String archivedNotice;
  final Map<String, bool> sectionVisibility;
  final List<String> sectionOrder;
  final List<String> transparencyExpenseCategories;

  const PageSettingsModel({
    this.lifecycleStatus = PageLifecycleStatus.active,
    this.maintenanceMessage =
        'Fuulli kun fooyya\'iinsaaf yeroof cufameera. Dhiyootti deebina.',
    this.archivedNotice = 'Pirojektichi milkaa\'inaan xumurameera. Deeggarsi haaraan hin barbaachisu.',
    this.sectionVisibility = const {
      'hero': true,
      'story': true,
      'problemsSolutions': true,
      'goalsVision': true,
      'supportersRole': true,
      'religiousMessage': true,
      'media': true,
      'supportTypes': true,
      'paymentMethods': true,
      'transparency': true,
      'developmentJourney': true,
      'softwareServices': true,
      'portfolio': true,
      'clientReviews': true,
      'faq': true,
      'contact': true,
      'thankYou': true,
    },
    this.sectionOrder = const [
      'hero',
      'story',
      'problemsSolutions',
      'goalsVision',
      'supportersRole',
      'religiousMessage',
      'media',
      'supportTypes',
      'paymentMethods',
      'transparency',
      'developmentJourney',
      'softwareServices',
      'portfolio',
      'clientReviews',
      'faq',
      'contact',
      'thankYou',
    ],
    this.transparencyExpenseCategories = const [
      'Kompiitara & Meeshaalee Misooma Sooftiweerii',
      'Hosting, Server & Baasii Database Supabase',
      'Interneeta fi Humna Ibsaa (Power backup)',
      'Meeshaalee Barnootaa fi Kitaabota Qorannoo',
      'Kaffaltii Google Play Store & Apple Developer Account',
    ],
  });

  PageSettingsModel copyWith({
    PageLifecycleStatus? lifecycleStatus,
    String? maintenanceMessage,
    String? archivedNotice,
    Map<String, bool>? sectionVisibility,
    List<String>? sectionOrder,
    List<String>? transparencyExpenseCategories,
  }) {
    return PageSettingsModel(
      lifecycleStatus: lifecycleStatus ?? this.lifecycleStatus,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
      archivedNotice: archivedNotice ?? this.archivedNotice,
      sectionVisibility: sectionVisibility ?? this.sectionVisibility,
      sectionOrder: sectionOrder ?? this.sectionOrder,
      transparencyExpenseCategories:
          transparencyExpenseCategories ?? this.transparencyExpenseCategories,
    );
  }
}

/// Client Portal Update Message
class ClientPortalUpdateModel {
  final String id;
  final String projectRequestId;
  final String senderName;
  final bool isFromCreator;
  final String message;
  final List<String> fileAttachmentUrls;
  final DateTime sentAt;

  const ClientPortalUpdateModel({
    required this.id,
    required this.projectRequestId,
    required this.senderName,
    required this.isFromCreator,
    required this.message,
    this.fileAttachmentUrls = const [],
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'project_request_id': projectRequestId,
    'sender_name': senderName,
    'is_from_creator': isFromCreator,
    'message': message,
    'file_attachment_urls': fileAttachmentUrls,
    'sent_at': sentAt.toIso8601String(),
  };

  factory ClientPortalUpdateModel.fromJson(Map<String, dynamic> json) {
    return ClientPortalUpdateModel(
      id: json['id'] as String? ?? '',
      projectRequestId: json['project_request_id'] as String? ?? '',
      senderName: json['sender_name'] as String? ?? '',
      isFromCreator: json['is_from_creator'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      fileAttachmentUrls:
          (json['file_attachment_urls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      sentAt: json['sent_at'] != null
          ? DateTime.tryParse(json['sent_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Backup Version Snapshot Model
class SupportBackupVersionModel {
  final String versionId;
  final DateTime timestamp;
  final String creatorName;
  final String changeSummary;
  final Map<String, dynamic> snapshotData;

  const SupportBackupVersionModel({
    required this.versionId,
    required this.timestamp,
    required this.creatorName,
    required this.changeSummary,
    required this.snapshotData,
  });
}
