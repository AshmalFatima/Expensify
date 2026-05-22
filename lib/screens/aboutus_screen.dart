import 'package:flutter/material.dart';
import '../widgets/app_footer.dart';

class AboutUsScreen extends StatelessWidget {
  final String userEmail;

  AboutUsScreen({super.key, required this.userEmail});

  final Map<String, dynamic> aboutUsData = {
    "appName": "Expensify",
    "description":
    "Expensfy is a simple and smart expense tracking app that helps you manage your daily spending,  and achieve your financial goals.",
    "mission":
    "To make personal finance management easy, efficient, and accessible to everyone.",
    "vision": "Empower users to make smarter financial decisions effortlessly.",
    "team": [
      {"name": "Ashmal Fatima ", "role": "FA23-BSE-023"},
      {"name": "Burhan Ali", "role": "FA23-BSE-028"},

    ]
  };

  Widget buildSectionCard(IconData icon, String title, String content, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(10),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                  SizedBox(height: 4),
                  Text(content,
                      style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTeamCard(Map<String, String> member) {
    return Card(
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blueAccent,
          radius: 18,
          child: Text(member["name"]![0], style: TextStyle(color: Colors.white, fontSize: 14)),
        ),
        title: Text(member["name"]!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(member["role"]!, style: TextStyle(fontSize: 13)),
        trailing: Icon(Icons.person_outline, color: Colors.blueAccent, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("About Us"),
        backgroundColor: Colors.blue[50],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Name Section
              Center(
                child: Column(
                  children: [
                    Text(
                      aboutUsData["appName"],
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54),
                    ),


                  ],
                ),
              ),
              SizedBox(height: 20),

              // About Section
              Text(
                "About the App",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              buildSectionCard(Icons.info_outline, "Expensfy", aboutUsData["description"], Colors.orangeAccent),
              SizedBox(height: 20),
              // Mission Section
              Text(
                "Our Mission",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              buildSectionCard(Icons.flag, "Mission Statement", aboutUsData["mission"], Colors.green),
              SizedBox(height: 20),
              // Vision Section
              Text(
                "Our Vision",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              buildSectionCard(Icons.visibility, "Vision Statement", aboutUsData["vision"], Colors.purple),

              SizedBox(height: 20),
              Text(
                "Meet the Team",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              SizedBox(height: 6),
              Column(
                children: aboutUsData["team"]
                    .map<Widget>((member) => buildTeamCard(Map<String, String>.from(member)))
                    .toList(),
              ),

              SizedBox(height: 20),
              Center(
                child: Text(
                  "Logged in as: $userEmail",
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppFooter(
        selectedIndex: 2, // FAQ tab selected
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