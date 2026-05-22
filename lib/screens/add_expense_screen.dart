import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';
import 'package:firebase_database/firebase_database.dart';

class AddExpenseScreen extends StatefulWidget {
  final String userEmail; // Email passed via route
  const AddExpenseScreen({super.key, required this.userEmail});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final descController = TextEditingController();

  String selectedCategory = "Food";
  DateTime selectedDate = DateTime.now();

  final categories = [
    "Food",
    "Grocery",
    "Medicine",
    "Shopping",
    "Entertainment",
    "Others"
  ];

  final Map<String, IconData> categoryIcons = {
    'Food': Icons.fastfood,
    'Grocery': Icons.shopping_basket,
    'Medicine': Icons.medical_services,
    'Shopping': Icons.shopping_cart,
    'Entertainment': Icons.movie,
    'Others': Icons.miscellaneous_services,
  };

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("Add Expense"),
        centerTitle: true,
        backgroundColor: Colors.blue[50],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.2),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Center(
                    child: ClipOval(
                      child: Image.asset(
                        'assets/add.png',
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // Title
                buildTextField(titleController, "Title"),
                const SizedBox(height: 16),

                // Amount
                buildTextField(amountController, "Amount", isNumber: true),
                const SizedBox(height: 16),

                // Category Dropdown with icons
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Row(
                        children: [
                          Icon(categoryIcons[cat], color: Colors.blue , size: 14,),
                          const SizedBox(width: 8),
                          Text(cat , style:
                            TextStyle(
                              fontSize: 14,
                            ),),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                ),
                const SizedBox(height: 16),

                // Description with live char count
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: descController,
                      maxLength: 50,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Description',
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        counterText: '',
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${descController.text.length}/50",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Date Picker
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.03), blurRadius: 5)
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${selectedDate.toLocal()}".split(' ')[0]),
                        const Icon(Icons.calendar_today, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 32,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                      backgroundColor: Colors.blue,
                    ),

                    onPressed: isLoading
                        ? null
                        : () async {

                      final amount =
                          double.tryParse(amountController.text) ?? 0;

                      if (amount == 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Amount cannot be null!"),
                          ),
                        );
                        return;
                      }

                      if (amount < 0) {

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Amount cannot be negative!"),
                          ),
                        );

                        return;
                      }

                      if (titleController.text.trim().isEmpty) {

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Title cannot be empty!"),
                          ),
                        );

                        return;
                      }

                      setState(() {
                        isLoading = true;
                      });

                      try {

                        final expense = Expense(
                          title: titleController.text,
                          category: selectedCategory,
                          description: descController.text,
                          amount: amount,
                          date: selectedDate,
                          userEmail: widget.userEmail,
                        );

                        await ExpenseService.addExpense(expense);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Expense Added!"),
                            backgroundColor: Colors.green,
                          ),
                        );

                        Navigator.pushNamed(context, "/home");

                      } catch (e) {

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Error: $e"),
                          ),
                        );

                      } finally {

                        setState(() {
                          isLoading = false;
                        });

                      }
                    },

                    child: isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Center(
                      child: Text(
                        "Save",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),


              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }
}