import 'package:flutter/material.dart';

void main() => runApp(const TodoApp());

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

class Todo {
  Todo({required this.title, this.done = false});

  String title;
  bool done;
}

enum Filter { all, active, completed }

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Todo> _todos = [];
  final TextEditingController _controller = TextEditingController();
  Filter _filter = Filter.all;

  List<Todo> get _visibleTodos {
    switch (_filter) {
      case Filter.active:
        return _todos.where((t) => !t.done).toList();
      case Filter.completed:
        return _todos.where((t) => t.done).toList();
      case Filter.all:
        return _todos;
    }
  }

  void _addTodo() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _todos.insert(0, Todo(title: text)));
    _controller.clear();
  }

  void _toggle(Todo todo) => setState(() => todo.done = !todo.done);

  void _delete(Todo todo) => setState(() => _todos.remove(todo));

  void _clearCompleted() => setState(() => _todos.removeWhere((t) => t.done));

  Future<void> _edit(Todo todo) async {
    final editController = TextEditingController(text: todo.title);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit task'),
        content: TextField(
          controller: editController,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, editController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      setState(() => todo.title = result.trim());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _todos.where((t) => !t.done).length;
    final todos = _visibleTodos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          if (_todos.any((t) => t.done))
            TextButton(
              onPressed: _clearCompleted,
              child: const Text('Clear completed'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTodo(),
                    decoration: const InputDecoration(
                      hintText: 'Add a new task...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addTodo,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<Filter>(
              segments: const [
                ButtonSegment(value: Filter.all, label: Text('All')),
                ButtonSegment(value: Filter.active, label: Text('Active')),
                ButtonSegment(value: Filter.completed, label: Text('Done')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '$remaining task${remaining == 1 ? '' : 's'} remaining',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          Expanded(
            child: todos.isEmpty
                ? const Center(child: Text('Nothing here yet 🎉'))
                : ListView.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return Dismissible(
                  key: ObjectKey(todo),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _delete(todo),
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.done,
                      onChanged: (_) => _toggle(todo),
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration:
                        todo.done ? TextDecoration.lineThrough : null,
                        color: todo.done ? Colors.grey : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _edit(todo),
                    ),
                    onTap: () => _toggle(todo),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}