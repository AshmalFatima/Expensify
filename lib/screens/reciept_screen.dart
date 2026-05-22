import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;

import '../Services/expense_service.dart';
import '../models/expense.dart';

// ✅ Categories
const List<String> categories = [
  "Food",
  "Medicine",
  "Grocery",
  "Shopping",
  "Entertainment",
  "Others"
];

bool isLoading = false;

final Map<String, IconData> categoryIcons = {
  'Food': Icons.fastfood,
  'Grocery': Icons.shopping_basket,
  'Medicine': Icons.medical_services,
  'Shopping': Icons.shopping_cart,
  'Entertainment': Icons.movie,
  'Others': Icons.miscellaneous_services,
};

class ReceiptScanScreen extends StatefulWidget {
  final String email;

  const ReceiptScanScreen({super.key, required this.email});

  @override
  State<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

class _ReceiptScanScreenState extends State<ReceiptScanScreen> {
  final ImagePicker picker = ImagePicker();

  final TextEditingController titleController =
  TextEditingController();

  final TextEditingController descController =
  TextEditingController();

  final TextEditingController amountController =
  TextEditingController();

  String selectedCategory = "Others";

  DateTime selectedDate = DateTime.now();

  bool loading = false;
  String status = "Select receipt image";

  // ---------------- IMAGE PICK ----------------
  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(source: source);
    if (image == null) return;

    await processReceipt(File(image.path));
  }

  // ---------------- OCR ----------------
  Future<String> extractText(File file) async {
    final input = InputImage.fromFile(file);
    final textRecognizer = TextRecognizer();

    final result = await textRecognizer.processImage(input);
    textRecognizer.close();

    return result.text;
  }

  // ---------------- AI ----------------
  Future<Map<String, dynamic>> extractData(String text) async {
    // Note: It is safer to store this in a config file or env variable
    const apiKey = "AIzaSyB4yOP_hBYvf0ivMw6lw5sEZBLTrbgHq5M";

    final response = await http.post(
      Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey",
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "role": "user",
            "parts": [
              {
                "text": "You are a receipt parser. Extract data from this text. "
                    "Respond ONLY with a JSON object. "
                    "Keys: 'title' (store name), 'description' (summary of items), 'amount' (number), "
                    "'category' (choose one: Food, Medicine, Grocery, Shopping, Entertainment, Others), "
                    "'date' (ISO format YYYY-MM-DD).\n\n"
                    "TEXT TO ANALYZE:\n$text"
              }
            ]
          }
        ],
        // Added generationConfig to enforce stricter output
        "generationConfig": {
          "temperature": 0.1,
          "topK": 1,
          "topP": 1,
          "responseMimeType": "application/json"
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("API Error (${response.statusCode}): ${response.body}");
    }

    final decoded = jsonDecode(response.body);

    if (decoded["candidates"] == null || decoded["candidates"].isEmpty) {
      throw Exception("Gemini returned no data. Check if your API key is restricted.");
    }

    final content = decoded["candidates"][0]["content"]["parts"][0]["text"] ?? "";


    final cleaned = content
        .replaceAll("```json", "")
        .replaceAll("```", "")
        .trim();

    return jsonDecode(cleaned);
  }

  // ---------------- VALIDATION ----------------
  bool validate(double amount) {
    return amount > 0;
  }

  // ---------------- MAIN FLOW ----------------
  Future<void> processReceipt(File file) async {
    setState(() {
      loading = true;
      status = "Scanning receipt...";
    });

    try {
      // 1. OCR
      String text = await extractText(file);
      print("OCR TEXT: $text");
      setState(() {
        status = "Analyzing receipt...";
      });

      // 2. AI
      Map<String, dynamic> data = await extractData(text);

      // ---------------- SAFE EXTRACTION ----------------
      String title = (data["title"] ?? "Expense").toString().trim();
      String description = (data["description"] ?? title).toString().trim();

      double amount =
          double.tryParse(data["amount"].toString().replaceAll(",", "")) ?? 0;

      String category = (data["category"] ?? "Others").toString().trim();
      String dateStr = (data["date"] ?? DateTime.now().toIso8601String()).toString();

      // ---------------- CATEGORY VALIDATION ----------------
      if (!categories.contains(category)) {
        category = "Others";
      }

      // ---------------- AMOUNT VALIDATION ----------------
      if (!validate(amount)) {
        setState(() {
          loading = false;
          status = "Invalid receipt: amount must be greater than 0";
        });
        return;
      }

      DateTime parsedDate;
      try {
        parsedDate = DateTime.parse(dateStr);
      } catch (e) {
        parsedDate = DateTime.now();
      }

      titleController.text = title;
      descController.text = description;
      amountController.text = amount.toString();
      selectedCategory = category;
      selectedDate = parsedDate;

      setState(() {
        status = "Extracting data...";
      });

      // 3. CREATE EXPENSE OBJECT (YOUR MODEL STYLE)
      final expense = Expense(
        title: title,
        category: category,
        description: description,
        amount: amount,
        date: parsedDate,
        userEmail: widget.email,
      );
     print("Title of expense: ${expense.title}"+
         "Category of expense: ${expense.category}"+
         "Description of expense: ${expense.description}"+
         "Amount of expense: ${expense.amount}"+
         "Date of expense: ${expense.date}"+
         "Email of expense: ${expense.userEmail}"
     );



      setState(() {
        status = "Data extracted successfully!";
        loading = false;
      });

      await Future.delayed(const Duration(seconds: 1));

    } catch (e) {
      setState(() {
        loading = false;
        status = "Error: $e";
      });
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            Navigator.pushNamed(context,"/home");
          },
        ),

        title: const Text(
          "Scan Receipt",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [

            // ===== Top Illustration Card =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: Color(0xFF1E3A8A),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.55),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    "AI Receipt Scanner",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Scan your receipt and automatically save expense details.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ===== Status Card =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [

                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue.shade600,
                      ),

                      const SizedBox(width: 10),

                      const Text(
                        "Scanning Status",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                    ),
                  ),

                  if (loading) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),



            const SizedBox(height: 25),
            // ===== Buttons =====
            Row(
              children: [

                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      elevation: 3,
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text(
                      "Camera",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () =>
                        pickImage(ImageSource.camera),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      elevation: 3,
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.photo_library),
                    label: const Text(
                      "Gallery",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () =>
                        pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // ===== Extracted Data Preview =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Row(
                    children: [
                      Icon(Icons.receipt),
                      SizedBox(width: 8),
                      Text(
                        "Extracted Expense Data",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Title
                  buildTextField(titleController, "Title"),
                  const SizedBox(height: 14),

                  // Category
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: categories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(
                              categoryIcons[cat],
                              color: Colors.blue,
                              size: 15,
                            ),
                            const SizedBox(width: 8),
                            Text(cat,
                            style: TextStyle(
                              fontSize:14,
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
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Description
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    maxLength: 50,
                    decoration: InputDecoration(
                      labelText: "Description",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Amount
                  buildTextField(
                    amountController,
                    "Amount",
                    isNumber: true,
                  ),

                  const SizedBox(height: 14),

                  // Date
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                          ),
                          const Icon(Icons.calendar_month),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Add Expense Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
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
                            userEmail: widget.email,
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
                          : const Text(
                        "Add Expense",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),



          ],
        ),
      ),
    );
  }

// ===== Beautiful Reusable Field Widget =====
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