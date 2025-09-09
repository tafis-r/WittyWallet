import 'package:supabase_flutter/supabase_flutter.dart';

class ExpenseDB {
  final expenseTable = Supabase.instance.client.from('expenses');
  String? userId;

  //insert expense
  Future<void> insertExpense(dynamic amount, String note, String userId) async {
    await expenseTable.insert({
      'amount': amount,
      'note': note,
      'user_id': userId,
    });
  }

  //update expense
  Future<void> updateExpense(int expenseId, dynamic amount, String note) async {
    await expenseTable
        .update({'amount': amount, 'note': note})
        .eq('id', expenseId);
  }

  //delete expense
  Future<void> deleteExpense(int id) async {
    await expenseTable.delete().eq('id', id);
  }

  //get user Id
  Future<String?> getCurrentUser() async {
    final user = Supabase.instance.client.auth.currentUser;
    return user?.id;
  }
}
