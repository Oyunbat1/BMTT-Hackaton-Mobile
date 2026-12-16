import 'dart:convert';

import 'package:flutter/services.dart';

/// A short guided tip (the prototype calls these videos; there is no video file yet, so the app shows
/// the steps as text).
class SupportVideo {
  SupportVideo.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      topic = j['topic'] as String,
      topicLabel = j['topicLabel'] as String,
      targetRole = j['targetRole'] as String,
      audienceLabel = j['audienceHighlightLabel'] as String,
      title = j['title'] as String,
      description = j['shortDescription'] as String,
      takeaways = (j['keyTakeaways'] as List<dynamic>).cast<String>(),
      steps = (j['captions'] as List<dynamic>)
          .map((dynamic c) => (heading: c['heading'] as String, line: c['line'] as String))
          .toList();

  final String id;
  final String topic;
  final String topicLabel;
  final String targetRole;
  final String audienceLabel;
  final String title;
  final String description;
  final List<String> takeaways;
  final List<({String heading, String line})> steps;
}

class AdvicePost {
  AdvicePost.fromJson(Map<String, dynamic> j)
    : title = j['title'] as String,
      summary = j['summary'] as String,
      topicTag = j['topicTag'] as String,
      readTimeLabel = j['readTimeLabel'] as String,
      content = (j['content'] as List<dynamic>).cast<String>();

  final String title;
  final String summary;
  final String topicTag;
  final String readTimeLabel;
  final List<String> content;
}

/// An entry of the "Сэтгэл зүйч" list: a real helpline (108, 1800-2000) or the app's own reading tips.
class Psychologist {
  Psychologist.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      title = j['title'] as String,
      organization = j['organization'] as String,
      specialization = j['specialization'] as String,
      audienceRole = j['audienceRole'] as String,
      audienceLabel = j['audienceLabel'] as String,
      formatLabel = j['formatSummaryLabel'] as String,
      feeLabel = j['feeLabel'] as String,
      experienceLabel = j['experienceLabel'] as String,
      shortBio = j['shortBio'] as String,
      workPhone = j['workPhone'] as String?,
      advicePosts = (j['advicePosts'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic p) => AdvicePost.fromJson(p as Map<String, dynamic>))
          .toList();

  final String id;
  final String name;
  final String title;
  final String organization;
  final String specialization;

  /// 'student', 'teacher' or 'both'
  final String audienceRole;
  final String audienceLabel;
  final String formatLabel;
  final String feeLabel;
  final String experienceLabel;
  final String shortBio;
  final String? workPhone;
  final List<AdvicePost> advicePosts;

  bool servesRole(String role) => audienceRole == role || audienceRole == 'both';
}

/// The bundled tips, videos and psychologists (assets/data/support_content.json). Loaded once.
class SupportContent {
  SupportContent._(this.videos, this.psychologists);

  final List<SupportVideo> videos;
  final List<Psychologist> psychologists;

  static Future<SupportContent>? _loading;

  static Future<SupportContent> load() => _loading ??= () async {
    final Map<String, dynamic> j =
        jsonDecode(await rootBundle.loadString('assets/data/support_content.json')) as Map<String, dynamic>;
    return SupportContent._(
      (j['videos'] as List<dynamic>).map((dynamic v) => SupportVideo.fromJson(v as Map<String, dynamic>)).toList(),
      (j['psychologists'] as List<dynamic>)
          .map((dynamic p) => Psychologist.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }();
}
