import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

class GoalsContainer extends StatefulWidget {
  final Function(double)
      onReduceWalletBalance; // Callback to reduce wallet balance

  const GoalsContainer({super.key, required this.onReduceWalletBalance});

  @override
  _GoalsContainerState createState() => _GoalsContainerState();
}

class _GoalsContainerState extends State<GoalsContainer> {
  String goalName = '';
  double goalPrice = 0;
  double currentProgress = 0;
  TextEditingController goalController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController addMoneyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGoal();
  }

  Future<void> _loadGoal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      goalName = prefs.getString('goalName') ?? '';
      goalPrice = prefs.getDouble('goalPrice') ?? 0;
      currentProgress = prefs.getDouble('currentProgress') ?? 0;
    });
  }

  Future<void> _saveGoal() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('goalName', goalName);
    prefs.setDouble('goalPrice', goalPrice);
    prefs.setDouble('currentProgress', currentProgress);
  }

  void _resetGoal() {
    setState(() {
      goalName = '';
      goalPrice = 0;
      currentProgress = 0;
    });
    _saveGoal();
  }

  void _addMoney(double amount) {
    setState(() {
      if (amount <= 0) return; // Ensure valid amount
      currentProgress += amount;
      widget.onReduceWalletBalance(amount); // Reduce from wallet

      if (currentProgress >= goalPrice) {
        _showGoalCompletedDialog();
        _resetGoal();
      }
    });
    _saveGoal();
  }

  void _showGoalCompletedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Goal Completed!'),
        content:
            Text('You have completed the goal "$goalName". Set a new goal!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Goals',
            style: TextStyle(
              fontSize: 24,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Achieve your goal',
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 16),
          TextField(
            controller: goalController,
            decoration: InputDecoration(
              labelText: 'Set Goal Name',
              labelStyle: TextStyle(color: Colors.white), // Updated label color
              filled: true,
              fillColor: Colors.blueGrey[800], // Updated background color
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(color: Colors.white),
          ),
          SizedBox(height: 8),
          TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Set Goal Price',
              labelStyle: TextStyle(color: Colors.white), // Updated label color
              filled: true,
              fillColor: Colors.blueGrey[800], // Updated background color
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(color: Colors.white),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                goalName = goalController.text;
                goalPrice = double.tryParse(priceController.text) ?? 0;
                currentProgress = 0;
                _saveGoal();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Set Goal'),
          ),
          SizedBox(height: 16),
          TextField(
            controller: addMoneyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Add Money',
              labelStyle: TextStyle(color: Colors.white), // Updated label color
              filled: true,
              fillColor: Colors.blueGrey[800], // Updated background color
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            style: TextStyle(color: Colors.white),
          ),
          ElevatedButton(
            onPressed: () {
              double addAmount = double.tryParse(addMoneyController.text) ?? 0;
              _addMoney(addAmount);
              addMoneyController.clear();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Add Money'),
          ),
          SizedBox(height: 16),
          Text(
            'Goal: $goalName',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
          Text(
            'Goal Price: ₹$goalPrice',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
          Text(
            'Current Progress: ₹$currentProgress',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
          SizedBox(height: 16),
          // Display progress using fl_chart
          if (goalPrice > 0)
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: _buildChartSections(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    return [
      PieChartSectionData(
        color: Colors.blue,
        value: currentProgress,
        title: '${(currentProgress / goalPrice * 100).toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.grey[300]!,
        value: goalPrice - currentProgress,
        title: '',
        radius: 60,
      ),
    ];
  }
}
