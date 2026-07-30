import 'package:flutter/material.dart';

class PaymentScreen extends StatelessWidget {
  final String amount;
  const PaymentScreen({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Select Payment Method", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E88E5),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Text("Amount to Donate", style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 5),
                  Text("৳ $amount",
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildPaymentOption(context, "bKash", "assets/images/bkash.jpg"),
            _buildPaymentOption(context, "Nagad", "assets/images/nogod.jpg"),
            _buildPaymentOption(context, "Credit/Debit Card", "assets/images/card.png", icon: Icons.credit_card),
            const SizedBox(height: 30),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                'assets/images/4th.jpg',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 25),
            const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.verified_user, color: Colors.blue, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Secure 128-bit SSL Encrypted Payment",
                    style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(BuildContext context, String name, String imgPath, {IconData? icon}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: icon != null
            ? Icon(icon, size: 35, color: const Color(0xFF1E88E5))
            : Image.asset(imgPath, width: 35),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Processing $name payment..."),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF1E88E5),
            ),
          );
        },
      ),
    );
  }
}