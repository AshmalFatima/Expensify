class Expense {
  String? id;
  String title;
  String description;
  double amount;
  String category;
  DateTime date;
  String userEmail;

  Expense({
    this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.userEmail,
  });
}