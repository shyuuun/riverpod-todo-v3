import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_todo/models/todo.model.dart';

final todoListProvider = NotifierProvider<TodoList, List<Todo>>(TodoList.new);

class TodoList extends Notifier<List<Todo>> {
  @override
  List<Todo> build() => <Todo>[Todo(task: 'Wash Dishes')];

  void add(String task) {
    state = [...state, Todo(task: task)];
  }

  void remove(String id) {
    state = state.where((todo) => id != todo.id).toList();
  }

  void edit(String id, String newTask) {
    state = state
        .map(
          (todo) => todo.id == id
              ? Todo(id: todo.id, task: newTask, completed: todo.completed)
              : todo,
        )
        .toList();
  }

  void toggle(String id) {
    state = state.map((todo) {
      if (todo.id == id) {
        return Todo(id: todo.id, completed: !todo.completed, task: todo.task);
      } else {
        return todo;
      }
    }).toList();
  }
}

void main() {
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riverpod Todo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const TodoPage(),
    );
  }
}

class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  late TextEditingController taskController;
  final bool editMode = false;

  @override
  void initState() {
    taskController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  Future<String> _showEditTask(BuildContext context, String task) async {
    final controller = TextEditingController(text: task);

    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return Padding(
          padding: .only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            children: [
              const Text('Edit Task'),
              TextField(controller: controller),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(controller.text);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );

    return result ?? task;
  }

  @override
  Widget build(BuildContext context) {
    final todoList = ref.watch(todoListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("Todo Page")),
      body: Column(
        spacing: 8,
        children: [
          Text("My Todos"),

          TextField(controller: taskController),

          ElevatedButton(
            onPressed: () {
              if (taskController.text.isEmpty) return;
              ref.read(todoListProvider.notifier).add(taskController.text);
              taskController.text = "";
            },
            child: const Text("Add Task"),
          ),

          Expanded(
            child: ListView.separated(
              itemBuilder: (context, idx) => ListTile(
                onTap: () {
                  ref.read(todoListProvider.notifier).toggle(todoList[idx].id);
                },
                tileColor: todoList[idx].completed
                    ? Colors.redAccent
                    : Colors.transparent,
                title: Text(todoList[idx].task),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () async {
                        final value = await _showEditTask(
                          context,
                          todoList[idx].task,
                        );
                        ref
                            .read(todoListProvider.notifier)
                            .edit(todoList[idx].id, value);
                      },
                      icon: Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => ref
                          .read(todoListProvider.notifier)
                          .remove(todoList[idx].id),
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
              ),
              separatorBuilder: (context, index) => const Divider(),
              itemCount: todoList.length,
            ),
          ),
        ],
      ),
    );
  }
}
