import 'package:flutter/material.dart';
import 'date_selection_screen.dart';

class MonthSelectionScreen extends StatefulWidget {
  const MonthSelectionScreen({super.key});

  @override
  State<MonthSelectionScreen> createState() => _MonthSelectionScreenState();
}

class _MonthSelectionScreenState extends State<MonthSelectionScreen> {
  int _selectedYear = DateTime.now().year;

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Month'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Year Selection Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _canNavigateToPreviousYear()
                      ? () => setState(() => _selectedYear--)
                      : null,
                  icon: Icon(
                    Icons.chevron_left,
                    color: _canNavigateToPreviousYear()
                        ? const Color(0xFF1976D2)
                        : Colors.grey[400],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  _selectedYear.toString(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _canNavigateToNextYear()
                      ? () => setState(() => _selectedYear++)
                      : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: _canNavigateToNextYear()
                        ? const Color(0xFF1976D2)
                        : Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),

          // Months Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 12,
                itemBuilder: (context, index) =>
                    _buildMonthCard(context, index),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthCard(BuildContext context, int monthIndex) {
    final month = monthIndex + 1;
    final monthName = _months[monthIndex];
    final isCurrentMonth =
        _selectedYear == DateTime.now().year && month == DateTime.now().month;
    final hasSermons = _hasSermonsForMonth(month);

    return Card(
      elevation: hasSermons ? 2 : 1,
      child: InkWell(
        onTap: hasSermons
            ? () => _navigateToDateSelection(context, month, monthName)
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isCurrentMonth
                ? Border.all(color: const Color(0xFF1976D2), width: 2)
                : null,
            color: !hasSermons
                ? Colors.grey[100]
                : isCurrentMonth
                    ? const Color(0xFF1976D2).withOpacity(0.1)
                    : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                monthName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: !hasSermons
                      ? Colors.grey[500]
                      : isCurrentMonth
                          ? const Color(0xFF1976D2)
                          : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              if (isCurrentMonth)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1976D2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Current',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (!hasSermons && !isCurrentMonth)
                Text(
                  'No sermons',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canNavigateToPreviousYear() {
    // Allow going back to previous years (you might want to limit this)
    return _selectedYear > 2020; // Arbitrary limit
  }

  bool _canNavigateToNextYear() {
    // Don't allow going to future years beyond current year
    return _selectedYear < DateTime.now().year;
  }

  bool _hasSermonsForMonth(int month) {
    // For now, we'll assume current and past months have sermons
    // In a real app, you'd check your database
    if (_selectedYear < DateTime.now().year) {
      return true; // Past years have sermons
    } else if (_selectedYear == DateTime.now().year) {
      return month <= DateTime.now().month; // Current year, up to current month
    }
    return false; // Future months don't have sermons
  }

  void _navigateToDateSelection(
      BuildContext context, int month, String monthName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DateSelectionScreen(
          year: _selectedYear,
          month: month,
          monthName: monthName,
        ),
      ),
    );
  }
}
