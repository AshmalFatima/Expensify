import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import '../widgets/app_footer.dart';
import '../Services/expense_service.dart';

class ExpenseListScreen extends StatefulWidget {
  final String userEmail;

  const ExpenseListScreen({super.key, required this.userEmail});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  List<Expense> filteredExpenses = [];
  String searchQuery = '';
  String selectedCategory = 'All';
  DateTimeRange? selectedDateRange;

  // Categories and their icons
  final List<String> categories = [
    'Food',
    'Grocery',
    'Medicine',
    'Shopping',
    'Entertainment',
    'Others'
  ];


  final Map<String, IconData> categoryIcons = {
    'Food': Icons.fastfood,
    'Grocery': Icons.shopping_basket,
    'Medicine': Icons.medical_services,
    'Shopping': Icons.shopping_cart,
    'Entertainment': Icons.movie,
    'Others': Icons.miscellaneous_services,
  };

  String? titleError ;
  String? amountError;
  String? descError;
  String? dateError;

  @override
  void initState() {
    super.initState();
    // Default date range: last 1 month
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
    filterExpenses();
  }

   void filterExpenses() async{
    final dateRange = selectedDateRange ??
        DateTimeRange(
          start: DateTime.now().subtract(const Duration(days: 30)),
          end: DateTime.now(),
        );

    final data = await ExpenseService.getExpenses(widget.userEmail!);
    List<Expense> temp = data.where((e) {
      return e.date.isAfter(dateRange.start) && e.date.isBefore(dateRange.end);
    }).toList();


    if (selectedCategory != 'All') {
      temp = temp.where((e) => e.category == selectedCategory).toList();
    }

    if (searchQuery.isNotEmpty) {
      temp = temp.where((e) =>
          e.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }

    setState(() {
      filteredExpenses = temp;
    });
  }

  void showFilterDialog() async {
    String tempCategory = selectedCategory;
    DateTimeRange? tempDateRange = selectedDateRange;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Filter Expenses'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ✅ Category Dropdown with Icons
                  DropdownButton<String>(
                    value: tempCategory,
                    isExpanded: true,
                    items: ['All', ...categories].map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Row(
                          children: [
                            Icon(categoryIcons[c] ?? Icons.list, size: 16),
                            const SizedBox(width: 8),
                            Text(c,
                              style: TextStyle(
                                fontSize: 12,

                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setStateDialog(() {
                        tempCategory = val!;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // 🔹 Label
                      const Text(
                        "Date Range",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 🔹 Clickable Container
                      GestureDetector(
                        onTap: () async {
                          DateTimeRange? picked = await showBottomDatePicker();

                          if (picked != null) {
                            setStateDialog(() {
                              tempDateRange = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [

                              // 📅 ICON
                              const Icon(Icons.calendar_today, size: 18),

                              const SizedBox(width: 10),

                              // 📆 TEXT
                              Expanded(
                                child: Text(
                                  tempDateRange == null
                                      ? "Select date range"
                                      : "${tempDateRange!.start.day}/${tempDateRange!.start.month}/${tempDateRange!.start.year}  -  ${tempDateRange!.end.day}/${tempDateRange!.end.month}/${tempDateRange!.end.year}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: tempDateRange == null
                                        ? Colors.grey
                                        : Colors.black,
                                  ),
                                ),
                              ),

                              // ➡️ ARROW
                              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedCategory = tempCategory;

                      // ✅ DEFAULT 30 DAYS IF NULL
                      selectedDateRange = tempDateRange ??
                          DateTimeRange(
                            start: DateTime.now()
                                .subtract(const Duration(days: 30)),
                            end: DateTime.now(),
                          );
                    });

                    filterExpenses();
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> showEditExpenseModal({
    required BuildContext context,
    required Expense e,
    required List<Expense> expenseList,
  }) async {
    final titleController = TextEditingController(text: e.title);
    final descController = TextEditingController(text: e.description);
    final amountController = TextEditingController(text: e.amount.toString());
    DateTime selectedDate = e.date;
    String selectedCategory = e.category;

    bool hasChanges() {
      return titleController.text != e.title ||
          descController.text != e.description ||
          amountController.text != e.amount.toString() ||
          selectedDate != e.date ||
          selectedCategory != e.category;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(

              backgroundColor: Colors.blue[50],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      // Top Row with Title and Close Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Edit Expense',
                            style: TextStyle(fontSize: 18,
                                color: Colors.amber,
                                fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () async {
                              if (hasChanges()) {
                                bool? confirm = await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Discard changes?'),
                                    content: const Text(
                                        'You have unsaved changes. Are you sure you want to discard them?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text('No')),
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('Yes')),
                                    ],
                                  ),
                                );
                                if (confirm == true) Navigator.pop(context);
                              } else {
                                Navigator.pop(context);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Title Field
                      const Text('Title', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          isDense: true,
                          hintText: 'Enter title',
                          errorText: titleError,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Category Dropdown with icons
                      const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        items: categoryIcons.keys.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(categoryIcons[cat], color: Colors.blue,
                                size: 14,),
                                const SizedBox(width: 8),
                                Text(cat,
                                style: TextStyle(
                                  fontSize: 14,
                                ),),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedCategory = val!;
                          });
                        },
                        decoration: const InputDecoration(
                            border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),

                      // Description Field as textarea with live char count
                      const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextField(
                            controller: descController,
                            maxLength: 50,
                            maxLines: 3,
                            onChanged: (_) {
                              setState(() {}); // updates char count
                            },
                            decoration:  InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                              counterText: '',
                              hintText: 'Enter description',
                              errorText: descError,
                            ),
                          ),
                          Text(
                            "${descController.text.length}/50",
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Amount Field
                      const Text('Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration:  InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                          hintText: 'Enter amount',
                          errorText: amountError,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date Picker
                      const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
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
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text("${selectedDate.toLocal()}".split(' ')[0]),
                        ),

                      ),
                      if (dateError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            dateError!,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Buttons Save & Delete
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              // Validation
                              final amount = double.tryParse(amountController.text) ?? 0;
                              if(amount==0){
                                setState((){
                                amountError = "Amount cannot be null!";
                                });
                                return;
                              }
                              if (amount < 0) {
                                setState(() {
                                  amountError = "Amount cannot be negative!";
                                });
                                return;
                              }
                              if (descController.text.length > 50) {
                                setState((){
                                  descError = "Description cannot be more than 50 characters!";
                                });
                                return;
                              }
                              if (selectedDate.isAfter(DateTime.now())) {
                                setState((){
                                  dateError = "Date cannot be in the future!";
                                });
                                return;
                              }

                              // Save changes
                              e.id = e.id;
                              e.title = titleController.text;
                              e.category = selectedCategory;
                              e.description = descController.text;
                              e.amount = amount;
                              e.date = selectedDate;
                              ExpenseService.updateExpense(e);
                              Navigator.pushNamed(context, "/expenses" , arguments: widget.userEmail);
                            },
                            child: const Text('Save'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            onPressed: () async {
                              bool? confirm = await showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Delete Expense?'),
                                  content: const Text(
                                      'Are you sure you want to delete this expense?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('No')),
                                    TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Yes')),
                                  ],
                                ),
                              );
                              if (confirm == true) {

                                ExpenseService.deleteExpense(e);
                                Navigator.pushNamed(context, '/expenses', arguments: widget.userEmail);
                              }
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<DateTimeRange?> showBottomDatePicker() async {
    DateTime? fromDate = selectedDateRange?.start;
    DateTime? toDate = selectedDateRange?.end;

    return await showModalBottomSheet<DateTimeRange>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text("Select Date Range",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 20),

                  // FROM DATE
                  ListTile(
                    title: const Text("From Date"),
                    subtitle: Text(fromDate == null
                        ? "Select date"
                        : fromDate.toString().split(' ')[0]),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: fromDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );

                      if (picked != null) {
                        setModalState(() {
                          fromDate = picked;

                          if (toDate != null &&
                              toDate!.isBefore(fromDate!)) {
                            toDate = fromDate;
                          }
                        });
                      }
                    },
                  ),

                  // TO DATE
                  ListTile(
                    title: const Text("To Date"),
                    subtitle: Text(toDate == null
                        ? "Select date"
                        : toDate.toString().split(' ')[0]),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: toDate ?? fromDate ?? DateTime.now(),
                        firstDate: fromDate ?? DateTime(2020),
                        lastDate: DateTime.now(),
                      );

                      if (picked != null) {
                        setModalState(() {
                          toDate = picked;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () {
                      if (fromDate != null && toDate != null) {
                        Navigator.pop(
                          context,
                          DateTimeRange(start: fromDate!, end: toDate!),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please select both dates"),
                          ),
                        );
                      }
                    },
                    child: const Text("Apply"),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Map<String, double> getCategoryTotals() {
    Map<String, double> totals = {};
    for (var c in categories) {
      totals[c] = filteredExpenses.where((e) {
            return e.category == c ;}).fold(
          0.0,
              (sum, e) => sum + e.amount);
    }
    return totals;
  }

  @override
  Widget build(BuildContext context) {
    final categoryTotals = getCategoryTotals();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        backgroundColor: Colors.blue[50],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 10, right: 5),

        child: FloatingActionButton(
          backgroundColor: Color(0xFF1E3A8A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          onPressed: () {
            Navigator.pushNamed(context, "/receipt", arguments: widget.userEmail);
          },
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
      body: Column(
        children: [
          // ---- Bar Chart ----
          SizedBox(
            height: 250, // increased height
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: categoryTotals.values.isEmpty
                      ? 100
                      : categoryTotals.values.reduce((a, b) => a > b ? a : b) * 1.2,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false), // hide left
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false), // hide right
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false), // hide top
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (double value, meta) {
                          final index = value.toInt();
                          if (index >= categoryTotals.keys.length) return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              categoryTotals.keys.elementAt(index),
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: categoryTotals.entries
                      .toList()
                      .asMap()
                      .entries
                      .map(
                        (e) => BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value.value,
                          color: [
                            Colors.blue.shade900,
                            Colors.green.shade700,
                            Colors.red.shade700,
                            Colors.purple.shade700,
                            Colors.orange.shade700,
                            Colors.brown.shade700,
                          ][e.key % 6], // different color per bar
                          width: 40,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(2),
                            topRight: Radius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  )
                      .toList(),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),

          // ---- Search & Filter ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50, // reduced height
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search, size: 24),
                        hintText: 'Search by title',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (val) {
                        searchQuery = val;
                        filterExpenses();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  height: 45, // same as TextField
                  child: ElevatedButton.icon(
                    onPressed: showFilterDialog,
                    icon: const Icon(
                      Icons.filter_alt,
                      size: 24, // smaller icon to match text field
                    ),
                    label: const Text(''),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(0), // remove extra padding
                    // tighter
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---- Expense List ----
          Expanded(
            child: ListView.builder(
              itemCount: filteredExpenses.length,
              itemBuilder: (context, index) {
                final e = filteredExpenses[index];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.blue.shade100, // subtle background
                      child: Icon(
                        categoryIcons[e.category] ?? Icons.money,
                        color: Colors.blue, // icon color
                        size: 28,
                      ),
                    ),
                    title: Text(
                      e.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      e.category,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
                      onPressed: () {
                        showEditExpenseModal(
                          context: context,
                          e: e,
                          expenseList: filteredExpenses,
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),



      bottomNavigationBar: AppFooter(
        selectedIndex: 1, // FAQ tab selected
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, "/home");
              break;
            case 1:
              Navigator.pushNamed(
                context,
                "/expenses",
                arguments: widget.userEmail, // pass email here
              );
              break;
            case 2:
              Navigator.pushNamed(
                  context, "/about", arguments: widget.userEmail);
              break;
            case 3:
              Navigator.pushNamed(
                context,
                "/faq",
                arguments: widget.userEmail, // stay on FAQ but keep email
              );
              break;
            case 4:
              Navigator.pushNamed(context,
                '/contact',
                arguments: widget.userEmail,
              );
          }
        },
      ),
    );
  }
}