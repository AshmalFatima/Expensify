import 'dart:math';

import 'package:firebase_database/firebase_database.dart';
import '../models/expense.dart';

class ExpenseService {

  static final DatabaseReference db =
  FirebaseDatabase.instance.ref("expenses");

  // ADD EXPENSE
  static Future<void> addExpense(Expense expense) async {

    String id = db.push().key!;
    expense.id = id ;

    await db.child(id).set({
      "id" : id,
      "title": expense.title,
      "description": expense.description,
      "amount": expense.amount,
      "category": expense.category,
      "date": expense.date.toIso8601String(),
      "userEmail": expense.userEmail,

    });
  }

  // GET EXPENSES
  static Future<List<Expense>> getExpenses(String email) async {

    final snapshot = await db.get();

    List<Expense> expenses = [];

    if (snapshot.exists) {

      Map data = snapshot.value as Map;

      data.forEach((key, value) {

        if (value["userEmail"] == email) {

          expenses.add(
            Expense(
              id:value["id"],
              title: value["title"],
              description: value["description"],
              amount: (value["amount"] as num).toDouble(),
              category: value["category"],
              date: DateTime.parse(value["date"]),
              userEmail: value["userEmail"],
            ),
          );
        }
      });
    }

    return expenses;
  }
  // =========================================================
// ✅ DELETE EXPENSE
// =========================================================
  static Future<void> deleteExpense(Expense expense) async {

          await db.child(expense.id!).remove();

  }

  // =========================================================
// ✅ UPDATE EXPENSE
// =========================================================
  static Future<void> updateExpense(Expense expense) async {
    await db.child(expense.id!).update({

      "title": expense.title,
      "description": expense.description,
      "amount": expense.amount,
      "category": expense.category,
      "date": expense.date.toIso8601String(),

    });
  }


}