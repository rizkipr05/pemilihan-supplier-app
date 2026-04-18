import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<dynamic>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = ApiService.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Evaluasi')),
      body: FutureBuilder<List<dynamic>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final items = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final date = DateTime.parse(item['created_at']);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.assignment_turned_in, color: Colors.indigo),
                  title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('dd MMM yyyy, HH:mm').format(date)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showDetails(item['id'], item['title']),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showDetails(int sessionId, String title) async {
    final details = await ApiService.getSessionDetails(sessionId);
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: details.length,
                itemBuilder: (context, i) {
                  final d = details[i];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${d['ranking']}')),
                    title: Text(d['supplier_name']),
                    trailing: Text(
                      double.parse(d['score'].toString()).toStringAsFixed(4),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
