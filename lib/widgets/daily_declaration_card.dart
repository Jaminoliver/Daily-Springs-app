import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/daily_declaration.dart';

class DailyDeclarationCard extends StatelessWidget {
  final DailyDeclaration dailyDeclaration;
  final int year;

  const DailyDeclarationCard({
    super.key,
    required this.dailyDeclaration,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _showFullDeclaration(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    'Daily Declaration for Year $year',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF1976D2),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Declaration Preview
              Text(
                _getDeclarationPreview(),
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.black87,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Action Row
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => _copyDeclaration(context),
                    icon: const Icon(
                      Icons.copy,
                      size: 18,
                    ),
                    label: const Text('Copy'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF1976D2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => _shareDeclaration(context),
                    icon: const Icon(
                      Icons.share,
                      size: 18,
                    ),
                    label: const Text('Share'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF1976D2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDeclarationPreview() {
    if (dailyDeclaration.declarationText.length <= 120) {
      return dailyDeclaration.declarationText;
    }

    // Try to break at a sentence
    final sentences = dailyDeclaration.declarationText.split('. ');
    if (sentences.isNotEmpty) {
      String preview = sentences[0];
      if (preview.length < 80 && sentences.length > 1) {
        preview += '. ' + sentences[1];
      }
      return preview.length > 120
          ? preview.substring(0, 120) + '...'
          : preview + (preview.endsWith('.') ? '' : '...');
    }

    return dailyDeclaration.declarationText.substring(0, 120) + '...';
  }

  void _showFullDeclaration(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'Daily Declaration $year',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF1976D2),
                              Color(0xFF1565C0),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          dailyDeclaration.declarationText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              _copyDeclaration(context);
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copy'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              _shareDeclaration(context);
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _copyDeclaration(BuildContext context) {
    Clipboard.setData(ClipboardData(text: dailyDeclaration.declarationText));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Declaration copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareDeclaration(BuildContext context) {
    // TODO: Implement share functionality using share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share functionality coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
