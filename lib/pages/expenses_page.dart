import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:wittywallet/data/expense_db.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final expense = ExpenseDB();

  double dailyLimit = 100;

  void _addExpense() {
    // Function to add a new expense
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(
            child: Text(
              'Add Expense',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.deepPurple),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _amountController,
                decoration: InputDecoration(labelText: 'Amount'),
              ),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: 'Note'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _noteController.clear();
                _amountController.clear();
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  final user = await expense.getCurrentUser();
                  await expense.insertExpense(
                    double.parse(_amountController.text),
                    _noteController.text,
                    user!,
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invalid amount entered!')),
                  );
                } finally {
                  Navigator.of(context).pop();
                  _noteController.clear();
                  _amountController.clear();
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _editDailyLimit() {
    final TextEditingController limitController = TextEditingController(
      text: dailyLimit.toString(),
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Daily Limit'),
          content: TextField(
            controller: limitController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Daily Limit'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  dailyLimit =
                      double.tryParse(limitController.text) ?? dailyLimit;
                });
                Navigator.of(context).pop();
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expenses'),
        centerTitle: true,
        backgroundColor: Colors.yellow[700],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        backgroundColor: Colors.yellow[700],
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('Add Expense', style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<String?>(
        future: expense.getCurrentUser(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState != ConnectionState.done) {
            return Center(child: CircularProgressIndicator());
          }
          final UID = userSnapshot.data!;
          return StreamBuilder(
            stream: expense.expenseTable
                .stream(primaryKey: ['id'])
                .eq('user_id', UID),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final expenses = snapshot.data as List<dynamic>;
                // Filter only today's expenses
                final today = DateTime.now();
                final todayExpenses = expenses.where((e) {
                  if (e['created_at'] == null) return false;
                  final date = DateTime.parse(e['created_at']).toLocal();
                  return date.year == today.year &&
                      date.month == today.month &&
                      date.day == today.day;
                }).toList();

                final totalSpent = todayExpenses.fold<double>(
                  0,
                  (sum, item) => sum + (item['amount'] as num).toDouble(),
                );
                final remaining = dailyLimit - totalSpent;
                final progress = (totalSpent / dailyLimit).clamp(0.0, 1.0);

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Daily Target and Edit Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daily Limit',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(dailyLimit.toStringAsFixed(0)),
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.deepPurple),
                            onPressed: _editDailyLimit,
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[300],
                          color: Colors.yellow[700],
                          minHeight: 8,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Remaining: ৳${remaining.toStringAsFixed(0)}',
                        style: TextStyle(color: Colors.orange[700]),
                      ),
                      SizedBox(height: 25),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          "Today's Expenses",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Expanded(
                        child: todayExpenses.isEmpty
                            ? Center(child: Text('No expenses added yet.'))
                            : ListView.builder(
                                itemCount: todayExpenses.length,
                                itemBuilder: (context, index) {
                                  final expenseItem = todayExpenses[index];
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

                                  return Slidable(
                                    key: Key(expenseItem['id'].toString()),
                                    endActionPane: ActionPane(
                                      motion: const DrawerMotion(),
                                      children: [
                                        SlidableAction(
                                          onPressed: (context) async {
                                            final editAmountController =
                                                TextEditingController(
                                                  text: expenseItem['amount']
                                                      .toString(),
                                                );
                                            final editNoteController =
                                                TextEditingController(
                                                  text:
                                                      expenseItem['note'] ?? '',
                                                );
                                            await showDialog(
                                              context: context,
                                              builder: (context) {
                                                return AlertDialog(
                                                  title: Text('Edit Expense'),
                                                  content: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      TextField(
                                                        controller:
                                                            editAmountController,
                                                        decoration:
                                                            InputDecoration(
                                                              labelText:
                                                                  'Amount',
                                                            ),
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                      ),
                                                      TextField(
                                                        controller:
                                                            editNoteController,
                                                        decoration:
                                                            InputDecoration(
                                                              labelText: 'Note',
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(
                                                            context,
                                                          ).pop(),
                                                      child: Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () async {
                                                        await expense.updateExpense(
                                                          expenseItem['id'],
                                                          double.tryParse(
                                                                editAmountController
                                                                    .text,
                                                              ) ??
                                                              expenseItem['amount'],
                                                          editNoteController
                                                              .text,
                                                        );
                                                        Navigator.of(
                                                          context,
                                                        ).pop();
                                                      },
                                                      child: Text('Save'),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          icon: Icons.edit,
                                          label: 'Edit',
                                        ),
                                        SlidableAction(
                                          onPressed: (_) async {
                                            await expense.deleteExpense(
                                              expenseItem['id'],
                                            );
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Expense deleted',
                                                ),
                                              ),
                                            );
                                          },
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          icon: Icons.delete,
                                          label: 'Delete',
                                        ),
                                      ],
                                    ),
                                    child: ListTile(
                                      title: Text(
                                        expenseItem['note'] ?? 'No note',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        formattedTime,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 10,
                                        ),
                                      ),
                                      trailing: Text(
                                        '৳ ${expenseItem['amount'].toString()}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.deepPurple,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              } else if (snapshot.hasError) {
                return Center(child: Text('Error loading expenses'));
              } else {
                return Center(child: CircularProgressIndicator());
              }
            },
          );
        },
      ),
    );
  }
}
