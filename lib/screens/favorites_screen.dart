import 'package:flutter/material.dart';
import '../models/favorite.dart';
import '../models/hymn.dart';
import '../models/sermon.dart';
import '../services/content_service.dart';
import 'hymn_detail_screen.dart';
import 'sermon_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Favorite> _allFavorites = [];
  List<Hymn> _favoriteHymns = [];
  List<Sermon> _favoriteSermons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFavorites();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    try {
      // For now, we'll use a mock user ID since authentication isn't implemented
      const mockUserId = 'mock-user-123';

      final favorites = await ContentService.getUserFavorites(mockUserId);

      // Separate hymns and sermons
      final hymnIds = favorites
          .where((f) => f.itemType == 'hymn')
          .map((f) => f.itemId)
          .toList();

      final sermonIds = favorites
          .where((f) => f.itemType == 'sermon')
          .map((f) => f.itemId)
          .toList();

      // Load actual hymns and sermons (this would need ContentService methods)
      // For now, we'll show mock data

      setState(() {
        _allFavorites = favorites;
        // TODO: Load actual hymns and sermons by IDs
        _favoriteHymns = [];
        _favoriteSermons = [];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading favorites: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All', icon: Icon(Icons.favorite)),
            Tab(text: 'Hymns', icon: Icon(Icons.library_music)),
            Tab(text: 'Sermons', icon: Icon(Icons.book)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAllFavorites(),
                _buildFavoriteHymns(),
                _buildFavoriteSermons(),
              ],
            ),
    );
  }

  Widget _buildAllFavorites() {
    if (_allFavorites.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border,
        title: 'No Favorites Yet',
        subtitle: 'Start adding hymns and sermons to your favorites!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _allFavorites.length,
      itemBuilder: (context, index) {
        final favorite = _allFavorites[index];
        return _buildFavoriteCard(favorite);
      },
    );
  }

  Widget _buildFavoriteHymns() {
    if (_favoriteHymns.isEmpty) {
      return _buildEmptyState(
        icon: Icons.library_music_outlined,
        title: 'No Favorite Hymns',
        subtitle: 'Add hymns to favorites to see them here',
        actionText: 'Browse Hymns',
        onAction: () {
          // Switch to hymns tab
          DefaultTabController.of(context)?.animateTo(2);
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favoriteHymns.length,
      itemBuilder: (context, index) {
        final hymn = _favoriteHymns[index];
        return _buildHymnCard(hymn);
      },
    );
  }

  Widget _buildFavoriteSermons() {
    if (_favoriteSermons.isEmpty) {
      return _buildEmptyState(
        icon: Icons.book_outlined,
        title: 'No Favorite Sermons',
        subtitle: 'Add sermons to favorites to see them here',
        actionText: 'Browse Sermons',
        onAction: () {
          // Switch to sermons tab
          DefaultTabController.of(context)?.animateTo(1);
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favoriteSermons.length,
      itemBuilder: (context, index) {
        final sermon = _favoriteSermons[index];
        return _buildSermonCard(sermon);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          if (actionText != null && onAction != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionText),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(Favorite favorite) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1976D2),
          child: Icon(
            favorite.itemType == 'hymn' ? Icons.library_music : Icons.book,
            color: Colors.white,
          ),
        ),
        title: Text(
          favorite.itemType == 'hymn'
              ? 'Hymn ${favorite.itemId}'
              : 'Sermon ${favorite.itemId}',
        ),
        subtitle: Text(
          'Added ${_formatDate(favorite.createdAt)}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => _removeFavorite(favorite),
        ),
        onTap: () {
          // TODO: Navigate to actual item
        },
      ),
    );
  }

  Widget _buildHymnCard(Hymn hymn) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1976D2),
          child: Text(
            hymn.hymnNumber.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(hymn.title),
        subtitle: hymn.author != null ? Text('by ${hymn.author}') : null,
        trailing: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () => _removeHymnFavorite(hymn),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HymnDetailScreen(hymn: hymn),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSermonCard(Sermon sermon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF1976D2),
          child: Icon(Icons.book, color: Colors.white),
        ),
        title: Text(sermon.title),
        subtitle: Text(_formatDate(sermon.date)),
        trailing: IconButton(
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () => _removeSermonFavorite(sermon),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SermonDetailScreen(sermon: sermon),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _removeFavorite(Favorite favorite) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Favorite'),
        content:
            const Text('Are you sure you want to remove this from favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement actual removal
              setState(() {
                _allFavorites.remove(favorite);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Removed from favorites')),
              );
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _removeHymnFavorite(Hymn hymn) {
    // TODO: Implement hymn favorite removal
  }

  void _removeSermonFavorite(Sermon sermon) {
    // TODO: Implement sermon favorite removal
  }
}
