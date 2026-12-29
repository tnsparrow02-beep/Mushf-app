import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

class DuaPage extends StatefulWidget {
  const DuaPage({super.key});
  @override
  State<DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<DuaPage> {
  List<String> _list = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() {
          _list = p.getStringList('duas') ?? [];
          _ready = true;
        });
      }
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('duas', _list);
  }

  Future<void> _edit([int? i]) async {
    var text = i == null ? '' : _list[i];
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(i == null ? 'دعاء جديد' : 'تعديل الدعاء'),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, text), child: const Text('حفظ')),
        ],
      ),
    );
    final v = res?.trim() ?? '';
    if (v.isEmpty || !mounted) return;
    setState(() => i == null ? _list.add(v) : _list[i] = v);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أدعيتي المفضلة')),
      floatingActionButton: _ready
          ? FloatingActionButton(onPressed: _edit, child: const Icon(Icons.add_rounded))
          : null,
      body: _list.isEmpty
          ? const Center(child: Text('اضغط + لإضافة دعاء', style: TextStyle(fontSize: 17)))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              itemCount: _list.length,
              itemBuilder: (_, i) => Card(
                color: kCard(context),
                child: ListTile(
                  title: Text(_list[i],
                      style: TextStyle(fontSize: 19, height: 1.9, color: kText(context))),
                  onTap: () => _edit(i),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () {
                      setState(() => _list.removeAt(i));
                      _save();
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
