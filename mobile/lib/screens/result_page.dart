import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/supplier.dart';
import '../services/api_service.dart';

import '../utils/theme.dart';

import '../models/criterion.dart';

class ResultPage extends StatelessWidget {
  final List<Supplier> suppliers;
  final List<double> scores;
  final List<Criterion> criteria;
  final List<double> criteriaWeights;
  final double criteriaCR;
  final List<double> supplierCRs;

  const ResultPage({
    super.key, 
    required this.suppliers, 
    required this.scores,
    required this.criteria,
    required this.criteriaWeights,
    required this.criteriaCR,
    required this.supplierCRs,
  });

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> results = [];
    for (int i = 0; i < suppliers.length; i++) {
      results.add({
        'supplier': suppliers[i],
        'score': scores[i],
      });
    }
    results.sort((a, b) => b['score'].compareTo(a['score']));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hasil Perhitungan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Peringkat"),
              Tab(text: "Detail Analisis"),
            ],
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: TabBarView(
          children: [
            _buildRankingView(context, results),
            _buildDetailView(context),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingView(BuildContext context, List<Map<String, dynamic>> results) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Analisis Akhir", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
            const Text("Berdasarkan perhitungan AHP, berikut adalah urutan supplier terbaik:", style: TextStyle(color: AppTheme.textMutedColor)),
            const SizedBox(height: 32),
            
            // Winner Card
            _buildWinnerCard(context, results[0]),
            const SizedBox(height: 32),

            Text("Visualisasi Skor", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 16),
            Container(
              height: 240,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value < 0 || value >= results.length) return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text('S${value.toInt() + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: results.asMap().entries.map((e) => BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value['score'],
                        gradient: LinearGradient(
                          colors: e.key == 0 
                            ? [AppTheme.primaryColor, AppTheme.accentColor]
                            : [Colors.grey.shade400, Colors.grey.shade300],
                        ),
                        width: 20,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      )
                    ],
                  )).toList(),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            Text("Peringkat Lengkap", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 16),
            ...results.asMap().entries.map((e) {
              final res = e.value;
              final index = e.key;
              final bool isWinner = index == 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isWinner ? AppTheme.primaryColor.withOpacity(0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: isWinner ? Border.all(color: AppTheme.primaryColor.withOpacity(0.2)) : null,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: isWinner ? Colors.amber : Colors.grey.shade100,
                    child: Text('${index + 1}', style: TextStyle(color: isWinner ? Colors.white : AppTheme.textColor, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(res['supplier'].name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('ID: ${res['supplier'].code}', style: const TextStyle(fontSize: 12)),
                  trailing: Text(
                    (res['score'] as double).toStringAsFixed(4),
                    style: TextStyle(
                      fontWeight: FontWeight.w900, 
                      fontSize: 18, 
                      color: isWinner ? AppTheme.primaryColor : AppTheme.textColor
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _save(context, results),
                icon: const Icon(Icons.bookmark_added_rounded),
                label: const Text("Simpan Hasil Evaluasi"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
  }

  Widget _buildDetailView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Bobot Kriteria", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text("Proporsi kepentingan masing-masing kriteria:", style: TextStyle(color: AppTheme.textMutedColor)),
          const SizedBox(height: 24),
          
          // Criteria Weights Chart
          Container(
            height: 200,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: List.generate(criteria.length, (i) {
                  final colors = [
                    const Color(0xFF6366F1),
                    const Color(0xFF10B981),
                    const Color(0xFFF59E0B),
                    const Color(0xFFEC4899),
                    const Color(0xFF8B5CF6),
                  ];
                  return PieChartSectionData(
                    color: colors[i % colors.length],
                    value: criteriaWeights[i],
                    title: '${(criteriaWeights[i] * 100).toStringAsFixed(1)}%',
                    radius: 50,
                    titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Criteria Legend
          ...criteria.asMap().entries.map((e) {
            final i = e.key;
            final crit = e.value;
            final colors = [
              const Color(0xFF6366F1),
              const Color(0xFF10B981),
              const Color(0xFFF59E0B),
              const Color(0xFFEC4899),
              const Color(0xFF8B5CF6),
            ];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: colors[i % colors.length], borderRadius: BorderRadius.circular(4))),
                  const SizedBox(width: 12),
                  Text(crit.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(criteriaWeights[i].toStringAsFixed(4), style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),

          const SizedBox(height: 40),
          Text("Cek Konsistensi", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text("Consistency Ratio (CR) harus < 0.1 untuk dianggap konsisten.", style: TextStyle(color: AppTheme.textMutedColor, fontSize: 13)),
          const SizedBox(height: 16),
          
          _buildConsistencyCard("Kriteria Utama", criteriaCR),
          const SizedBox(height: 12),
          ...criteria.asMap().entries.map((e) {
            return _buildConsistencyCard("Kriteria: ${e.value.name}", supplierCRs[e.key]);
          }),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildConsistencyCard(String title, double cr) {
    bool isConsistent = cr < 0.1;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConsistent ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isConsistent ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            isConsistent ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: isConsistent ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text("CR: ${cr.toStringAsFixed(4)}", style: TextStyle(fontSize: 12, color: isConsistent ? Colors.green.shade700 : Colors.red.shade700)),
              ],
            ),
          ),
          Text(
            isConsistent ? "KONSISTEN" : "TIDAK KONSISTEN",
            style: TextStyle(
              fontSize: 10, 
              fontWeight: FontWeight.w900, 
              color: isConsistent ? Colors.green : Colors.red
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinnerCard(BuildContext context, Map<String, dynamic> result) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(Icons.workspace_premium_rounded, size: 140, color: Colors.white.withOpacity(0.15)),
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.stars_rounded, color: Colors.amber, size: 16),
                      SizedBox(width: 6),
                      Text("REKOMENDASI TERBAIK", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  result['supplier'].name,
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Skor Akhir: ${(result['score'] as double).toStringAsFixed(4)}",
                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _save(BuildContext context, List<Map<String, dynamic>> results) async {
    final titleCtrl = TextEditingController(text: "Evaluasi ${DateTime.now().toString().split('.')[0]}");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
          top: 32,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Simpan Hasil Evaluasi', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Judul Evaluasi", prefixIcon: Icon(Icons.edit_note_rounded))),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  List<Map<String, dynamic>> data = [];
                  for(int i=0; i<results.length; i++) {
                    data.add({
                      'supplier_id': results[i]['supplier'].id,
                      'score': results[i]['score'],
                      'ranking': i + 1
                    });
                  }
                  await ApiService.saveEvaluation(titleCtrl.text, data);
                  if (context.mounted) {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Berhasil disimpan"),
                        backgroundColor: AppTheme.secondaryColor,
                      )
                    );
                  }
                },
                child: const Text("Simpan Sekarang"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
