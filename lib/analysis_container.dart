import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalysisContainer extends StatefulWidget {
  const AnalysisContainer({super.key});

  @override
  _AnalysisContainerState createState() => _AnalysisContainerState();
}

class _AnalysisContainerState extends State<AnalysisContainer> {
  final TextEditingController _earningsController = TextEditingController();
  final TextEditingController _savingsController = TextEditingController();
  final TextEditingController _expensesController = TextEditingController();
  final TextEditingController _investmentsController = TextEditingController();

  double earnings = 0;
  double savings = 0;
  double expenses = 0;
  double investments = 0;

  List<PieChartSectionData> getPieChartData() {
    List<PieChartSectionData> sections = [];
    if (earnings > 0) {
      sections.add(PieChartSectionData(
          value: (expenses / earnings) * 100,
          title:
              'Expenses\n${((expenses / earnings) * 100).toStringAsFixed(1)}%',
          color: Colors.red));
      sections.add(PieChartSectionData(
          value: (savings / earnings) * 100,
          title: 'Savings\n${((savings / earnings) * 100).toStringAsFixed(1)}%',
          color: Colors.green));
      sections.add(PieChartSectionData(
          value: (investments / earnings) * 100,
          title:
              'Investments\n${((investments / earnings) * 100).toStringAsFixed(1)}%',
          color: Colors.blue));
    }
    return sections;
  }

  void updateChart() {
    setState(() {
      earnings = double.tryParse(_earningsController.text) ?? 0;
      savings = double.tryParse(_savingsController.text) ?? 0;
      expenses = double.tryParse(_expensesController.text) ?? 0;
      investments = double.tryParse(_investmentsController.text) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Set background to black
      appBar: AppBar(
        title: Text(
          'Financial Analysis',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black, // Set AppBar background to black
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          color: Colors.white,
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.bar_chart, color: Colors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Analysis',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Enter your earnings, savings, expenses, and investments below:',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 10),
            // Input Fields
            TextField(
              controller: _earningsController,
              decoration: InputDecoration(
                labelText: 'Earnings',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor:
                    Colors.black, // Use black background for input fields
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white), // White border
                ),
              ),
              style: TextStyle(color: Colors.white), // White text
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _savingsController,
              decoration: InputDecoration(
                labelText: 'Savings',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor:
                    Colors.black, // Use black background for input fields
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white), // White border
                ),
              ),
              style: TextStyle(color: Colors.white), // White text
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _expensesController,
              decoration: InputDecoration(
                labelText: 'Expenses',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor:
                    Colors.black, // Use black background for input fields
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white), // White border
                ),
              ),
              style: TextStyle(color: Colors.white), // White text
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _investmentsController,
              decoration: InputDecoration(
                labelText: 'Investments',
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor:
                    Colors.black, // Use black background for input fields
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white), // White border
                ),
              ),
              style: TextStyle(color: Colors.white), // White text
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  updateChart();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                ),
                child:
                    Text('Update Chart', style: TextStyle(color: Colors.black)),
              ),
            ),
            const SizedBox(height: 20),
            // Pie Chart
            SizedBox(
              height: 350, // Increased height
              child: PieChart(
                PieChartData(
                  sections: getPieChartData(),
                  centerSpaceRadius: 80, // Increased center space radius
                  sectionsSpace: 2, // Space between sections
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Analysis Cards
            buildAnalysisCard('Total Earnings', earnings.toString()),
            buildAnalysisCard('Total Savings', savings.toString()),
            buildAnalysisCard('Total Expenses', expenses.toString()),
            buildAnalysisCard('Total Investments', investments.toString()),
            const SizedBox(height: 20), // Add some spacing
          ],
        ),
      ),
    );
  }

  Widget buildAnalysisCard(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '₹$value',
            style: TextStyle(
              fontSize: 16,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
