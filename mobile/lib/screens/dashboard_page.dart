import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spk_supplier_mobile/screens/supplier_list_page.dart';
import 'package:spk_supplier_mobile/screens/ahp_comparison_page.dart';
import 'package:spk_supplier_mobile/screens/history_page.dart';
import 'package:spk_supplier_mobile/screens/login_page.dart';
import 'package:spk_supplier_mobile/screens/profile_page.dart';
import 'package:spk_supplier_mobile/screens/reports_page.dart';
import 'package:spk_supplier_mobile/services/api_service.dart';
import 'package:spk_supplier_mobile/utils/theme.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _userName = 'Admin';
  dynamic _latestAnalysis;
  dynamic _winner;
  bool _loadingAnalysis = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadLatestAnalysis();
  }

  void _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Admin';
    });
  }

  void _loadLatestAnalysis() async {
    try {
      final history = await ApiService.getHistory();
      if (history.isNotEmpty) {
        final latest = history.first;
        final details = await ApiService.getSessionDetails(latest['id']);
        if (details.isNotEmpty) {
          // Sort details by ranking to find winner
          details.sort((a, b) => (a['ranking'] as int).compareTo(b['ranking'] as int));
          setState(() {
            _latestAnalysis = latest;
            _winner = details.first;
            _loadingAnalysis = false;
          });
          return;
        }
      }
      setState(() => _loadingAnalysis = false);
    } catch (e) {
      debugPrint("Error loading analysis: $e");
      setState(() => _loadingAnalysis = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            stretch: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppTheme.primaryColor,
            actions: [
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfilePage())),
                icon: const Icon(Icons.account_circle_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.primaryColor.withBlue(255).withGreen(100),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -50,
                    right: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        Image.asset('assets/images/logo.png', height: 60),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: const Text(
                            'Premium Dashboard',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Halo, 👋',
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18),
                        ),
                        Text(
                          _userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Decision Support System Supplier',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -30),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: const BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Layanan Utama',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textColor),
                        ),
                        Text(
                          'Lihat Semua',
                          style: TextStyle(fontSize: 14, color: AppTheme.primaryColor.withOpacity(0.7), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GridView.count(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 0.9,
                      children: [
                        _buildElegantCard(
                          context,
                          'Suppliers',
                          '32 Terdaftar',
                          Icons.business_rounded,
                          const Color(0xFF6366F1),
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SupplierListPage())),
                        ),
                        _buildElegantCard(
                          context,
                          'Evaluasi',
                          'Analisis AHP',
                          Icons.auto_awesome_rounded,
                          const Color(0xFF10B981),
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AHPComparisonPage())),
                        ),
                        _buildElegantCard(
                          context,
                          'Riwayat',
                          'Semua Sesi',
                          Icons.history_edu_rounded,
                          const Color(0xFFF59E0B),
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const HistoryPage())),
                        ),
                        _buildElegantCard(
                          context,
                          'Statistik',
                          'Laporan Data',
                          Icons.insights_rounded,
                          const Color(0xFFEC4899),
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ReportsPage())),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Analisis Terbaru',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textColor),
                    ),
                    const SizedBox(height: 16),
                    _buildLatestAnalysisSection(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestAnalysisSection() {
    if (_loadingAnalysis) {
      return Container(
        height: 100,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }

    if (_latestAnalysis == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: const Center(
          child: Text("Belum ada evaluasi tersimpan", style: TextStyle(color: AppTheme.textMutedColor)),
        ),
      );
    }

    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const HistoryPage())),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.workspace_premium_rounded, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_latestAnalysis['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        'Pemenang: ${_winner['supplier_name']}', 
                        style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 13)
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textMutedColor),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem(Icons.calendar_today_rounded, _latestAnalysis['created_at'].toString().split(' ')[0]),
                _buildInfoItem(Icons.trending_up_rounded, 'Skor: ${double.parse(_winner['score'].toString()).toStringAsFixed(4)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.textMutedColor),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.textMutedColor, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildElegantCard(BuildContext context, String title, String count, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppTheme.textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  count,
                  style: TextStyle(color: color.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
