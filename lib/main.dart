import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calories Tracker',
      home: CaloriesTracker(),
    );
  }
}

class CaloriesTracker extends StatefulWidget {
  @override
  _CaloriesTrackerState createState() => _CaloriesTrackerState();
}

class _CaloriesTrackerState extends State<CaloriesTracker> {
  List<Map<String, dynamic>> _foodItems = [];
  int _totalCalories = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? items = prefs.getStringList('foodItems');
    if (items != null) {
      setState(() {
        _foodItems = items.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
        _calculateTotal();
      });
    }
  }

  void _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> items = _foodItems.map((item) => jsonEncode(item)).toList();
    prefs.setStringList('foodItems', items);
  }

  void _calculateTotal() {
    _totalCalories = _foodItems.fold(0, (sum, item) => sum + (item['calories'] as int));
  }

  void _addFoodItem(String name, int calories) {
    setState(() {
      _foodItems.add({'name': name, 'calories': calories});
      _calculateTotal();
      _saveData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calories Tracker'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Total Calories: $_totalCalories',
              style: TextStyle(fontSize: 24),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _foodItems.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_foodItems[index]['name']),
                  subtitle: Text('${_foodItems[index]['calories']} calories'),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog();
        },
        child: Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController caloriesController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Food Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Food Name'),
              ),
              TextField(
                controller: caloriesController,
                decoration: InputDecoration(labelText: 'Calories'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                String name = nameController.text;
                int? calories = int.tryParse(caloriesController.text);
                if (name.isNotEmpty && calories != null) {
                  _addFoodItem(name, calories);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }
}