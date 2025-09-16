import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/memory_verse.dart';
import '../models/daily_declaration.dart';
import '../models/sermon.dart';
import '../models/hymn.dart';
import '../services/content_service.dart';
import '../services/share_service.dart';
import '../widgets/memory_verse_card.dart';
import '../widgets/daily_declaration_card.dart';
import '../widgets/sermon_card.dart';
import '../providers/theme_provider.dart';
import 'month_selection_screen.dart';
import 'hymns_screen.dart';
import 'favorites_screen.dart';
import 'hymn_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MemoryVerse? _memoryVerse;
  DailyDeclaration? _dailyDeclaration;
  Sermon? _sermon;
  Hymn? _hymnOfTheDay;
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
        _getRandomHymnOfTheDay(),
      ]);

      setState(() {
        _memoryVerse = results[0] as MemoryVerse?;
        _dailyDeclaration = results[1] as DailyDeclaration?;
        _sermon = results[2] as Sermon?;
        _hymnOfTheDay = results[3] as Hymn?;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading today\'s content: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<Hymn?> _getRandomHymnOfTheDay() async {
    try {
      final hymns = await ContentService.getAllHymns();
      if (hymns.isNotEmpty) {
        // Use the current day to get a consistent "random" hymn for the day
        final dayOfYear = DateTime.now()
            .difference(DateTime(DateTime.now().year, 1, 1))
            .inDays;
        return hymns[dayOfYear % hymns.length];
      }
      return null;
    } catch (e) {
      print('Error getting hymn of the day: $e');
      return null;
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
        ],
      ),
      drawer: _buildDrawer(),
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

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1976D2),
                  Color(0xFF1565C0),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Daily Springs',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Daily devotions & hymns',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Settings
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              _showSettingsDialog();
            },
          ),

          // About the Church
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About the Church'),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog();
            },
          ),

          // Contact Us
          ListTile(
            leading: const Icon(Icons.contact_phone),
            title: const Text('Contact Us'),
            onTap: () {
              Navigator.pop(context);
              _showContactDialog();
            },
          ),

          // Share App
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Share App'),
            onTap: () {
              Navigator.pop(context);
              _shareApp();
            },
          ),

          // Donate/Give
          ListTile(
            leading: const Icon(Icons.volunteer_activism),
            title: const Text('Give / Donate'),
            onTap: () {
              Navigator.pop(context);
              _showDonateDialog();
            },
          ),

          const Divider(),

          // Privacy Policy
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            onTap: () {
              Navigator.pop(context);
              _showPrivacyPolicy();
            },
          ),
        ],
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
    if (_hymnOfTheDay == null) {
      return Card(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.library_music,
                  color: Colors.grey[600],
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Loading hymn of the day...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HymnDetailScreen(hymn: _hymnOfTheDay!),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hymn ${_hymnOfTheDay!.hymnNumber}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _hymnOfTheDay!.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_hymnOfTheDay!.author != null)
                      Text(
                        _hymnOfTheDay!.author!,
                        style: const TextStyle(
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

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return AlertDialog(
            title: const Text('Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch to dark theme'),
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleTheme();
                  },
                ),
                SwitchListTile(
                  title: const Text('Notifications'),
                  subtitle: const Text('Receive daily reminders'),
                  value: true, // TODO: Connect to notification settings
                  onChanged: (value) {
                    // TODO: Implement notification toggle
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification settings coming soon'),
                      ),
                    );
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Our Church'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mission',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'To spread the Gospel of Jesus Christ and nurture spiritual growth through daily devotions, worship, and fellowship.',
              ),
              SizedBox(height: 16),
              Text(
                'Vision',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'To be a light in the community, leading souls to Christ and building a strong foundation of faith for generations to come.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Us'),
        content: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.phone),
              title: Text('+1 (555) 123-4567'),
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              leading: Icon(Icons.email),
              title: Text('info@dailysprings.org'),
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              leading: Icon(Icons.location_on),
              title: Text('123 Faith Street\nSpring Valley, NY 10977'),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _shareApp() async {
    try {
      await ShareService.shareApp();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to share app'),
        ),
      );
    }
  }

  void _showDonateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Give / Donate'),
        content: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Support our ministry and help us continue spreading God\'s word.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              'Bank Details:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Bank: First National Bank'),
            Text('Account: Daily Springs Ministry'),
            Text('Account #: 123-456-7890'),
            Text('Routing #: 987654321'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Daily Springs App Privacy Policy\n\n'
            'We respect your privacy and are committed to protecting your personal data. '
            'This app collects minimal data necessary for functionality:\n\n'
            '• Usage analytics to improve the app\n'
            '• Favorite hymns and sermons (stored locally)\n'
            '• Notification preferences\n\n'
            'We do not sell or share your personal information with third parties.\n\n'
            'For questions, contact us at privacy@dailysprings.org',
            style: TextStyle(height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
