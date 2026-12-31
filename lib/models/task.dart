import '../services/task_quality_engine.dart';
import 'package:uuid/uuid.dart';

class Task {
  final String id;
  // Identifies one daily assignment; null means an unassigned/catalog task or
  // a legacy record whose assignment identity is unknown. Never infer on read.
  final String? assignmentId;
  final String title;
  final String category; // mind, body, growth, calm, health
  final bool isCustom;
  final String difficulty; // easy, medium, hard
  final int durationMinutes;
  final int? durationSeconds;
  final bool aiSuggested;
  final bool premiumOnly;
  final bool isSpecial;

  const Task({
    required this.id,
    this.assignmentId,
    required this.title,
    required this.category,
    this.isCustom = false,
    this.difficulty = 'easy',
    this.durationMinutes = 5,
    this.durationSeconds,
    this.aiSuggested = false,
    this.premiumOnly = false,
    this.isSpecial = false,
  });

  int get totalDurationSeconds {
    final raw = durationSeconds ?? (durationMinutes * 60);
    return raw.clamp(1, 360000);
  }

  Task withAssignmentId(String? value) => Task(
    id: id,
    assignmentId: value,
    title: title,
    category: category,
    isCustom: isCustom,
    difficulty: difficulty,
    durationMinutes: durationMinutes,
    durationSeconds: durationSeconds,
    aiSuggested: aiSuggested,
    premiumOnly: premiumOnly,
    isSpecial: isSpecial,
  );

  // Only call at a new selection/append/replacement boundary, never on save.
  Task newAssignment() => withAssignmentId(const Uuid().v4());

  bool hasSameAssignment(Task? other) =>
      assignmentId != null &&
      other != null &&
      assignmentId == other.assignmentId &&
      id == other.id;

  int get xpReward {
    final base = switch (difficulty) {
      'hard' => 8,
      'medium' => 6,
      _ => 5,
    };
    return isSpecial ? base + 2 : base;
  }

  factory Task.fromMap(Map<String, dynamic> m) {
    final rawAssignmentId = m['assignmentId'];
    final difficulty = _normalizeDifficulty(m['difficulty'] as String?);
    final category = m['category'] as String? ?? 'mind';
    final rawTitle = (m['title'] as String?) ?? '';
    final isCustom = (m['isCustom'] as bool?) ?? false;
    final assignmentId =
        rawAssignmentId is String && rawAssignmentId.trim().isNotEmpty
        ? rawAssignmentId
        : null;
    // The user's own tasks and tasks already placed in a day are stored values,
    // not raw catalog input. Rewriting their title or duration on every load
    // would silently replace what the user saved.
    final isStoredTask =
        rawTitle.trim().isNotEmpty && (isCustom || assignmentId != null);
    final normalizedSeconds = _normalizeDurationSeconds(
      (m['durationSeconds'] as num?)?.toInt(),
    );
    final effectiveDurationSeconds = isCustom
        ? normalizedSeconds
        : durationSecondsFromTitle(rawTitle) ?? normalizedSeconds;
    final rawMinutes = (m['durationMinutes'] as num?)?.toInt();
    final normalizedMinutes =
        isStoredTask &&
            effectiveDurationSeconds == null &&
            rawMinutes != null &&
            rawMinutes > 0
        ? rawMinutes.clamp(1, 120)
        : _normalizeDuration(
            difficulty,
            rawMinutes,
            durationSeconds: effectiveDurationSeconds,
          );
    final totalSeconds = effectiveDurationSeconds ?? (normalizedMinutes * 60);
    final title = isStoredTask
        ? rawTitle.trim()
        : TaskQualityEngine.sanitize(
            rawTitle: rawTitle,
            category: category,
            durationSeconds: totalSeconds,
          ).title;
    return Task(
      id: m['id'] as String,
      assignmentId: assignmentId,
      title: title,
      category: category,
      isCustom: isCustom,
      difficulty: difficulty,
      durationMinutes: normalizedMinutes,
      durationSeconds: effectiveDurationSeconds,
      aiSuggested: (m['aiSuggested'] as bool?) ?? false,
      premiumOnly: (m['premiumOnly'] as bool?) ?? false,
      isSpecial: (m['isSpecial'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    if (assignmentId != null) 'assignmentId': assignmentId,
    'title': title,
    'category': category,
    'isCustom': isCustom,
    'difficulty': difficulty,
    'durationMinutes': durationMinutes,
    'durationSeconds': durationSeconds,
    'aiSuggested': aiSuggested,
    'premiumOnly': premiumOnly,
    'isSpecial': isSpecial,
  };
}

/// Clamp remote task durations to sensible ranges so overly long tasks
/// from Firestore don't degrade UX.
String _normalizeDifficulty(String? raw) {
  final value = (raw ?? 'easy').toLowerCase();
  if (value == 'medium' || value == 'hard' || value == 'easy') return value;
  return 'easy';
}

int _normalizeDuration(String difficulty, int? raw, {int? durationSeconds}) {
  if (durationSeconds != null && durationSeconds > 0) {
    return (durationSeconds / 60).ceil().clamp(1, 120);
  }

  const defaults = {'easy': 5, 'medium': 8, 'hard': 12};
  const mins = {'easy': 3, 'medium': 5, 'hard': 8};
  const maxs = {'easy': 8, 'medium': 12, 'hard': 18};

  final base = defaults[difficulty] ?? 7;
  final value = (raw ?? base).clamp(-9999, 9999);
  final min = mins[difficulty] ?? 4;
  final max = maxs[difficulty] ?? 15;
  // If backend sent 0/negative or absurdly high numbers, fall back to default.
  if (value <= 0) return base;
  return value.clamp(min, max);
}

int? _normalizeDurationSeconds(int? raw) {
  if (raw == null) return null;
  if (raw <= 0) return null;
  return raw.clamp(1, 360000);
}

/// Reads an explicit duration such as "3 minutes" or "1 dk 30 saniye".
int? durationSecondsFromTitle(String rawTitle) {
  if (rawTitle.trim().isEmpty) return null;

  final compound = RegExp(
    r'(\d+)\s*(?:dk|dakika|minutes?|mins?|minutos?|minuten?)\s+(\d+)\s*(?:seconds?|secs?|saniye|segundos?|sekunden)',
    caseSensitive: false,
  ).allMatches(rawTitle);
  if (compound.isNotEmpty) {
    final last = compound.last;
    final minutes = int.tryParse(last.group(1)!) ?? 0;
    final seconds = int.tryParse(last.group(2)!) ?? 0;
    final total = minutes * 60 + seconds;
    if (total > 0) return total.clamp(1, 360000);
  }

  final matches = RegExp(
    r'(\d+)\s*(?:-\s*)?(seconds?|secs?|sec|saniye|dakika(?:lık)?|minutes?|mins?|min|segundos?|minutos?|sekunden|minute?n?)',
    caseSensitive: false,
  ).allMatches(rawTitle);

  if (matches.isEmpty) return null;

  final match = matches.last;
  final value = int.tryParse(match.group(1) ?? '');
  final unit = (match.group(2) ?? '').toLowerCase();
  if (value == null || value <= 0) return null;

  if (unit.startsWith('min') ||
      unit.startsWith('dakika') ||
      unit.startsWith('minute')) {
    return (value * 60).clamp(1, 360000);
  }
  return value.clamp(1, 360000);
}
