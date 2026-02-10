import 'student.dart'; // Import model Student cũ của bạn

enum FilterType { all, completed, inProgress, notStarted, byClass }

class EmailData {
  final List<Student> recipients;
  final String subject;
  final String content;
  final FilterType filter;
  final bool includeQR;
  final String? campaignId;

  EmailData({
    required this.recipients,
    required this.subject,
    required this.content,
    required this.filter,
    required this.includeQR,
    this.campaignId,
  });
}

class EmailTemplate {
  final String id;
  final String name;
  final String subject;
  final String content;

  EmailTemplate(this.id, this.name, this.subject, this.content);
}