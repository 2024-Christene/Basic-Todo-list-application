import 'package:flutter/material.dart';
import '../models/todo.dart';

class DashboardScreen extends StatelessWidget {
  final List<Todo> todos;

  const DashboardScreen({
    super.key,
    required this.todos,
  });

  @override
  Widget build(BuildContext context) {
    int total = todos.length;
    int completed = todos.where((t) => t.isDone).length;
    int pending = total - completed;

    int highPriority =
        todos.where((t) => t.priority == "High").length;

    double completionRate =
        total == 0 ? 0 : (completed / total) * 100;

    Map<String, int> categoryCount = {};

    for (var todo in todos) {
      categoryCount[todo.category] =
          (categoryCount[todo.category] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCard("Total", total, Colors.blue),
                _buildCard("Done", completed, Colors.green),
                _buildCard("Pending", pending, Colors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCard("High Priority", highPriority, Colors.red),
                _buildCard(
                  "Completion",
                  "${completionRate.toStringAsFixed(1)}%",
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Category Breakdown",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                children: categoryCount.entries.map((entry) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.folder),
                      title: Text(entry.key),
                      trailing: Text(entry.value.toString()),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, dynamic value, Color color) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(title),
        ],
      ),
    );
  }
}