class NotificationPreferences {
  final bool learningMaterials;
  final bool qaReplies;
  final bool examAnnouncements;
  final bool meetingAnnouncements;
  final bool paymentNotifications;
  final bool generalAnnouncements;

  const NotificationPreferences({
    this.learningMaterials = true,
    this.qaReplies = true,
    this.examAnnouncements = true,
    this.meetingAnnouncements = true,
    this.paymentNotifications = true,
    this.generalAnnouncements = true,
  });

  NotificationPreferences copyWith({
    bool? learningMaterials,
    bool? qaReplies,
    bool? examAnnouncements,
    bool? meetingAnnouncements,
    bool? paymentNotifications,
    bool? generalAnnouncements,
  }) {
    return NotificationPreferences(
      learningMaterials: learningMaterials ?? this.learningMaterials,
      qaReplies: qaReplies ?? this.qaReplies,
      examAnnouncements: examAnnouncements ?? this.examAnnouncements,
      meetingAnnouncements: meetingAnnouncements ?? this.meetingAnnouncements,
      paymentNotifications: paymentNotifications ?? this.paymentNotifications,
      generalAnnouncements: generalAnnouncements ?? this.generalAnnouncements,
    );
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      learningMaterials: json['learning_materials'] as bool? ?? true,
      qaReplies: json['qa_replies'] as bool? ?? true,
      examAnnouncements: json['exam_announcements'] as bool? ?? true,
      meetingAnnouncements: json['meeting_announcements'] as bool? ?? true,
      paymentNotifications: json['payment_notifications'] as bool? ?? true,
      generalAnnouncements: json['general_announcements'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'learning_materials': learningMaterials,
      'qa_replies': qaReplies,
      'exam_announcements': examAnnouncements,
      'meeting_announcements': meetingAnnouncements,
      'payment_notifications': paymentNotifications,
      'general_announcements': generalAnnouncements,
    };
  }
}

typedef NotificationPreferencesModel = NotificationPreferences;
