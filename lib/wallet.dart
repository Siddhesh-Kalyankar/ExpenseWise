import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensewise/goals_container.dart'; // Import GoalsContainer

class Wallet extends StatefulWidget {
  final Function(double) onReduceWalletBalance; // Callback to reduce balance

  const Wallet({super.key, required this.onReduceWalletBalance});

  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  double walletBalance = 0.0; // Current wallet balance
  String storedPassword = ''; // Will hold the actual wallet password

  @override
  void initState() {
    super.initState();
    _loadWalletBalance();
    _loadStoredPassword();
  }

  Future<void> _loadWalletBalance() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      walletBalance = prefs.getDouble('walletBalance') ?? 0.0;
    });
  }

  Future<void> _loadStoredPassword() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      storedPassword = prefs.getString('walletPassword') ?? '';
    });
  }

  Future<void> _updateWalletBalance(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      walletBalance += amount;
    });
    await prefs.setDouble('walletBalance', walletBalance);
  }

  Future<void> _reduceWalletBalance(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    if (walletBalance >= amount) {
      setState(() {
        walletBalance -= amount;
      });
      await prefs.setDouble('walletBalance', walletBalance);
      widget
          .onReduceWalletBalance(amount); // Notify the change to the home page
    } else {
      // Show error message if the balance is insufficient
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient balance!',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  void _onUpdate(String goalName, double goalAmount, double moneyAdded) {
    // Handle goal update here
  }

  void _showAddMoneyDialog() {
    final amountController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('Add Money', style: TextStyle(color: Colors.green)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Enter Amount',
                  labelStyle: TextStyle(color: Colors.green),
                  filled: true,
                  fillColor: Colors.grey[800],
                ),
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Enter Wallet Password',
                  labelStyle: TextStyle(color: Colors.green),
                  filled: true,
                  fillColor: Colors.grey[800],
                ),
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              onPressed: () {
                final enteredAmount = double.tryParse(amountController.text);
                final enteredPassword = passwordController.text;

                if (enteredAmount != null &&
                    enteredPassword == storedPassword) {
                  _updateWalletBalance(enteredAmount);
                  Navigator.pop(context);
                } else {
                  // Show error message if the password is incorrect
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Incorrect password or invalid amount',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text('Add Money', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showReduceMoneyDialog() {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('Reduce Money', style: TextStyle(color: Colors.red)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Enter Amount to Reduce',
                  labelStyle: TextStyle(color: Colors.red),
                  filled: true,
                  fillColor: Colors.grey[800],
                ),
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              onPressed: () {
                final enteredAmount = double.tryParse(amountController.text);
                if (enteredAmount != null) {
                  _reduceWalletBalance(enteredAmount);
                  Navigator.pop(context);
                } else {
                  // Show error message if the amount is invalid
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Invalid amount',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child:
                  Text('Reduce Money', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Balance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(12.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${walletBalance.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your available balance',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Row for Add Money and Reduce Money buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _showAddMoneyDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      'Add Money',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _showReduceMoneyDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      'Reduce Money',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 80),
              // GoalsContainer at the bottom
              GoalsContainer(
                onReduceWalletBalance:
                    _reduceWalletBalance, // Pass the reduce function
              ),
            ],
          ),
        ),
      ),
    );
  }
}
