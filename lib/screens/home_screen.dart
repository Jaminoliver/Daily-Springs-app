import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/memory_verse.dart';
import '../models/daily_declaration.dart';
import '../models/sermon.dart';
import '../services/content_service.dart';
import '../widgets/memory_verse_card.dart';
import '../widgets/daily_declaration_card.dart';
import '../widgets/sermon_card.dart';
import 'month_selection_screen.dart';
import 'hymns_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MemoryVerse? _memoryVerse;
  DailyDeclaration? _dailyDeclaration;
  Sermon? _sermon;
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTodaysContent();
  }

  Future<void> _loadTodaysContent() async {
    setState(() => _isLoading = true);

    try {
      final today = DateTime.now();
      final currentYear = today.year;

      // Load today's content
      final results = await Future.wait([
        ContentService.getMemoryVerseForDate(today),
        ContentService.getDailyDeclarationForYear(currentYear),
        ContentService.getSermonForDate(today),
      ]);

      setState(() {
        _memoryVerse = results[0] as MemoryVerse?;
        _dailyDeclaration = results[1] as DailyDeclaration?;
        _sermon = results[2] as Sermon?;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading today\'s content: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeContent(),
          const MonthSelectionScreen(),
          const HymnsScreen(),
          const FavoritesScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF1976D2),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Sermons',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Hymns',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Springs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: Implement menu
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadTodaysContent,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Today's Date
                    Text(
                      DateFormat('EEEE, MMMM d, y').format(DateTime.now()),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 20),

                    // Memory Verse Card
                    if (_memoryVerse != null)
                      MemoryVerseCard(memoryVerse: _memoryVerse!)
                    else
                      _buildEmptyCard('No memory verse for today'),

                    const SizedBox(height: 16),

                    // Daily Declaration Card
                    if (_dailyDeclaration != null)
                      DailyDeclarationCard(
                        dailyDeclaration: _dailyDeclaration!,
                        year: DateTime.now().year,
                      )
                    else
                      _buildEmptyCard('No declaration for this year'),

                    const SizedBox(height: 16),

                    // Hymn of the Day Section
                    _buildSectionHeader('Hymn of the Day'),
                    const SizedBox(height: 8),
                    _buildHymnOfTheDayCard(),

                    const SizedBox(height: 24),

                    // Today's Sermon
                    if (_sermon != null) ...[
                      _buildSectionHeader('Today\'s Sermon'),
                      const SizedBox(height: 8),
                      SermonCard(sermon: _sermon!),
                    ] else
                      _buildEmptyCard('No sermon for today'),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHymnOfTheDayCard() {
    return Card(
      child: InkWell(
        onTap: () {
          // Navigate to specific hymn - for now we'll show hymn 1
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HymnsScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF1976D2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.library_music,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hymn 1',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'My Hope Is Built on Nothing Less',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'The Solid Rock',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
