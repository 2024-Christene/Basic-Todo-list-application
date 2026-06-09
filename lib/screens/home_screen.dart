import 'package:flutter/material.dart';
import '../models/todo.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];

  final TextEditingController controller = TextEditingController();

  DateTime? selectedDate;

  final List<String> categories = [
    "All",
    "Work",
    "Personal",
    "Study",
    "Shopping"
  ];

  final List<String> priorities = [
    "High",
    "Medium",
    "Low",
  ];

  String selectedCategory = "All";

  // 🔎 SEARCH + FILTER STATE
  String searchQuery = "";
  String statusFilter = "All";
  String priorityFilter = "All";

  Color getCategoryBackgroundColor(String category) {
    switch (category) {
      case "Work":
        return const Color(0xFFFFE5E5);
      case "Study":
        return const Color(0xFFE8F1FF);
      case "Personal":
        return const Color(0xFFE8FFF1);
      case "Shopping":
        return const Color(0xFFFFF4D6);
      default:
        return const Color(0xFFF0F0F0);
    }
  }

  Color getPriorityColor(String priority) {
    switch (priority) {
      case "High":
        return const Color.fromARGB(255, 228, 40, 40);
      case "Medium":
        return const Color.fromARGB(255, 240, 109, 100);
      case "Low":
        return const Color.fromARGB(255, 238, 167, 167);
      default:
        return const Color.fromARGB(255, 228, 211, 211);
    }
  }

  void addTask() {
    controller.clear();
    selectedDate = null;

    String selectedTaskCategory =
        selectedCategory == "All" ? "Work" : selectedCategory;

    String selectedPriority = "Medium";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Add Task"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    decoration:
                        const InputDecoration(hintText: "Enter task"),
                  ),

                  const SizedBox(height: 12),

                  DropdownButton<String>(
                    value: selectedTaskCategory,
                    isExpanded: true,
                    items: categories
                        .where((c) => c != "All")
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedTaskCategory = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  DropdownButton<String>(
                    value: selectedPriority,
                    isExpanded: true,
                    items: priorities
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(p),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedPriority = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );

                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      selectedDate == null
                          ? "Select Due Date"
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      setState(() {
                        todos.add(
                          Todo(
                            title: controller.text.trim(),
                            category: selectedTaskCategory,
                            priority: selectedPriority,
                            dueDate: selectedDate,
                          ),
                        );
                      });

                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void toggleTask(int index) {
    setState(() {
      todos[index].isDone = !todos[index].isDone;
    });
  }

  void deleteTask(int index) {
    setState(() {
      todos.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Todo> filteredTodos = todos.where((todo) {
      final matchesCategory =
          selectedCategory == "All" || todo.category == selectedCategory;

      final matchesSearch =
          todo.title.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus = statusFilter == "All" ||
          (statusFilter == "Completed" && todo.isDone) ||
          (statusFilter == "Pending" && !todo.isDone);

      final matchesPriority =
          priorityFilter == "All" || todo.priority == priorityFilter;

      return matchesCategory &&
          matchesSearch &&
          matchesStatus &&
          matchesPriority;
    }).toList();

    int pendingTasks = todos.where((t) => !t.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Tasks"),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DashboardScreen(todos: todos),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(widget.isDarkMode
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text("$pendingTasks tasks remaining"),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "Search tasks...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: statusFilter,
                  items: const [
                    DropdownMenuItem(value: "All", child: Text("All")),
                    DropdownMenuItem(
                        value: "Completed", child: Text("Completed")),
                    DropdownMenuItem(
                        value: "Pending", child: Text("Pending")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      statusFilter = value!;
                    });
                  },
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: priorityFilter,
                  items: const [
                    DropdownMenuItem(
                        value: "All", child: Text("All Priority")),
                    DropdownMenuItem(value: "High", child: Text("High")),
                    DropdownMenuItem(value: "Medium", child: Text("Medium")),
                    DropdownMenuItem(value: "Low", child: Text("Low")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      priorityFilter = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: filteredTodos.isEmpty
                ? const Center(child: Text("No Tasks Yet"))
                : ListView.builder(
                    itemCount: filteredTodos.length,
                    itemBuilder: (context, index) {
                      final todo = filteredTodos[index];
                      final actualIndex = todos.indexOf(todo);

                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isDone,
                            onChanged: (_) => toggleTask(actualIndex),
                          ),
                          title: Text(todo.title),
                          subtitle: Text(
                              "${todo.category} • ${todo.priority}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {}),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () =>
                                    deleteTask(actualIndex),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTask,
        icon: const Icon(Icons.add),
        label: const Text("Add Task"),
      ),
    );
  }
}