import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sermon.dart';
import '../screens/sermon_detail_screen.dart';

class SermonCard extends StatelessWidget {
  final Sermon sermon;

  const SermonCard({
    super.key,
    required this.sermon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SermonDetailScreen(sermon: sermon),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date and Author
              Row(
                children: [
                  Text(
                    DateFormat('MMMM d, y').format(sermon.date),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Title
              Text(
                sermon.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),

              // Scripture Reference
              Text(
                sermon.scriptureReference,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),

              // Content Preview
              Text(
                _getContentPreview(sermon.content),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.grey[700],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Memory Verse Section (if content contains verse reference)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey[200]!,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Memory Verse',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getMemoryVerseFromContent(sermon.content),
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      sermon.scriptureReference,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getContentPreview(String content) {
    // Remove any formatting and get first few sentences
    final cleanContent = content.replaceAll(RegExp(r'\n+'), ' ');
    if (cleanContent.length <= 150) return cleanContent;

    final sentences = cleanContent.split('. ');
    if (sentences.isNotEmpty) {
      String preview = sentences[0];
      if (preview.length < 100 && sentences.length > 1) {
        preview += '. ' + sentences[1];
      }
      return preview.length > 150
          ? preview.substring(0, 150) + '...'
          : preview + (preview.endsWith('.') ? '' : '...');
    }

    return cleanContent.substring(0, 150) + '...';
  }

  String _getMemoryVerseFromContent(String content) {
    // For now, we'll extract the first quote or return a default
    final RegExp quoteRegex = RegExp(r'"([^"]*)"');
    final match = quoteRegex.firstMatch(content);

    if (match != null) {
      return '"${match.group(1)}"';
    }

    // Fallback to a portion of the content
    return 'A fire shall always be burning on the altar; it shall never go out.';
  }
}
