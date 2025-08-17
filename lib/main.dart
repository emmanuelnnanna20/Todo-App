import 'package:flutter/material.dart';

void main() {
  runApp(TodoApp());
}

class TodoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TodoScreen(),
    );
  }
}

class Todo {
  String id;
  String title;
  String description;
  bool isCompleted;
  List<Todo> subTodos;
  String? parentId;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    List<Todo>? subTodos,
    this.parentId,
  }) : subTodos = subTodos ?? <Todo>[];
}

class TodoScreen extends StatefulWidget {
  @override
  _TodoScreenState createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  List<Todo> todos = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Add some sample data
    _addSampleData();
  }

  void _addSampleData() {
    final todo1 = Todo(
      id: '1',
      title: 'Complete Flutter Project',
      description: 'Build a todo app with drag and drop functionality',
    );
    
    final subTodo1 = Todo(
      id: '1-1',
      title: 'Design UI',
      description: 'Create the main interface',
      parentId: '1',
    );
    
    final subTodo2 = Todo(
      id: '1-2',
      title: 'Implement drag and drop',
      description: 'Add drag and drop for nesting',
      parentId: '1',
    );
    
    todo1.subTodos.addAll([subTodo1, subTodo2]);
    
    final todo2 = Todo(
      id: '2',
      title: 'Learn Dart',
      description: 'Master Dart programming language',
    );
    
    todos.addAll([todo1, todo2]);
  }

  void _addTodo({String? parentId}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(parentId != null ? 'Add Sub-Todo' : 'Add Todo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _titleController.clear();
                _descriptionController.clear();
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_titleController.text.trim().isNotEmpty) {
                  final newTodo = Todo(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    parentId: parentId,
                  );
                  
                  setState(() {
                    if (parentId != null) {
                      // Add as sub-todo
                      _addSubTodo(parentId, newTodo);
                    } else {
                      // Add as main todo
                      todos.add(newTodo);
                    }
                  });
                  
                  Navigator.of(context).pop();
                  _titleController.clear();
                  _descriptionController.clear();
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _addSubTodo(String parentId, Todo subTodo) {
    for (var todo in todos) {
      if (todo.id == parentId) {
        todo.subTodos.add(subTodo);
        return;
      }
      // Check in sub-todos recursively
      if (_addSubTodoRecursive(todo.subTodos, parentId, subTodo)) {
        return;
      }
    }
  }

  bool _addSubTodoRecursive(List<Todo> todoList, String parentId, Todo subTodo) {
    for (var todo in todoList) {
      if (todo.id == parentId) {
        todo.subTodos.add(subTodo);
        return true;
      }
      if (_addSubTodoRecursive(todo.subTodos, parentId, subTodo)) {
        return true;
      }
    }
    return false;
  }

  void _toggleTodoStatus(String todoId) {
    setState(() {
      _toggleTodoStatusRecursive(todos, todoId);
    });
  }

  bool _toggleTodoStatusRecursive(List<Todo> todoList, String todoId) {
    for (var todo in todoList) {
      if (todo.id == todoId) {
        todo.isCompleted = !todo.isCompleted;
        // If marking as completed, mark all sub-todos as completed too
        if (todo.isCompleted) {
          _markAllSubTodosCompleted(todo.subTodos);
        }
        return true;
      }
      if (_toggleTodoStatusRecursive(todo.subTodos, todoId)) {
        return true;
      }
    }
    return false;
  }

  void _markAllSubTodosCompleted(List<Todo> subTodos) {
    for (var subTodo in subTodos) {
      subTodo.isCompleted = true;
      _markAllSubTodosCompleted(subTodo.subTodos);
    }
  }

  void _deleteTodo(String todoId) {
    setState(() {
      todos.removeWhere((todo) => todo.id == todoId);
      _deleteFromSubTodos(todos, todoId);
    });
  }

  void _deleteFromSubTodos(List<Todo> todoList, String todoId) {
    for (var todo in todoList) {
      todo.subTodos.removeWhere((subTodo) => subTodo.id == todoId);
      _deleteFromSubTodos(todo.subTodos, todoId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Todo App'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: todos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No todos yet!',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the + button to add your first todo',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: todos.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (oldIndex < newIndex) {
                    newIndex -= 1;
                  }
                  final Todo item = todos.removeAt(oldIndex);
                  todos.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                return _buildTodoItem(todos[index], 0, key: ValueKey(todos[index].id));
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTodo(),
        child: Icon(Icons.add),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTodoItem(Todo todo, int depth, {Key? key}) {
    return Card(
      key: key,
      margin: EdgeInsets.only(
        bottom: 8,
        left: depth * 20.0,
      ),
      elevation: 2,
      child: Column(
        children: [
          ListTile(
            leading: Checkbox(
              value: todo.isCompleted,
              onChanged: (bool? value) {
                _toggleTodoStatus(todo.id);
              },
              activeColor: Colors.green,
            ),
            title: Text(
              todo.title,
              style: TextStyle(
                decoration: todo.isCompleted 
                    ? TextDecoration.lineThrough 
                    : TextDecoration.none,
                color: todo.isCompleted 
                    ? Colors.grey[600] 
                    : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: todo.description.isNotEmpty
                ? Text(
                    todo.description,
                    style: TextStyle(
                      decoration: todo.isCompleted 
                          ? TextDecoration.lineThrough 
                          : TextDecoration.none,
                      color: todo.isCompleted 
                          ? Colors.grey[500] 
                          : Colors.grey[700],
                    ),
                  )
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.add_task, color: Colors.blue[600]),
                  onPressed: () => _addTodo(parentId: todo.id),
                  tooltip: 'Add sub-todo',
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red[600]),
                  onPressed: () => _deleteTodo(todo.id),
                  tooltip: 'Delete todo',
                ),
              ],
            ),
          ),
          // Sub-todos
          if (todo.subTodos.isNotEmpty)
            Column(
              children: todo.subTodos
                  .map((subTodo) => _buildTodoItem(
                        subTodo, 
                        depth + 1,
                        key: ValueKey(subTodo.id),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}