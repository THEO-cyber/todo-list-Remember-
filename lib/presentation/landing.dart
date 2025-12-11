import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../model/todo.dart';
import '../widget/todo_cards.dart';
import '../widget/responsive_scaffold.dart';
import 'todo_edit_page.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Todo> todos = [];
  bool loading = true;
  String searchQ = '';
  int? filterPriority;
  bool? showDone; // null = all, true = done only, false = not done only
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    todos = await DBHelper.instance.fetchTodos(
      q: searchQ.isEmpty ? null : searchQ,
      filterPriority: filterPriority,
      showDone: showDone,
    );
    setState(() => loading = false);
  }

  Future<void> _openEditor([Todo? item]) async {
    final result = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (_) => TodoEditPage(initial: item)),
    );
    if (result != null) {
      if (item == null) {
        await DBHelper.instance.insertTodo(result);
      } else {
        await DBHelper.instance.updateTodo(result.copyWith(id: item.id));
      }
      await _load();
    }
  }

  Future<void> _toggleDone(Todo t) async {
    final updated = t.copyWith(done: !t.done);
    await DBHelper.instance.updateTodo(updated);
    await _load();
  }

  Future<void> _delete(Todo t) async {
    if (t.id != null) {
      await DBHelper.instance.deleteTodo(t.id!);
      await _load();
    }
  }

  Widget _buildBody() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (todos.isEmpty)
      return Center(
        child: Text(
          'No tasks — add your first one!',
          style: TextStyle(color: Colors.grey[700]),
        ),
      );

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: todos.length,
        itemBuilder: (context, i) {
          final t = todos[i];
          return Slidable(
            key: ValueKey(t.id),
            endActionPane: ActionPane(
              motion: const DrawerMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) => _openEditor(t),
                  backgroundColor: Colors.blue,
                  icon: Icons.edit,
                  label: 'Edit',
                ),
                SlidableAction(
                  onPressed: (_) => _delete(t),
                  backgroundColor: Colors.red,
                  icon: Icons.delete,
                  label: 'Delete',
                ),
              ],
            ),
            child: TodoCard(
              todo: t,
              onToggle: () => _toggleDone(t),
              onEdit: () => _openEditor(t),
              onDelete: () => _delete(t),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'FocusTodo',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search tasks...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      searchQ = v;
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<int?>(
                  onSelected: (v) {
                    filterPriority = v;
                    _load();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: null, child: Text('All priorities')),
                    PopupMenuItem(value: 0, child: Text('Low')),
                    PopupMenuItem(value: 1, child: Text('Medium')),
                    PopupMenuItem(value: 2, child: Text('High')),
                  ],
                  icon: const Icon(Icons.filter_list),
                ),
                const SizedBox(width: 6),
                PopupMenuButton<String?>(
                  onSelected: (v) {
                    if (v == 'all')
                      showDone = null;
                    else if (v == 'done')
                      showDone = true;
                    else
                      showDone = false;
                    _load();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'all', child: Text('All')),
                    PopupMenuItem(value: 'pending', child: Text('Pending')),
                    PopupMenuItem(value: 'done', child: Text('Completed')),
                  ],
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
