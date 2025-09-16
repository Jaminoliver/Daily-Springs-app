import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/hymn.dart';
import '../services/content_service.dart';

class HymnDetailScreen extends StatefulWidget {
  final Hymn hymn;

  const HymnDetailScreen({
    super.key,
    required this.hymn,
  });

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  Hymn? _hymnWithVerses;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadHymnVerses();
  }

  Future<void> _loadHymnVerses() async {
    setState(() => _isLoading = true);

    try {
      final hymnWithVerses =
          await ContentService.getHymnWithVerses(widget.hymn.id);

      setState(() {
        _hymnWithVerses = hymnWithVerses;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading hymn verses: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hymn ${widget.hymn.hymnNumber}'),
        actions: [
          IconButton(
            onPressed: _copyHymn,
            icon: const Icon(Icons.copy),
            tooltip: 'Copy hymn',
          ),
          IconButton(
            onPressed: _shareHymn,
            icon: const Icon(Icons.share),
            tooltip: 'Share hymn',
          ),
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Author
                  Text(
                    widget.hymn.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  if (widget.hymn.author != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'by ${widget.hymn.author}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Verses and Choruses
                  if (_hymnWithVerses?.verses != null) ...[
                    _buildVersesContent(),
                  ] else ...[
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Verses not available for this hymn.',
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildVersesContent() {
    final verses = _hymnWithVerses!.verses!;

    // Group verses by type and sort
    final regularVerses = verses.where((v) => v.verseType == 'verse').toList()
      ..sort((a, b) => a.verseNumber.compareTo(b.verseNumber));

    final choruses = verses.where((v) => v.verseType == 'chorus').toList()
      ..sort((a, b) => a.verseNumber.compareTo(b.verseNumber));

    final bridges = verses.where((v) => v.verseType == 'bridge').toList()
      ..sort((a, b) => a.verseNumber.compareTo(b.verseNumber));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display verses with chorus after each (typical hymn format)
        for (int i = 0; i < regularVerses.length; i++) ...[
          _buildVerseCard(regularVerses[i], i + 1),
          const SizedBox(height: 12),

          // Add chorus after each verse (if chorus exists)
          if (choruses.isNotEmpty) ...[
            _buildChorusCard(choruses.first),
            const SizedBox(height: 12),
          ],
        ],

        // Display bridges at the end if any
        for (final bridge in bridges) ...[
          _buildBridgeCard(bridge),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildVerseCard(dynamic verse, int displayNumber) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verse $displayNumber',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              verse.verseText,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChorusCard(dynamic chorus) {
    return Card(
      color: const Color(0xFF1976D2).withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chorus',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              chorus.verseText,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBridgeCard(dynamic bridge) {
    return Card(
      color: Colors.orange.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bridge',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              bridge.verseText,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyHymn() {
    if (_hymnWithVerses?.verses == null) return;

    final buffer = StringBuffer();
    buffer.writeln('${widget.hymn.title}');
    if (widget.hymn.author != null) {
      buffer.writeln('by ${widget.hymn.author}');
    }
    buffer.writeln();

    final verses = _hymnWithVerses!.verses!;
    final regularVerses = verses.where((v) => v.verseType == 'verse').toList()
      ..sort((a, b) => a.verseNumber.compareTo(b.verseNumber));

    final choruses = verses.where((v) => v.verseType == 'chorus').toList();

    for (int i = 0; i < regularVerses.length; i++) {
      buffer.writeln('Verse ${i + 1}:');
      buffer.writeln(regularVerses[i].verseText);
      buffer.writeln();

      if (choruses.isNotEmpty) {
        buffer.writeln('Chorus:');
        buffer.writeln(choruses.first.verseText);
        buffer.writeln();
      }
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hymn copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareHymn() {
    // TODO: Implement share functionality using share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share functionality coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // TODO: Implement actual favorite functionality with ContentService
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
