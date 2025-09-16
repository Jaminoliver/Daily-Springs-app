import 'package:share_plus/share_plus.dart';
import '../models/memory_verse.dart';
import '../models/daily_declaration.dart';
import '../models/sermon.dart';
import '../models/hymn.dart';

class ShareService {
  static Future<void> shareMemoryVerse(MemoryVerse verse) async {
    final text =
        '"${verse.verseText}"\n\n- ${verse.scriptureReference}\n\nShared from Daily Springs App';

    await Share.share(
      text,
      subject: 'Memory Verse - ${verse.scriptureReference}',
    );
  }

  static Future<void> shareDailyDeclaration(
      DailyDeclaration declaration, int year) async {
    final text =
        '${declaration.declarationText}\n\nDaily Declaration for $year\n\nShared from Daily Springs App';

    await Share.share(
      text,
      subject: 'Daily Declaration $year',
    );
  }

  static Future<void> shareSermon(Sermon sermon) async {
    final text = '''
${sermon.title}

${sermon.scriptureReference}

${_getSermonPreview(sermon.content)}

Read the full sermon in Daily Springs App.
''';

    await Share.share(
      text,
      subject: sermon.title,
    );
  }

  static Future<void> shareHymn(Hymn hymn, {List<dynamic>? verses}) async {
    final buffer = StringBuffer();
    buffer.writeln(hymn.title);
    if (hymn.author != null) {
      buffer.writeln('by ${hymn.author}');
    }
    buffer.writeln();

    if (verses != null && verses.isNotEmpty) {
      // Add first verse
      final firstVerse = verses.where((v) => v.verseType == 'verse').first;
      buffer.writeln('${firstVerse.verseText}\n');

      // Add chorus if exists
      final chorus = verses.where((v) => v.verseType == 'chorus').firstOrNull;
      if (chorus != null) {
        buffer.writeln('${chorus.verseText}\n');
      }
    }

    buffer.writeln('Hymn ${hymn.hymnNumber} from Daily Springs App');

    await Share.share(
      buffer.toString(),
      subject: 'Hymn ${hymn.hymnNumber}: ${hymn.title}',
    );
  }

  static Future<void> shareApp() async {
    const text = '''
Check out Daily Springs - a beautiful app for daily devotions, memory verses, and hymns!

Download it now and grow in faith daily.

#DailySprings #Faith #Devotions
''';

    await Share.share(
      text,
      subject: 'Daily Springs App',
    );
  }

  static String _getSermonPreview(String content) {
    // Get first 200 characters for preview
    if (content.length <= 200) return content;

    final sentences = content.split('. ');
    if (sentences.isNotEmpty) {
      String preview = sentences[0];
      if (preview.length < 150 && sentences.length > 1) {
        preview += '. ' + sentences[1];
      }
      return preview.length > 200
          ? preview.substring(0, 200) + '...'
          : preview + (preview.endsWith('.') ? '' : '...');
    }

    return content.substring(0, 200) + '...';
  }
}
