import 'dart:convert';

import 'package:flutter/services.dart';

List<String> _strings(Object? v) => (v as List<dynamic>? ?? <dynamic>[]).cast<String>();

/// 'student', 'teacher' or 'both' in the sample data.
bool _serves(String audience, String role) => audience == 'both' || audience == role;

class Place {
  Place.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      category = j['category'] as String,
      categoryLabel = j['categoryLabel'] as String,
      name = j['name'] as String,
      serviceName = j['serviceName'] as String,
      summary = j['summary'] as String,
      whatToDo = j['whatToDo'] as String,
      ageLimit = j['ageLimit'] as String?,
      audienceLabel = j['audienceLabel'] as String,
      audienceRole = j['audienceRole'] as String,
      isFree = j['feeType'] == 'free',
      feeLabel = j['feeLabel'] as String,
      generalLocation = j['generalLocation'] as String,
      fullAddress = j['fullAddress'] as String,
      workingHours = j['workingHours'] as String,
      phoneLabel = j['phoneLabel'] as String?,
      services = _strings(j['services']),
      route = j['hikingRoute'] == null
          ? null
          : (
              start: j['hikingRoute']['startPoint'] as String,
              distance: j['hikingRoute']['distanceLabel'] as String,
              duration: j['hikingRoute']['durationLabel'] as String,
              difficulty: j['hikingRoute']['difficultyLabel'] as String,
            );

  final String id, category, categoryLabel, name, serviceName, summary, whatToDo;
  final String? ageLimit;
  final String audienceLabel, audienceRole;
  final bool isFree;
  final String feeLabel, generalLocation, fullAddress, workingHours;
  final String? phoneLabel;
  final List<String> services;
  final ({String start, String distance, String duration, String difficulty})? route;
}

class LocalEvent {
  LocalEvent.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      title = j['title'] as String,
      categoryLabel = j['categoryLabel'] as String,
      date = DateTime.parse(j['dateIso'] as String),
      dateLabel = j['dateLabel'] as String,
      timeLabel = j['timeLabel'] as String,
      locationLabel = j['locationLabel'] as String,
      fullAddress = j['fullAddress'] as String,
      organizer = j['organizer'] as String,
      isFree = j['feeType'] == 'free',
      feeLabel = j['feeLabel'] as String,
      ageLimit = j['ageLimit'] as String?,
      summary = j['summary'] as String,
      registrationNote = j['registrationNote'] as String;

  final String id, title, categoryLabel;
  final DateTime date;
  final String dateLabel, timeLabel, locationLabel, fullAddress, organizer;
  final bool isFree;
  final String feeLabel;
  final String? ageLimit;
  final String summary, registrationNote;
}

/// A 1–3 minute calming exercise. Each step starts at [ExerciseStep.atSeconds].
class Exercise {
  Exercise.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      title = j['title'] as String,
      seconds = j['durationSeconds'] as int,
      durationLabel = j['durationLabel'] as String,
      targetRole = j['targetRole'] as String,
      categoryLabel = j['categoryLabel'] as String,
      summary = j['summary'] as String,
      steps = (j['steps'] as List<dynamic>)
          .map(
            (dynamic s) => (
              atSeconds: s['atSeconds'] as int,
              title: s['title'] as String,
              instruction: s['instruction'] as String,
            ),
          )
          .toList();

  final String id, title;
  final int seconds;
  final String durationLabel, targetRole, categoryLabel, summary;
  final List<ExerciseStep> steps;
}

typedef ExerciseStep = ({int atSeconds, String title, String instruction});

class Volunteering {
  Volunteering.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      title = j['title'] as String,
      focusLabel = j['focusLabel'] as String,
      organizer = j['organizer'] as String,
      ageLimit = j['ageLimit'] as String,
      durationLabel = j['durationLabel'] as String,
      scheduleLabel = j['scheduleLabel'] as String,
      locationLabel = j['locationLabel'] as String,
      fullAddress = j['fullAddress'] as String,
      summary = j['summary'] as String,
      tasks = _strings(j['tasks']),
      howToJoin = _strings(j['registrationGuide']),
      contactHint = j['contactHint'] as String;

  final String id, title, focusLabel, organizer, ageLimit, durationLabel, scheduleLabel;
  final String locationLabel, fullAddress, summary;
  final List<String> tasks, howToJoin;
  final String contactHint;
}

class Program {
  Program.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      kindLabel = j['kindLabel'] as String,
      title = j['title'] as String,
      targetAudience = j['targetAudience'] as String,
      audienceRole = j['audienceRole'] as String,
      daysLabel = j['eventDaysLabel'] as String,
      isFree = j['feeType'] == 'free',
      feeLabel = j['feeLabel'] as String,
      organizer = j['organizer'] as String,
      scheduleLabel = j['scheduleLabel'] as String,
      formatLabel = j['formatLabel'] as String,
      location = j['locationOrOnline'] as String,
      deadline = j['registrationDeadline'] as String,
      closesAt = _deadline(j['registrationDeadline'] as String),
      howToRegister = _strings(j['howToRegister']),
      contactHint = j['contactHint'] as String,
      summary = j['summary'] as String;

