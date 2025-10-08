import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> _summary = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final summary = await dataProvider.getSummary();
      setState(() {
        _summary = summary.isNotEmpty ? summary.first : {};
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load summary: $e')),
        );
      }
    }
  }

  void _clearData(String period) async {
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      await dataProvider.clearData(period);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data cleared for $period')),
      );
      _loadSummary();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clear data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _clearData,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'day', child: Text('Clear Today')),
              const PopupMenuItem(value: 'week', child: Text('Clear This Week')),
              const PopupMenuItem(value: 'month', child: Text('Clear This Month')),
            ],
            icon: const Icon(Icons.clear),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Text('Total Sales'),
                                const SizedBox(height: 8),
                                Text(
                                  '₹${_summary['totalSales'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Text('Creditor Balance'),
                                const SizedBox(height: 8),
                                Text(
                                  '₹${_summary['creditorBalance'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Menu Item Sales Table
                  const Text(
                    'Today\'s Menu Item Sales',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Item')),
                        DataColumn(label: Text('Sales Count')),
                      ],
                      rows: (_summary['itemSales'] as List<dynamic>? ?? [])
                          .map<DataRow>((item) => DataRow(
                                cells: [
                                  DataCell(Text(item['name'] ?? '')),
                                  DataCell(Text(item['count']?.toString() ?? '0')),
                                ],
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sales Chart
                  const Text(
                    'Sales Chart',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 300,
                        child: BarChart(
                          BarChartData(
                            barGroups: (_summary['itemSales'] as List<dynamic>? ?? [])
                                .asMap()
                                .entries
                                .map((entry) => BarChartGroupData(
                                      x: entry.key,
                                      barRods: [
                                        BarChartRodData(
                                          toY: (entry.value['count'] as num?)?.toDouble() ?? 0,
                                          color: Colors.orange,
                                        ),
                                      ],
                                    ))
                                .toList(),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final items = _summary['itemSales'] as List<dynamic>? ?? [];
                                    if (value.toInt() < items.length) {
                                      return Text(
                                        items[value.toInt()]['name']?.toString() ?? '',
                                        style: const TextStyle(fontSize: 10),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}