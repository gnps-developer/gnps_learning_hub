// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() {
  final root = Directory.current.path;
  final referenceFile = File('$root/assets/data/emoji_reference.json');
  final rawJson = jsonDecode(referenceFile.readAsStringSync()) as Map<String, dynamic>;

  final Map<String, String> masterEmojiMap = {};
  for (final entry in rawJson.entries) {
    if (entry.value is Map) {
      masterEmojiMap[entry.key] = entry.value['emoji'] as String;
    } else if (entry.value is String) {
      masterEmojiMap[entry.key] = entry.value as String;
    }
  }

  final allowedEmojis = masterEmojiMap.values.toSet().toList();

  print('Master emoji reference loaded: ${masterEmojiMap.length} words, ${allowedEmojis.length} unique emojis.');

  // 1. Process matching_images.json
  final matchingImagesFile = File('$root/assets/data/lessons/matching_images.json');
  if (matchingImagesFile.existsSync()) {
    final json = jsonDecode(matchingImagesFile.readAsStringSync()) as Map<String, dynamic>;
    final sections = json['sections'] as List;

    int removedTasks = 0;
    int updatedTasks = 0;

    for (final section in sections) {
      final tasks = section['tasks'] as List;
      final remainingTasks = <dynamic>[];

      for (final task in tasks) {
        final type = task['type'] as String;
        if (type == 'matchingPictures') {
          final content = task['content'] as Map<String, dynamic>;
          final word = content['word'] as String;

          if (!masterEmojiMap.containsKey(word)) {
            print('❌ Removing matchingPictures task "${task['id']}" because word "$word" was removed from emoji_reference.json');
            removedTasks++;
            continue; // Remove task
          }

          final newCorrectEmoji = masterEmojiMap[word]!;
          if (content['correctEmoji'] != newCorrectEmoji) {
            print('✏️ Updating correctEmoji for "$word" in task "${task['id']}": ${content['correctEmoji']} -> $newCorrectEmoji');
            content['correctEmoji'] = newCorrectEmoji;
            updatedTasks++;
          }

          // Check distractors
          final distractors = (content['distractorEmojis'] as List).cast<String>();
          final validDistractors = <String>[];
          bool distractorChanged = false;

          for (final dist in distractors) {
            if (allowedEmojis.contains(dist) && dist != newCorrectEmoji) {
              validDistractors.add(dist);
            } else {
              distractorChanged = true;
            }
          }

          // If distractor was removed or invalid, pick replacement from allowedEmojis
          if (distractors.length != 3 || distractorChanged || validDistractors.length < 3) {
            int poolIdx = 0;
            while (validDistractors.length < 3 && poolIdx < allowedEmojis.length) {
              final candidate = allowedEmojis[poolIdx];
              if (candidate != newCorrectEmoji && !validDistractors.contains(candidate)) {
                validDistractors.add(candidate);
              }
              poolIdx++;
            }
            print('✏️ Updated distractors for "$word" in task "${task['id']}": ${content['distractorEmojis']} -> $validDistractors');
            content['distractorEmojis'] = validDistractors;
            updatedTasks++;
          }
        }
        remainingTasks.add(task);
      }
      section['tasks'] = remainingTasks;
    }

    final encoder = JsonEncoder.withIndent('  ');
    matchingImagesFile.writeAsStringSync('${encoder.convert(json)}\n');
    print('✅ Saved matching_images.json: removed $removedTasks tasks, updated $updatedTasks tasks.');
  }

  // 2. Process spelling.json
  final spellingFile = File('$root/assets/data/lessons/spelling.json');
  if (spellingFile.existsSync()) {
    final json = jsonDecode(spellingFile.readAsStringSync()) as Map<String, dynamic>;
    final sections = json['sections'] as List;

    int updatedSpelling = 0;
    int removedSpellingTasks = 0;

    for (final section in sections) {
      final tasks = section['tasks'] as List;
      final remainingTasks = <dynamic>[];

      for (final task in tasks) {
        final type = task['type'] as String;
        if (type == 'spelling') {
          final content = task['content'] as Map<String, dynamic>;
          final targetWord = content['targetWord'] as String;
          
          if (!masterEmojiMap.containsKey(targetWord)) {
            print('❌ Removing spelling task "${task['id']}" for "$targetWord" because it was removed from emoji_reference.json');
            removedSpellingTasks++;
            continue; // Completely remove task from spelling.json
          }

          final newEmoji = masterEmojiMap[targetWord]!;
          if (content['emoji'] != newEmoji) {
            print('✏️ Updating emoji for "$targetWord" in spelling task "${task['id']}": ${content['emoji']} -> $newEmoji');
            content['emoji'] = newEmoji;
            updatedSpelling++;
          }
        }
        remainingTasks.add(task);
      }
      section['tasks'] = remainingTasks;
    }

    final encoder = JsonEncoder.withIndent('  ');
    spellingFile.writeAsStringSync('${encoder.convert(json)}\n');
    print('✅ Saved spelling.json: updated $updatedSpelling spelling emojis, removed $removedSpellingTasks spelling tasks completely.');
  }
}
