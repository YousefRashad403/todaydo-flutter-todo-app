import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

const ink = Color(0xFF263832);
const leaf = Color(0xFF61745A);
const paper = Color(0xFFF5F0E6);
const clay = Color(0xFFB66F51);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());
  await Hive.openBox<Todo>('todosBox');
  runApp(const MyApp());
}

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isDone;

  Todo({required this.title, this.isDone = false});
}

class TodoAdapter extends TypeAdapter<Todo> {
  @override
  final typeId = 0;

  @override
  Todo read(BinaryReader reader) {
    return Todo(title: reader.readString(), isDone: reader.readBool());
  }

  @override
  void write(BinaryWriter writer, Todo obj) {
    writer.writeString(obj.title);
    writer.writeBool(obj.isDone);
  }
}

class TodoProvider extends ChangeNotifier {
  final Box<Todo> todosBox = Hive.box<Todo>('todosBox');

  List<Todo> get todos => todosBox.values.toList();
  int get count => todosBox.length;

  void addTodo(String title) {
    todosBox.add(Todo(title: title));
    notifyListeners();
  }

  void updateTodo(Todo todo, String newTitle) {
    todo.title = newTitle;
    todo.save();
    notifyListeners();
  }

  void toggleOrDelete(Todo todo) {
    if (todo.isDone) {
      todo.delete();
    } else {
      todo.isDone = true;
      todo.save();
    }
    notifyListeners();
  }

  void deleteTodo(Todo todo) {
    todo.delete();
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TodoProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ورق ووقت',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'serif',
          scaffoldBackgroundColor: ink,
          colorScheme: ColorScheme.fromSeed(
            seedColor: leaf,
            primary: leaf,
            surface: paper,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: ink,
            foregroundColor: paper,
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showTaskDialog(BuildContext context, TodoProvider provider,
      {Todo? todo}) async {
    final controller = TextEditingController(text: todo?.title ?? '');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: paper,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(todo == null ? 'أضف فكرة جديدة' : 'عدل الفكرة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'اكتب مهمتك هنا',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: leaf),
              onPressed: () {
                final title = controller.text.trim();
                if (title.isNotEmpty) {
                  if (todo == null) {
                    provider.addTodo(title);
                  } else {
                    provider.updateTodo(todo, title);
                  }
                }
                Navigator.pop(dialogContext);
              },
              child: Text(todo == null ? 'أضفها' : 'احفظ التعديل'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    final doneCount = provider.todos.where((todo) => todo.isDone).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showTaskDialog(context, provider),
          backgroundColor: clay,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.edit_note_rounded),
          label: const Text('فكرة جديدة'),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.spa_rounded, color: Color(0xFFE1B98A), size: 30),
                        const SizedBox(width: 10),
                        Text('ورق ووقت', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: paper, fontWeight: FontWeight.bold, letterSpacing: 1,
                        )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('رتب أفكارك. واترك مساحة لليوم.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: paper.withValues(alpha: .78))),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _countCard('كل الأفكار', provider.count, paper),
                        const SizedBox(width: 12),
                        _countCard('اكتملت', doneCount, const Color(0xFFE1B98A)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                  ),
                  child: provider.todos.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.local_florist_outlined, size: 56, color: leaf),
                                SizedBox(height: 14),
                                Text('صفحة جديدة تماما', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
                                SizedBox(height: 6),
                                Text('أضف أول فكرة. ودعها تبدأ بالنمو.', textAlign: TextAlign.center, style: TextStyle(color: leaf, fontSize: 16)),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 24, 18, 100),
                          itemCount: provider.todos.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final todo = provider.todos[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: leaf.withValues(alpha: .15)),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: todo.isDone,
                                    activeColor: leaf,
                                    shape: const CircleBorder(),
                                    onChanged: (_) => provider.toggleOrDelete(todo),
                                  ),
                                  Expanded(
                                    child: Text(todo.title, style: TextStyle(
                                      color: ink,
                                      fontSize: 18,
                                      decoration: todo.isDone ? TextDecoration.lineThrough : null,
                                      decorationColor: leaf,
                                      fontWeight: FontWeight.w600,
                                    )),
                                  ),
                                  IconButton(
                                    tooltip: 'تعديل',
                                    onPressed: () => _showTaskDialog(context, provider, todo: todo),
                                    icon: const Icon(Icons.edit_outlined, color: leaf),
                                  ),
                                  IconButton(
                                    tooltip: 'حذف',
                                    onPressed: () => provider.deleteTodo(todo),
                                    icon: const Icon(Icons.delete_outline_rounded, color: clay),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .15)),
      ),
      child: Text('$label  ·  $count', style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }
}
