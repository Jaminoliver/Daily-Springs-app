import 'package:flutter/material.dart';
import '../models/sermon.dart';
import '../services/content_service.dart';
import 'sermon_detail_screen.dart';

class DateSelectionScreen extends StatefulWidget {
  final int year;
  final int month;
  final String monthName;

  const DateSelectionScreen({
    super.key,
    required this.year,
    required this.month,
    required this.monthName,
  });

  @override
  State<DateSelectionScreen> createState() => _DateSelectionScreenState();
}

class _DateSelectionScreenState extends State<DateSelectionScreen> {
  List<Sermon> _sermons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSermonsForMonth();
  }

  Future<void> _loadSermonsForMonth() async {
    setState(() => _isLoading = true);

    try {
      final sermons = await ContentService.getSermonsForMonth(
        widget.year,
        widget.month,
      );

      setState(() {
        _sermons = sermons;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading sermons: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(widget.year, widget.month + 1, 0).day;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.monthName} ${widget.year}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Month/Year Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${widget.monthName} ${widget.year}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1976D2),
                        ),
                      ),
                    ],
                  ),
                ),

                // Days Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7, // 7 days a week
                        childAspectRatio: 1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: daysInMonth,
                      itemBuilder: (context, index) =>
                          _buildDayCard(context, index + 1),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDayCard(BuildContext context, int day) {
    final date = DateTime(widget.year, widget.month, day);
    final sermon = _getSermonForDate(date);
    final isToday = _isToday(date);

    return Card(
      elevation: sermon != null ? 2 : 0.5,
      child: InkWell(
        onTap: sermon != null ? () => _navigateToSermon(context, sermon) : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: isToday
                ? Border.all(color: const Color(0xFF1976D2), width: 2)
                : null,
            color: isToday ? const Color(0xFF1976D2).withOpacity(0.1) : null,
          ),
          child: Center(
            child: Text(
              day.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: sermon == null
                    ? Colors.grey[400] // Blurred/dormant appearance
                    : isToday
                        ? const Color(0xFF1976D2)
                        : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Sermon? _getSermonForDate(DateTime date) {
    try {
      return _sermons.firstWhere(
        (sermon) =>
            sermon.date.year == date.year &&
            sermon.date.month == date.month &&
            sermon.date.day == date.day,
      );
    } catch (e) {
      return null; // No sermon found for this date
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void _navigateToSermon(BuildContext context, Sermon sermon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SermonDetailScreen(sermon: sermon),
      ),
    );
  }
}
