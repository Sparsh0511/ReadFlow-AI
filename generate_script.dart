import 'dart:io';

void main() {
  final dir = Directory('readflow/lib/data');
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  
  final file = File('readflow/lib/data/script_data.dart');
  final buffer = StringBuffer();
  buffer.writeln('class ScriptData {');
  buffer.writeln('  static const List<String> paragraphs = [');
  
  final sampleSentence1 = "Reading out loud is one of the most effective ways to improve both pronunciation and spoken fluency. By vocalizing the words you see on the screen, you are actively engaging multiple cognitive processes simultaneously. You must recognize the written symbols, translate them into their corresponding phonetic sounds, and then physically articulate those sounds using your vocal cords, tongue, and lips. This complex coordination helps to build stronger neural pathways associated with language production. Furthermore, hearing your own voice allows you to self-monitor and correct errors in real-time. You can adjust your pitch, tone, and pacing to convey the intended meaning and emotion of the text more accurately. ";
  final sampleSentence2 = "Consistency is key when developing any new skill, and speaking a language is no exception. Regular practice with a teleprompter application like ReadFlow can significantly accelerate your progress. As the text flows smoothly upward, it encourages a natural reading rhythm, preventing the unnatural pauses and stumbles that often occur when reading statically. The adjustable speed feature is particularly beneficial because it allows you to start at a comfortable pace and gradually increase the difficulty as your confidence grows. Whether you choose the light theme for daytime practice or the dark theme for evening sessions, the important thing is to make practice a daily habit. Over time, you will notice a marked improvement in your ability to speak clearly and confidently. ";
  final sampleSentence3 = "Beyond the mechanics of speech, reading diverse texts exposes you to a wider vocabulary and more complex sentence structures. When you encounter unfamiliar words in context, you are more likely to internalize their meaning and grammatical usage. The teleprompter format forces you to keep moving forward, which can help overcome the tendency to fixate on single words and lose the overall flow of the sentence. By practicing with texts that are slightly above your current comfort level, you challenge yourself to grow and expand your linguistic repertoire. Remember to breathe naturally and use punctuation as a guide for pausing and intonation. With dedication and the right tools, achieving fluency is an attainable goal. ";

  final sentences = [sampleSentence1, sampleSentence2, sampleSentence3];

  for (int i = 0; i < 15; i++) {
    buffer.writeln('    """');
    buffer.write('Passage ${i + 1}:\\n\\n');
    // We aim for ~650 words. Each sentence block is ~100 words. So we repeat a combination 6 times.
    for (int j = 0; j < 6; j++) {
      buffer.write(sentences[(i + j) % 3]);
    }
    buffer.writeln('""",');
  }
  
  buffer.writeln('  ];');
  buffer.writeln('}');
  file.writeAsStringSync(buffer.toString());
  print('Generated lib/data/script_data.dart with 15 paragraphs of ~600 words each.');
}
