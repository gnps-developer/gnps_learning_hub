// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// A tool to generate Punjabi voiceover audio files using Google Translate TTS.
/// 
/// Usage:
///   dart tools/promotionaudio/generate_voiceover.dart [output_directory] [segment_filter]
void main(List<String> args) async {
  final scriptFile = File('tools/promotionaudio/voiceover_script.json');
  if (!scriptFile.existsSync()) {
    print('Error: tools/promotionaudio/voiceover_script.json not found.');
    exit(1);
  }

  String outputDirPath = 'exports/voiceover';
  String? segmentFilter;

  if (args.isNotEmpty) {
    // Check if first arg is an output dir or a segment filter
    if (args[0].contains('/') || args[0].contains('\\') || args[0] == 'exports' || args[0].startsWith('exports/')) {
      outputDirPath = args[0];
      if (args.length > 1) {
        segmentFilter = args[1];
      }
    } else {
      segmentFilter = args[0];
    }
  }

  final outputDir = Directory(outputDirPath);

  if (segmentFilter == null) {
    if (outputDir.existsSync()) {
      print('Cleaning output directory: ${outputDir.path}...');
      outputDir.deleteSync(recursive: true);
    }
  }
  outputDir.createSync(recursive: true);

  final scriptData = jsonDecode(scriptFile.readAsStringSync());
  final segments = scriptData['segments'] as List;
  final lang = scriptData['language'] ?? 'pa';

  final client = HttpClient();
  
  try {
    var generatedCount = 0;
    for (final segment in segments) {
      final id = segment['id'].toString();
      final text = segment['text'].toString();

      if (segmentFilter != null) {
        if (!id.contains(segmentFilter) && !id.startsWith(segmentFilter)) {
          continue;
        }
      }

      final fileName = '$id.mp3';
      final outputFile = File('${outputDir.path}/$fileName');

      print('Generating $fileName for text: "$text"...');
      
      final url = Uri.parse(
        'https://translate.google.com/translate_tts?ie=UTF-8&tl=$lang&client=tw-ob&q=${Uri.encodeComponent(text)}'
      );

      final request = await client.getUrl(url);
      request.headers.add('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36');
      
      final response = await request.close();
      
      if (response.statusCode == 200) {
        final bytes = await response.expand((b) => b).toList();
        await outputFile.writeAsBytes(bytes);
        print('✅ Saved: ${outputFile.path}');
        generatedCount++;
      } else {
        print('❌ Failed to generate $id: ${response.statusCode} ${response.reasonPhrase}');
      }
    }
    print('\nDone! Generated $generatedCount segment(s) in ${outputDir.path}');
  } catch (e) {
    print('Error occurred: $e');
  } finally {
    client.close();
  }
}
