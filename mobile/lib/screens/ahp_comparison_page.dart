import 'package:flutter/material.dart';
import '../models/supplier.dart';
import '../models/criterion.dart';
import '../services/api_service.dart';
import '../utils/ahp_engine.dart';
import 'result_page.dart';

import '../utils/theme.dart';

class AHPComparisonPage extends StatefulWidget {
  const AHPComparisonPage({super.key});

  @override
  State<AHPComparisonPage> createState() => _AHPComparisonPageState();
}

class _AHPComparisonPageState extends State<AHPComparisonPage> {
  int _step = 0; // 0: Select Suppliers, 1: Compare Criteria, 2+: Compare Suppliers per Criterion
  List<Supplier> _allSuppliers = [];
  List<Supplier> _selectedSuppliers = [];
  List<Criterion> _criteria = [];
  bool _loading = true;

  late List<List<double>> _criteriaMatrix;
  late List<List<List<double>>> _suppliersMatrices;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final sups = await ApiService.getSuppliers();
      final crits = await ApiService.getCriteria();
      setState(() {
        _allSuppliers = sups;
        _criteria = crits;
        _loading = false;
        _criteriaMatrix = List.generate(crits.length, (i) => List.generate(crits.length, (j) => i == j ? 1.0 : 1.0));
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _startComparison() {
    if (_selectedSuppliers.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 2 supplier untuk evaluasi'),
          backgroundColor: Colors.orange,
        )
      );
      return;
    }
    setState(() {
      _step = 1;
      _suppliersMatrices = List.generate(
        _criteria.length, 
        (_) => List.generate(_selectedSuppliers.length, (i) => List.generate(_selectedSuppliers.length, (j) => i == j ? 1.0 : 1.0))
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evaluasi AHP'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(child: _buildStepContent()),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildProgressIndicator() {
    int totalSteps = _criteria.length + 2;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Row(
        children: List.generate(totalSteps, (index) {
          bool isDone = index < _step;
          bool isCurrent = index == _step;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isCurrent ? AppTheme.primaryColor : (isDone ? AppTheme.secondaryColor : Colors.grey.shade200),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    if (_step == 0) return _buildSupplierSelection();
    if (_step == 1) return _buildMatrixInput("Prioritas Kriteria", "Bandingkan kepentingan antar kriteria berikut:", _criteria.map((e) => e.name).toList(), _criteriaMatrix);
    
    if (_step > 1 && _step <= _criteria.length + 1) {
      int critIdx = _step - 2;
      return _buildMatrixInput(
        "Kriteria: ${_criteria[critIdx].name}", 
        "Ditinjau dari ${_criteria[critIdx].name}, manakah yang lebih baik?",
        _selectedSuppliers.map((e) => e.name).toList(), 
        _suppliersMatrices[critIdx]
      );
    }
    return const Center(child: Text("Selesai"));
  }

  Widget _buildSupplierSelection() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text("Pilih Supplier", style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text("Pilih minimal 2 supplier yang akan dibandingkan.", style: TextStyle(color: AppTheme.textMutedColor)),
        const SizedBox(height: 24),
        ..._allSuppliers.map((s) {
          bool isSelected = _selectedSuppliers.contains(s);
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200, width: 1.5),
            ),
            child: CheckboxListTile(
              title: Text(s.name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              subtitle: Text(s.code),
              value: isSelected,
              activeColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onChanged: (val) {
                setState(() {
                  if (val!) _selectedSuppliers.add(s);
                  else _selectedSuppliers.remove(s);
                });
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMatrixInput(String title, String subtitle, List<String> items, List<List<double>> matrix) {
    List<Widget> children = [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: AppTheme.textMutedColor)),
          ],
        ),
      ),
    ];

    for (int i = 0; i < items.length; i++) {
      for (int j = i + 1; j < items.length; j++) {
        children.add(_buildPairwiseSlider(items[i], items[j], matrix, i, j));
      }
    }

    return ListView(children: children);
  }

  Widget _buildPairwiseSlider(String nameA, String nameB, List<List<double>> matrix, int i, int j) {
    double val = matrix[i][j];
    double sliderVal = val >= 1 ? val - 1 : -(1/val - 1);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nameA, style: TextStyle(
                      fontWeight: sliderVal > 0 ? FontWeight.bold : FontWeight.normal,
                      color: sliderVal > 0 ? AppTheme.primaryColor : AppTheme.textColor,
                    )),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_getScaleText(sliderVal), style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(nameB, textAlign: TextAlign.end, style: TextStyle(
                      fontWeight: sliderVal < 0 ? FontWeight.bold : FontWeight.normal,
                      color: sliderVal < 0 ? AppTheme.primaryColor : AppTheme.textColor,
                    )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.primaryColor,
              inactiveTrackColor: Colors.grey.shade200,
              thumbColor: Colors.white,
              overlayColor: AppTheme.primaryColor.withOpacity(0.2),
              valueIndicatorColor: AppTheme.primaryColor,
            ),
            child: Slider(
              value: sliderVal,
              min: -8,
              max: 8,
              divisions: 16,
              onChanged: (v) {
                setState(() {
                  double realVal = v >= 0 ? v + 1 : 1 / (v.abs() + 1);
                  matrix[i][j] = realVal;
                  matrix[j][i] = 1 / realVal;
                });
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Lebih Penting', style: TextStyle(fontSize: 10, color: sliderVal > 0 ? AppTheme.primaryColor : Colors.grey)),
              Text('Sama Penting', style: TextStyle(fontSize: 10, color: sliderVal == 0 ? AppTheme.primaryColor : Colors.grey)),
              Text('Lebih Penting', style: TextStyle(fontSize: 10, color: sliderVal < 0 ? AppTheme.primaryColor : Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  String _getScaleText(double v) {
    if (v == 0) return "1";
    return "${(v.abs() + 1).round()}";
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          elevation: 8,
          shadowColor: AppTheme.primaryColor.withOpacity(0.3),
        ),
        onPressed: () {
          if (_step == 0) _startComparison();
          else if (_step <= _criteria.length) {
            setState(() => _step++);
          } else {
            _calculateFinal();
          }
        },
        child: Text(_step == 0 ? "Mulai Evaluasi" : (_step > _criteria.length ? "Lihat Hasil" : "Selanjutnya")),
      ),
    );
  }

  void _calculateFinal() {
    var critResult = AHPEngine.calculateWeights(_criteriaMatrix);
    List<double> critWeights = critResult['weights'];
    double critCR = critResult['cr'];

    List<List<double>> supWeightsPerCrit = [];
    List<double> supplierCRs = [];
    for (int i = 0; i < _criteria.length; i++) {
        var res = AHPEngine.calculateWeights(_suppliersMatrices[i]);
        supWeightsPerCrit.add(res['weights']);
        supplierCRs.add(res['cr']);
    }

    List<double> finalScores = AHPEngine.calculateFinalScores(critWeights, supWeightsPerCrit);
    
    Navigator.push(context, MaterialPageRoute(builder: (c) => ResultPage(
      suppliers: _selectedSuppliers,
      scores: finalScores,
      criteria: _criteria,
      criteriaWeights: critWeights,
      criteriaCR: critCR,
      supplierCRs: supplierCRs,
    )));
  }
}
