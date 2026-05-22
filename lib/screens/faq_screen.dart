import 'package:flutter/material.dart';
import '../widgets/app_footer.dart';

class FaqScreen extends StatelessWidget {
  final String userEmail;
  const FaqScreen({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        "q": "What is Expensify?",
        "a": "Expensify helps you track and manage your daily expenses easily and efficiently."
      },
      {
        "q": "Is my data secure?",
        "a": "Yes, your data is securely stored and only visible to you."
      },
      {
        "q": "Can I filter expenses?",
        "a": "Yes, you can filter your expenses by date, category for better insights."
      },
      {
        "q": "Is this app free?",
        "a": "Yes, the basic version of Expense Lens is completely free to use."
      },
      {
        "q": "Can I export my data?",
        "a": "Currently, you can view detailed reports. Export options are coming soon."
      },
      {
        "q": "Does Expensify support multiple currencies?",
        "a": "Yes, you can manage expenses in different currencies according to your needs."
      },
      {
        "q": "Can I set a budget limit?",
        "a": "No, for now you can not set monthly or weekly budgets "
      },
      {
        "q": "Is there a premium version?",
        "a": "Yes, the premium version offers advanced analytics, unlimited categories, and more features, will bw launched soon"
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("FAQs"),
        centerTitle: true,
        backgroundColor: Colors.blue[50],
        elevation: 2,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ExpansionTile(
              leading: const Icon(
                Icons.help_outline,
                color: Colors.indigo,
                size: 28,
              ),
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                faqs[index]["q"]!,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.indigo,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    faqs[index]["a"]!,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AppFooter(
        selectedIndex: 3, // FAQ tab selected
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, "/home");
              break;
            case 1:
              Navigator.pushNamed(
                context,
                "/expenses",
                arguments: userEmail, // pass email here
              );
              break;
            case 2:
              Navigator.pushNamed(
                  context, "/about", arguments: userEmail);
              break;
            case 3:
              Navigator.pushNamed(
                context,
                "/faq",
                arguments: userEmail, // stay on FAQ but keep email
              );
              break;
            case 4:
              Navigator.pushNamed(context,
                '/contact',
                arguments: userEmail,
              );
          }
        },
      ),
    );
  }
}