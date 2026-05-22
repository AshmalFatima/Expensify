import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const AppFooter({super.key, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _footerIcon(Icons.info, "About Us", 2),
          _footerIcon(Icons.pie_chart, "Expenses", 1),
          _footerIcon(Icons.home, "Home", 0),
          _footerIcon(Icons.help_outline, "FAQ", 3),
          _footerIcon(Icons.email, "Contact Us", 4),
        ],
      ),
    );
  }

  Widget _footerIcon(IconData icon, String label, int index) {
    bool isSelected = index == selectedIndex;
    Color color = isSelected ? Colors.blue : Colors.grey.shade600;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}