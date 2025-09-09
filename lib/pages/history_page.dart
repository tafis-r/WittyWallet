import 'package:flutter/material.dart';
import 'package:wittywallet/data/expense_db.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final expense = ExpenseDB();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
        centerTitle: true,
        backgroundColor: Colors.yellow[700],
      ),
      body: FutureBuilder<String?>(
        future: expense.getCurrentUser(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState != ConnectionState.done) {
            return Center(child: CircularProgressIndicator());
          }
          if (!userSnapshot.hasData || userSnapshot.data == null) {
            return Center(child: Text('User not found.'));
          }
          final UID = userSnapshot.data!;
          return StreamBuilder(
            stream: expense.expenseTable
                .stream(primaryKey: ['id'])
                .eq('user_id', UID),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error loading history'));
              }
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }
              final expenses = snapshot.data as List<dynamic>;
              // Group expenses by date
              final Map<String, List<dynamic>> grouped = {};
              for (var e in expenses) {
                if (e['created_at'] == null) continue;
                final date = DateTime.parse(e['created_at']).toLocal();
                final dateStr =
                    "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                grouped.putIfAbsent(dateStr, () => []);
                grouped[dateStr]!.add(e);
              }
              final sortedDates = grouped.keys.toList()
                ..sort((a, b) => b.compareTo(a)); // Descending

              return ListView.builder(
                itemCount: sortedDates.length,
                itemBuilder: (context, index) {
                  final dateStr = sortedDates[index];
                  final dayExpenses = grouped[dateStr]!;
                  final total = dayExpenses.fold<double>(
                    0,
                    (sum, item) => sum + (item['amount'] as num).toDouble(),
                  );
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(
                        dateStr,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Total: ৳${total.toStringAsFixed(0)}'),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Expenses on $dateStr',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 8),
                                ...dayExpenses.map((expenseItem) {
                                  final time = expenseItem['created_at'] != null
                                      ? DateTime.parse(
                                          expenseItem['created_at'],
                                        ).toLocal()
                                      : DateTime.now();
                                  final hour = time.hour > 12
                                      ? time.hour - 12
                                      : (time.hour == 0 ? 12 : time.hour);
                                  final ampm = time.hour >= 12 ? 'PM' : 'AM';
                                  final formattedTime =
                                      '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $ampm';
                                  return ListTile(
                                    title: Text(
                                      expenseItem['note'] ?? 'No note',
                                    ),
                                    subtitle: Text(formattedTime),
                                    trailing: Text(
                                      '৳ ${expenseItem['amount'].toString()}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
