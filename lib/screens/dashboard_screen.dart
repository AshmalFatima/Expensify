import '../widgets/app_footer.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/user.dart';
import '../services/expense_service.dart';
import '../Services/user_service.dart';
import '../models/expense.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatefulWidget {

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  AppUser? currentUser;
  List<Expense> expenses = [];
  bool isLoading = true;

  Future<void> loadData() async {

    try {

      final firebaseUser = FirebaseAuth.instance.currentUser;

      print("FIREBASE USER: $firebaseUser");

      if (firebaseUser == null) {

        print("NO FIREBASE USER FOUND");

        setState(() {
          isLoading = false;
        });

        return;
      }

      print("UID: ${firebaseUser.uid}");
      print("EMAIL: ${firebaseUser.email}");

      // FETCH USER
      final user =
      await UserService.getUser(firebaseUser.uid);

      print("USER FROM DATABASE: $user");

      // FETCH EXPENSES
      final data =
      await ExpenseService.getExpenses(
          firebaseUser.email!);



      setState(() {

        currentUser = user;

        expenses = data;

        isLoading = false;

      });

    }

    catch (e) {

      print("LOAD DATA ERROR: $e");

      setState(() {
        isLoading = false;
      });

    }
  }
  DateTime fromDate = DateTime.now().subtract(Duration(days: 30));
  DateTime toDate = DateTime.now();

  // DATE PICKERS
  Future<void> pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        fromDate = picked;
        if (fromDate.isAfter(toDate)) {
          toDate = fromDate;
        }
      });
    }
  }

  Future<void> pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: toDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        toDate = picked;
        if (toDate.isBefore(fromDate)) {
          fromDate = toDate;
        }
      });
    }
  }

  double getCategoryTotal(String category) {

    return expenses
        .where((e) {

      return e.category == category &&

          e.date.isAfter(
              fromDate.subtract(Duration(days: 1))) &&

          e.date.isBefore(
              toDate.add(Duration(days: 1)));

    }).fold(
        0.0,
            (sum, e) => sum + e.amount);
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {





    final filteredExpenses = expenses.where((e) {

      return e.date.isAfter(
          fromDate.subtract(Duration(days: 1))) &&

          e.date.isBefore(
              toDate.add(Duration(days: 1)));

    }).toList();

    double total = filteredExpenses.fold(
        0.0,
            (sum, e) => sum + e.amount);

    int crossAxis = MediaQuery.of(context).size.width > 900 ? 3 : 2;


    if (isLoading || currentUser == null) {

      return Scaffold(

        body: Center(
          child: CircularProgressIndicator(),
        ),

      );
    }
    final user = currentUser!;
    return Scaffold(

      backgroundColor: Colors.grey[100],

      body:

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      // User Name
                      Text(
                        " ${user.name}",
                        style: GoogleFonts.lato(
                          color: Colors.indigo,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // RIGHT: Icons
                      Row(
                        children: [

                          // PROFILE ICON
                          IconButton(
                            icon: Icon(Icons.person_outline,),
                            onPressed: () {
                              showProfileModal(context, user);
                            },
                          ),


                          // LOGOUT ICON
                          IconButton(
                            icon: Icon(Icons.logout,color: Colors.red,),
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/');
                            },
                          ),
                        ],
                      )
                    ],
                  ),

                  SizedBox(height: 10),

                  // =================== TOTAL SPENDING CARD ===================
                  Card(
                    color: Color(0xFF1E3A8A), // Dark Blue Card
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Top Row: Title + Filter Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total Spending",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              // Filter Button with Icon + Text
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF2563EB), // blue
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: Icon(Icons.tune, size: 18),
                                label: Text("Filter"),
                                onPressed: () => showFilterModal(context),
                              ),
                            ],
                          ),

                          SizedBox(height: 10),

                          // Total Amount Centered
                          Center(
                            child: Text(
                              "Rs. ${total.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          SizedBox(height: 10),

                          // Bottom Buttons: Add Expense & Reset Filter
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ButtonStyle(
                                    backgroundColor:
                                    MaterialStateProperty.resolveWith<Color>((states) {
                                      if (states.contains(MaterialState.hovered) ||
                                          states.contains(MaterialState.pressed)) {
                                        return Color(0xFF3B82F6); // lighter blue hover
                                      }
                                      return Color(0xFF2563EB); // dark professional blue
                                    }),
                                    foregroundColor:
                                    MaterialStateProperty.all(Colors.white),
                                    shape: MaterialStateProperty.all(
                                      RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    elevation: MaterialStateProperty.all(0),
                                    padding: MaterialStateProperty.all(
                                        EdgeInsets.symmetric(vertical: 12 , horizontal: 4)),
                                  ),
                                  icon: Icon(Icons.add),
                                  label: Text("Add Expense"),
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/add',arguments: user.email);
                                  },
                                ),
                              ),
                              SizedBox(width: 30),
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ButtonStyle(
                                    backgroundColor:
                                    MaterialStateProperty.resolveWith<Color>((states) {
                                      if (states.contains(MaterialState.hovered) ||
                                          states.contains(MaterialState.pressed)) {
                                        return Color(0xFF3B82F6); // lighter blue hover
                                      }
                                      return Color(0xFF2563EB); // dark professional blue
                                    }),
                                    foregroundColor:
                                    MaterialStateProperty.all(Colors.white),
                                    shape: MaterialStateProperty.all(
                                      RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    elevation: MaterialStateProperty.all(0),
                                    padding: MaterialStateProperty.all(
                                        EdgeInsets.symmetric(vertical: 12)),
                                  ),
                                  icon: Icon(Icons.refresh),
                                  label: Text("Reset Filter"),
                                  onPressed: () {
                                    setState(() {
                                      fromDate =
                                          DateTime.now().subtract(Duration(days: 30));
                                      toDate = DateTime.now();
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),


                  SizedBox(height: 16),


                  _buildProgressSection(user.email, total),


                  SizedBox(height: 16),



                  // 🔥 CATEGORY CARDS
                  GridView.count(
                    crossAxisCount: crossAxis,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.6,
                    children: [
                      _card("Food", Colors.orange, user.email, Icons.fastfood),
                      _card("Grocery", Colors.green, user.email, Icons.local_grocery_store),
                      _card("Medicine", Colors.red, user.email, Icons.medical_services),
                      _card("Shopping", Colors.purple, user.email, Icons.shopping_bag),
                      _card("Entertainment", Colors.blue, user.email, Icons.movie),
                      _card("Others", Colors.grey, user.email, Icons.category),
                    ],
                  ),



                  SizedBox(height: 16),


                  _buildPieAndGraph(user.email),


                ],
              ),
            ),
          ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 10, right: 5),

        child: FloatingActionButton(
          backgroundColor: Color(0xFF1E3A8A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
            onPressed: ()  {
               Navigator.pushNamed(context, '/receipt', arguments: user.email);

            },
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),



      bottomNavigationBar: AppFooter(
        selectedIndex: 0, // FAQ tab selected
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, "/home");
              break;
            case 1:
              Navigator.pushNamed(
                context,
                "/expenses",
                arguments: user.email, // pass email here
              );
              break;
            case 2:
              Navigator.pushNamed(
                  context, "/about", arguments: user.email);
              break;
            case 3:
              Navigator.pushNamed(
                context,
                "/faq",
                arguments: user.email, // stay on FAQ but keep email
              );
              break;
            case 4:
              Navigator.pushNamed(context,
                '/contact',
                arguments: user.email,
              );
          }
        },
      ),
    );
  }



  void showProfileModal(BuildContext context, user) {
    // Function to get initials from full name
    String getInitials(String name) {
      List<String> names = name.split(" ");
      String initials = "";
      if (names.isNotEmpty) {
        initials += names[0][0]; // first name first letter
        if (names.length > 1) {
          initials += names[names.length - 1][0]; // last name first letter
        }
      }
      return initials.toUpperCase();
    }

    showDialog(
      context: context,
      builder: (context) {
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 400),
          tween: Tween(begin: 0.8, end: 1.0),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // CLOSE ICON
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),

                      // IMAGE WITH INITIALS
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.blue.shade300,
                        child: Text(
                          getInitials(user.name),
                          style: GoogleFonts.lato(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      SizedBox(height: 12),

                      // NAME
                      Text(
                        user.name,
                        style: GoogleFonts.lato(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 4),

                      // SLOGAN
                      Text(
                        "Smarter Spending Starts Here",
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: Colors.amber,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                      SizedBox(height: 10),


                      Text(
                        "Welcome back, ${user.name.split(' ')[0]}!",
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: Colors.green,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                      SizedBox(height: 15),
                      Divider(),
                      SizedBox(height: 10),

                      // 📧 EMAIL
                      Row(
                        children: [
                          Icon(Icons.email_outlined, color: Colors.blue),
                          SizedBox(width: 10),
                          Text("Email",
                              style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          user.email,
                          style: GoogleFonts.lato(color: Colors.black54),
                        ),
                      ),

                      SizedBox(height: 15),

                      //  CONTACT
                      Row(
                        children: [
                          Icon(Icons.phone_outlined, color: Colors.green),
                          SizedBox(width: 10),
                          Text("Contact",
                              style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          user.contact,
                          style: GoogleFonts.lato(color: Colors.black54),
                        ),
                      ),

                      SizedBox(height: 20),

                      // LOGOUT BUTTON
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.logout),
                          label: Text("Logout"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              '/',
                            );
                          },
                        ),
                      ),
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


  // =================== FILTER MODAL ===================
  void showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  // BACK BUTTON
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      Navigator.pop(context); // closes modal
                    },
                  ),

                  Text(
                    "Filter Spending",
                    style: GoogleFonts.lato(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // EMPTY SPACE FOR BALANCE
                  SizedBox(width: 40),
                ],
              ),

              SizedBox(height: 20),

              // From & To Date Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: pickFromDate, // Reuse your function
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade100,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "From: ${fromDate.day}/${fromDate.month}/${fromDate.year}",
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: pickToDate, // Reuse your function
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade100,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "To: ${toDate.day}/${toDate.month}/${toDate.year}",
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

            ],
          ),
        );
      },
    );
  }

  // =================== DATE BUTTON ===================
  Widget _dateBtn(
      String label, DateTime? date, Function(DateTime) onDateSelected) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade100,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: () async {
        DateTime? picked = await showDatePicker(
          context: context, // ensure context
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) onDateSelected(picked);
      },
      child: Text(
        "$label: ${date != null ? '${date.day}/${date.month}/${date.year}' : 'Select'}",
        style: TextStyle(fontSize: 14),
      ),
    );
  }

  // PIE + GRAPH
  Widget _buildPieAndGraph(String email) {
    double width = MediaQuery.of(context).size.width;
    bool isMobile = width < 600;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: isMobile
            ? Column(
          children: [
            _pieChart(email),
            SizedBox(height: 16),
            _buildPromotionSection(),
          ],
        )
            : Row(
          children: [
            Expanded(child: _pieChart(email)),
            SizedBox(width: 16),
            Expanded(child: _buildPromotionSection(),),
          ],
        ),
      ),
    );
  }

  // PIE CHART
  Widget _pieChart(String email) {

    final data = [
      {"title": "Food", "value": getCategoryTotal("Food"), "color": Colors.orange.shade300},
      {"title": "Grocery", "value": getCategoryTotal("Grocery"), "color": Colors.green.shade300},
      {"title": "Medicine", "value": getCategoryTotal("Medicine"), "color": Colors.red.shade300},
      {"title": "Shopping", "value": getCategoryTotal("Shopping"), "color": Colors.purple.shade300},
      {"title": "Entertainment", "value": getCategoryTotal("Entertainment"), "color": Colors.blue.shade300},
      {"title": "Others", "value": getCategoryTotal("Others"), "color": Colors.grey.shade400},
    ];

    bool isEmpty = data.every((e) => (e["value"] as double) == 0);

    return Column(
      children: [

        SizedBox(
          height: 240,
          child: isEmpty
              ? _emptyPieState()
              : PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: data.map((e) {
                return PieChartSectionData(
                  color: e["color"] as Color,
                  value: e["value"] as double,
                  title: "",
                  radius: 60,
                );
              }).toList(),
            ),
          ),
        ),

        SizedBox(height: 10),

        isEmpty
            ? SizedBox()
            : Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: data.map((e) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: e["color"] as Color,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6),
                Text(e["title"] as String),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _emptyPieState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              Icons.pie_chart_outline,
              size: 70,
              color: Colors.grey.shade400,
            ),

            SizedBox(height: 10),

            Text(
              "No Expense Data Available",
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),

            SizedBox(height: 4),

            Text(
              "Your spending insights will appear here once you start tracking your expenses.\n\nKeep your finances organized and get a clear view of your spending habits.",
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                fontSize: 13,
                color: Colors.grey.shade500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromotionSection() {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isMobile = screenWidth < 600; // breakpoint for mobile

    double cardWidth = isMobile ? screenWidth * 0.8 : 160; // bigger on mobile
    MainAxisAlignment wrapAlignment =
    isMobile ? MainAxisAlignment.center : MainAxisAlignment.start;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.indigo.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Heading
            Text(
              "Why  Choose Expensify?",
              style: GoogleFonts.lato(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),
            SizedBox(height: 10),

            // Subheading / description
            Text(
              "Take control of your spending with smart insights and easy tracking. Know where your money goes and save more!",
              style: GoogleFonts.lato(
                fontSize: 14,
                color: Colors.indigo.shade700,
              ),
            ),
            SizedBox(height: 20),

            // Features in responsive cards
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
              children: [
                _featureCard(Icons.pie_chart, "Visual Spending",
                    "See your expenses in clear pie charts and summaries.", Colors.orange.shade200, cardWidth),
                _featureCard(Icons.schedule, "Smart Tracking",
                    "Track daily, weekly, or monthly spending effortlessly.", Colors.green.shade200, cardWidth),
                _featureCard(Icons.notifications, "Stay Alert",
                    "Get reminders and notifications about your expenses.", Colors.blue.shade200, cardWidth),
                _featureCard(Icons.security, "Safe & Private",
                    "Your data is secure and only visible to you.", Colors.purple.shade200, cardWidth),
              ],
            ),
          ],
        ),
      ),
    );
  }

