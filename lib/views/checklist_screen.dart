import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/checklist_viewmodel.dart';
import 'guide_screen.dart';

class SiagaScreen extends StatelessWidget {
  const SiagaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(tabs: [Tab(text: 'Checklist'), Tab(text: 'Panduan offline')]),
          Expanded(child: TabBarView(children: [ChecklistScreen(), GuideScreen()])),
        ],
      ),
    );
  }
}

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final err = await context.read<ChecklistViewModel>().add(_controller.text);
    if (!mounted) return;
    setState(() => _error = err);
    if (err == null) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChecklistViewModel>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: 'Tambah item',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: IconButton.filled(onPressed: _add, icon: const Icon(Icons.add), tooltip: 'Tambah item'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Progres: ${vm.doneCount}/${vm.items.length}'),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final item in vm.items)
                Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete),
                  ),
                  onDismissed: (_) => vm.remove(item),
                  child: CheckboxListTile(
                    value: item.isDone,
                    title: Text(item.title),
                    onChanged: (_) => vm.toggle(item),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