  final String id, kindLabel, title, targetAudience, audienceRole, daysLabel;
  final bool isFree;
  final String feeLabel, organizer, scheduleLabel, formatLabel, location, deadline;
  final List<String> howToRegister;
  final String contactHint, summary;

  /// Registration close time read from "2026 оны 12-р сарын 12-ны 18:00 хүртэл"; null if unreadable.
  final DateTime? closesAt;

  bool get isOpen => closesAt == null || DateTime.now().isBefore(closesAt!);

  static DateTime? _deadline(String text) {
    final RegExpMatch? m = RegExp(r'(\d{4}) оны (\d+)-р сарын (\d+)-\S+ (\d+):(\d+)').firstMatch(text);
    if (m == null) return null;
    final List<int> n = <int>[for (int i = 1; i <= 5; i++) int.parse(m.group(i)!)];
    return DateTime(n[0], n[1], n[2], n[3], n[4]);
  }
}

typedef QuizOption = ({String letter, String text, String tag});
typedef QuizQuestion = ({int number, String scenario, List<QuizOption> options});
typedef QuizTag = ({String title, String phrase, String description, int barColor});

/// The ten-scenario "Quiz асуулт" for one role. Each answer counts toward one of four approaches.
class QuizSet {
  QuizSet.fromJson(Map<String, dynamic> j)
    : tags = _strings(j['tags']),
      meta = (j['meta'] as Map<String, dynamic>).map(
        (String k, dynamic m) => MapEntry<String, QuizTag>(k, (
          title: m['title'] as String,
          phrase: m['lowercasePhrase'] as String,
          description: m['description'] as String,
          barColor: int.parse('FF${(m['barColor'] as String).substring(1)}', radix: 16),
        )),
      ),
      questions = (j['questions'] as List<dynamic>)
          .map(
            (dynamic q) => (
              number: q['number'] as int,
              scenario: q['scenario'] as String,
              options: (q['options'] as List<dynamic>)
                  .map(
                    (dynamic o) => (letter: o['letter'] as String, text: o['text'] as String, tag: o['tag'] as String),
                  )
                  .toList(),
            ),
          )
          .toList();

  final List<String> tags;
  final Map<String, QuizTag> meta;
  final List<QuizQuestion> questions;
}

/// Places, events, exercises, volunteering, programs and the quiz (assets/data/opportunities.json).
/// All sample data from the prototype. Loaded once.
class Opportunities {
  Opportunities._(Map<String, dynamic> j)
    : placeCategories = (j['placeCategories'] as List<dynamic>)
          .map((dynamic c) => (id: c['id'] as String, label: c['label'] as String))
          .toList(),
      places = (j['places'] as List<dynamic>).map((dynamic p) => Place.fromJson(p as Map<String, dynamic>)).toList(),
      events = (j['events'] as List<dynamic>)
          .map((dynamic e) => LocalEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      exercises = (j['exercises'] as List<dynamic>)
          .map((dynamic e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      volunteering = (j['volunteering'] as List<dynamic>)
          .map((dynamic v) => Volunteering.fromJson(v as Map<String, dynamic>))
          .toList(),
      programs = (j['programs'] as List<dynamic>)
          .map((dynamic p) => Program.fromJson(p as Map<String, dynamic>))
          .toList(),
      studentQuiz = QuizSet.fromJson(j['quiz']['student'] as Map<String, dynamic>),
      teacherQuiz = QuizSet.fromJson(j['quiz']['teacher'] as Map<String, dynamic>);

  final List<({String id, String label})> placeCategories;
  final List<Place> places;
  final List<LocalEvent> events;
  final List<Exercise> exercises;
  final List<Volunteering> volunteering;
  final List<Program> programs;
  final QuizSet studentQuiz, teacherQuiz;

  List<Exercise> exercisesFor(String role) => exercises.where((Exercise e) => _serves(e.targetRole, role)).toList();
  List<Program> programsFor(String role) =>
      programs.where((Program p) => p.isOpen && _serves(p.audienceRole, role)).toList();
  List<Place> placesFor(String role) => places.where((Place p) => _serves(p.audienceRole, role)).toList();

  static Future<Opportunities>? _loading;

  static Future<Opportunities> load() => _loading ??= rootBundle
      .loadString('assets/data/opportunities.json')
      .then((String s) => Opportunities._(jsonDecode(s) as Map<String, dynamic>));
}