// Updated feature card to accept width
  Widget _featureCard(IconData icon, String title, String desc, Color color, double width) {
    return Container(
      width: width,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center, // center content
        children: [
          Icon(icon, size: 28, color: Colors.black87),
          SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }




  // PROGRESS
  Widget _buildProgressSection(String email, double total) {
    // All categories with colors
    final categories = {
      "Food": Colors.orange,
      "Shopping": Colors.purple,
      "Grocery": Colors.green,
      "Medicine": Colors.red,
      "Transport": Colors.blue,
      "Entertainment": Colors.pink,
      "Utilities": Colors.teal,
      "Others": Colors.brown,
    };

    // Calculate total per category
    final categoryTotals = categories.keys.map((cat) {
      final value =
      getCategoryTotal(cat);
      return {'category': cat, 'value': value, 'color': categories[cat]};
    }).toList();

    // Sort descending by value
    categoryTotals.sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));

    // Take top 3
    final topCategories = categoryTotals.take(3).toList();

    return Card(
      color: Color(0xFFF5F5F5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Spending Breakdown",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1E3A8A),
              ),
            ),
            SizedBox(height: 12),

            // Show only top 3 categories
            ...topCategories.map((entry) {
              return _progress(entry['category'] as String, entry['color'] as Color, email, total);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _progress(String category, Color color, String email, double total) {
    double value = getCategoryTotal(category);

    double percent = total == 0 ? 0 : value / total;
    String percentText = (percent * 100).toStringAsFixed(1) + "%";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(category, style: TextStyle(fontWeight: FontWeight.w500)),
            Text(percentText, style: TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        SizedBox(height: 4),
        LinearProgressIndicator(
          value: percent,
          color: color,
          backgroundColor: Color(0xFFE0E0E0),
          minHeight: 8,
        ),
        SizedBox(height: 12),
      ],
    );
  }

  Widget _card(String title, Color color, String email, IconData icon) {

    double total = getCategoryTotal(title);

    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Rs. ${total.toStringAsFixed(0)}",
                    style: TextStyle(color: color)),
              ],
            ),
          )
        ],
      ),
    );
  }




}