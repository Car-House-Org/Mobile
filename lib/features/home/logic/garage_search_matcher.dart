import 'dart:math' as math;

import 'package:car_house_app/features/home/data/models/garage_model.dart';

typedef SmartSearchMatcher = GarageSearchMatcher;

class GarageSearchMatcher {
  GarageSearchMatcher._();

  static const Map<String, String> _arabicAliases = {
    'الشروق': 'shorouk',
    'شروق': 'shorouk',
    'مدينة نصر': 'nasr city',
    'نصر': 'nasr',
    'القاهرة الجديدة': 'new cairo',
    'التجمع': 'new cairo',
    'بانوراما': 'panorama',
    'سيتي ستارز': 'citystars',
    'سيتي': 'city',
    'سنتر': 'center',
    'سكاي': 'sky',
    'جرين': 'green',
    'بلازا': 'plaza',
    'مول': 'mall',
    'جراج': 'garage',
    'باركنج': 'parking',
    'عباس العقاد': 'abbas el akkad',
    'العقاد': 'akkad',
    'جنينة': 'genena',
    'بوينت': 'point',
    'كونكورد': 'concord',
    'فيستيفال': 'festival',
    'كايرو': 'cairo',
    'الكل': 'all',
  };

  static String normalize(String text) {
    var result = text.trim().toLowerCase();
    for (final entry in _arabicAliases.entries) {
      result = result.replaceAll(entry.key, ' ${entry.value} ');
    }
    result = result
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    result = result
        .replaceAll(
          RegExp(r'\b(shrouk|shorok|sherouk|shoruk|shrouq|shrok)\b'),
          'shorouk',
        )
        .replaceAll(RegExp(r'\b(akkad|aqad|akad|aqqad)\b'), 'akkad')
        .replaceAll(RegExp(r'\bgeneina\b'), 'genena');
    return result;
  }

  static int scoreGarageMatch(
    GarageModel garage,
    String query, {
    required bool includeArea,
  }) {
    final rawTarget =
        includeArea ? '${garage.name} ${garage.area}' : garage.name;
    return scoreTextMatch(
      rawTarget,
      query,
      acronymSourceText: garage.name,
    );
  }

  static int scoreTextMatch(
    String targetText,
    String query, {
    String? acronymSourceText,
  }) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.isEmpty) {
      return 1;
    }

    final normalizedTarget = normalize(targetText);
    if (normalizedTarget.isEmpty) {
      return 0;
    }

    final normalizedPrimary = normalize(acronymSourceText ?? targetText);
    final primaryWords =
        normalizedPrimary.split(' ').where((w) => w.isNotEmpty).toList();
    final targetWords =
        normalizedTarget.split(' ').where((w) => w.isNotEmpty).toList();
    final compactTarget = normalizedTarget.replaceAll(' ', '');
    final nameAcronym = primaryWords.map((w) => w[0]).join();

    final queryTokens =
        normalizedQuery.split(' ').where((t) => t.isNotEmpty).toList();
    if (queryTokens.isEmpty) {
      return 1;
    }

    var totalScore = 0;
    for (final token in queryTokens) {
      final tokenScore = _scoreToken(
        token: token,
        normalizedTarget: normalizedTarget,
        compactTarget: compactTarget,
        targetWords: targetWords,
        nameAcronym: nameAcronym,
      );
      if (tokenScore == 0) {
        return 0;
      }
      totalScore += tokenScore;
    }

    if (normalizedPrimary.startsWith(normalizedQuery)) {
      totalScore += 30;
    } else if (normalizedTarget.contains(normalizedQuery)) {
      totalScore += 15;
    }

    return totalScore;
  }

  static int _scoreToken({
    required String token,
    required String normalizedTarget,
    required String compactTarget,
    required List<String> targetWords,
    required String nameAcronym,
  }) {
    var best = 0;

    for (final word in targetWords) {
      if (word == token) {
        return 110;
      }
      if (word.startsWith(token)) {
        best = math.max(best, 100);
      }
    }
    if (best >= 100) {
      return best;
    }

    if (normalizedTarget.contains(token) || compactTarget.contains(token)) {
      best = math.max(best, 85);
    }

    final tokenSkeleton = _consonantSkeleton(token);
    if (tokenSkeleton.length >= 3) {
      for (final word in targetWords) {
        final wordSkeleton = _consonantSkeleton(word);
        if (wordSkeleton.startsWith(tokenSkeleton) ||
            wordSkeleton.contains(tokenSkeleton)) {
          best = math.max(best, 75);
          break;
        }
      }
    }

    if (token.length >= 2 &&
        (nameAcronym.startsWith(token) || nameAcronym.contains(token))) {
      best = math.max(best, 65);
    }

    if (token.length >= 3) {
      final maxDistance = token.length >= 6 ? 2 : 1;
      for (final word in targetWords) {
        if (word.length < 3) {
          continue;
        }
        if ((word.length - token.length).abs() <= maxDistance &&
            _damerauLevenshtein(token, word) <= maxDistance) {
          best = math.max(best, 50);
          break;
        }
        if (token.length >= 5 && word.length > token.length) {
          final prefix = word.substring(0, token.length);
          if (_damerauLevenshtein(token, prefix) <= maxDistance) {
            best = math.max(best, 50);
            break;
          }
        }
      }
    }

    return best;
  }

  static String _consonantSkeleton(String word) {
    final buffer = StringBuffer();
    String? prev;
    for (var i = 0; i < word.length; i++) {
      final ch = word[i];
      if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
        continue;
      }
      if (ch != prev) {
        buffer.write(ch);
        prev = ch;
      }
    }
    return buffer.toString();
  }

  static int _damerauLevenshtein(String a, String b) {
    final lenA = a.length;
    final lenB = b.length;
    if ((lenA - lenB).abs() > 2) {
      return 3;
    }

    final dp = List<List<int>>.generate(
      lenA + 1,
      (_) => List<int>.filled(lenB + 1, 0),
    );

    for (var i = 0; i <= lenA; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= lenB; j++) {
      dp[0][j] = j;
    }

    for (var i = 1; i <= lenA; i++) {
      for (var j = 1; j <= lenB; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        var value = math.min(
          math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
          dp[i - 1][j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) {
          value = math.min(value, dp[i - 2][j - 2] + 1);
        }
        dp[i][j] = value;
      }
    }

    return dp[lenA][lenB];
  }
}
