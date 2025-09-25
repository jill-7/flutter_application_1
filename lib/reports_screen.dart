// lib/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Map<String, dynamic>> _inventoryItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  _loadItems() async {
    final items = await DatabaseHelper().getAllItems();
    setState(() {
      _inventoryItems = items;
      _isLoading = false;
    });
  }

  int _parseQuantity(String quantityText) {
    if (quantityText.isEmpty) return 0;
    final regex = RegExp(r'(\d+)');
    final match = regex.firstMatch(quantityText);
    if (match != null) {
      return int.tryParse(match.group(1)!) ?? 0;
    }
    return int.tryParse(quantityText) ?? 0;
  }

  int get totalItems => _inventoryItems.length;

  Map<String, int> get itemsByCategory {
    Map<String, int> categories = {};
    for (var item in _inventoryItems) {
      String category = item['category'] ?? 'Other';
      categories[category] = (categories[category] ?? 0) + 1; // FIXED THIS LINE
    }
    return categories;
  }

  List<Map<String, dynamic>> get lowStockItems {
    return _inventoryItems.where((item) {
      final qtyText = item['quantity']?.toString() ?? '0';
      final minQtyText = item['min_quantity']?.toString() ?? '5';
      final qty = _parseQuantity(qtyText);
      final minQty = _parseQuantity(minQtyText);
      return qty <= minQty;
    }).toList();
  }

  _copyReportToClipboard() async {
    String report = '🏠 FARM INVENTORY REPORT\n';
    report += 'Generated on: ${DateTime.now().toString().split(' ')[0]}\n';
    report += '=' * 40 + '\n';
    report += 'Total Items: $totalItems\n';
    report += 'Low Stock Items: ${lowStockItems.length}\n';
    report += 'Categories: ${itemsByCategory.length}\n\n';

    report += '📊 CATEGORY BREAKDOWN:\n';
    report += '-' * 25 + '\n';
    itemsByCategory.forEach((category, count) {
      report += '• $category: $count items\n';
    });

    report += '\n🚨 LOW STOCK ALERTS:\n';
    report += '-' * 25 + '\n';
    if (lowStockItems.isEmpty) {
      report += '✅ No low stock items! Excellent!\n';
    } else {
      for (var item in lowStockItems) {
        final qtyText = item['quantity']?.toString() ?? '0';
        final minQtyText = item['min_quantity']?.toString() ?? '5';
        final qty = _parseQuantity(qtyText);
        final minQty = _parseQuantity(minQtyText);
        final status = qty <= minQty ~/ 2 ? 'CRITICAL' : 'LOW';
        report += '• ${item['name']} (${item['quantity']} left) - $status\n';
      }
    }

    report += '\n💡 RECOMMENDATIONS:\n';
    report += '-' * 25 + '\n';
    if (lowStockItems.isNotEmpty) {
      report += '• Restock ${lowStockItems.length} items immediately\n';
    }
    report += '• Review inventory weekly\n';
    report += '• Plan purchases based on usage\n';

    await Clipboard.setData(ClipboardData(text: report));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '📋 Report copied to clipboard! Paste in WhatsApp/Email.',
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text(
          'Inventory Reports',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green[700],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_copy),
            onPressed: _copyReportToClipboard,
            tooltip: 'Copy Report',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildSummaryCard(
                        'Total Items',
                        totalItems.toString(),
                        Icons.inventory,
                        Colors.blue,
                      ),
                      const SizedBox(width: 16),
                      _buildSummaryCard(
                        'Categories',
                        itemsByCategory.length.toString(),
                        Icons.category,
                        Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildSummaryCard(
                        'Low Stock',
                        lowStockItems.length.toString(),
                        Icons.warning,
                        Colors.red,
                      ),
                      const SizedBox(width: 16),
                      _buildSummaryCard(
                        'In Stock',
                        (totalItems - lowStockItems.length).toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Category Breakdown',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[900],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: itemsByCategory.entries.map((entry) {
                        return ListTile(
                          leading: Icon(Icons.folder, color: Colors.green[700]),
                          title: Text(entry.key),
                          trailing: Text(
                            '${entry.value} items',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Low Stock Alerts',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[900],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: lowStockItems.isEmpty
                        ? const Text(
                            'No low stock items! 🎉',
                            style: TextStyle(color: Colors.green),
                          )
                        : Column(
                            children: lowStockItems.map((item) {
                              final qtyText =
                                  item['quantity']?.toString() ?? '0';
                              final minQtyText =
                                  item['min_quantity']?.toString() ?? '5';
                              final qty = _parseQuantity(qtyText);
                              final minQty = _parseQuantity(minQtyText);
                              final status = qty <= minQty ~/ 2
                                  ? 'CRITICAL'
                                  : 'LOW';

                              return ListTile(
                                leading: Icon(
                                  status == 'CRITICAL'
                                      ? Icons.error
                                      : Icons.warning,
                                  color: status == 'CRITICAL'
                                      ? Colors.red
                                      : Colors.orange,
                                ),
                                title: Text(item['name'] ?? 'Unknown'),
                                subtitle: Text(
                                  'Current: ${item['quantity']} • Min: ${item['min_quantity']}',
                                ),
                                trailing: Text(
                                  status,
                                  style: TextStyle(
                                    color: status == 'CRITICAL'
                                        ? Colors.red
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
