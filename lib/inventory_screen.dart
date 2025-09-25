// lib/inventory_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'database_helper.dart';
import 'add_item_screen.dart';
import 'login_screen.dart';
import 'reports_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Map<String, dynamic>> _inventoryItems = [];
  bool _isLoading = true;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
    _checkConnectivity();
  }

  _loadItems() async {
    final items = await DatabaseHelper().getAllItems();
    setState(() {
      _inventoryItems = items;
      _isLoading = false;
    });
  }

  _deleteItem(int id) async {
    await DatabaseHelper().deleteItem(id);
    _loadItems();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  _checkConnectivity() async {
    setState(() {
      _isOnline = true;
    });
  }

  // SMART QUANTITY PARSER: Extracts numbers from text like "20 bags" → 20
  int _parseQuantity(String quantityText) {
    if (quantityText.isEmpty) return 0;

    final regex = RegExp(r'(\d+)');
    final match = regex.firstMatch(quantityText);

    if (match != null) {
      return int.tryParse(match.group(1)!) ?? 0;
    }
    return int.tryParse(quantityText) ?? 0;
  }

  Color _getStockColor(String quantityText, String minQuantityText) {
    final quantity = _parseQuantity(quantityText);
    final minQuantity = _parseQuantity(minQuantityText);
    if (quantity <= minQuantity ~/ 2) return Colors.red;
    if (quantity <= minQuantity) return Colors.orange;
    return Colors.green;
  }

  String _getStockStatus(String quantityText, String minQuantityText) {
    final quantity = _parseQuantity(quantityText);
    final minQuantity = _parseQuantity(minQuantityText);
    if (quantity <= minQuantity ~/ 2) return 'CRITICAL - Order Now!';
    if (quantity <= minQuantity) return 'LOW - Restock Soon';
    return 'In Stock';
  }

  IconData _getStatusIcon(String quantityText, String minQuantityText) {
    final quantity = _parseQuantity(quantityText);
    final minQuantity = _parseQuantity(minQuantityText);
    if (quantity <= minQuantity ~/ 2) return Icons.error;
    if (quantity <= minQuantity) return Icons.warning;
    return Icons.check_circle;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: Row(
          children: [
            const Text('My Farm Inventory'),
            const SizedBox(width: 8),
            Icon(
              _isOnline ? Icons.wifi : Icons.wifi_off,
              size: 16,
              color: _isOnline ? Colors.green[200] : Colors.orange[200],
            ),
          ],
        ),
        backgroundColor: Colors.green[700],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportsScreen()),
              );
            },
            tooltip: 'View Reports',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _inventoryItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory, size: 80, color: Colors.green[300]),
                  const SizedBox(height: 20),
                  const Text(
                    'No items in inventory\nTap the + button to add some!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem(
                        Icons.inventory,
                        'Total Items',
                        _inventoryItems.length.toString(),
                      ),
                      _buildSummaryItem(
                        Icons.warning,
                        'Low Stock',
                        _inventoryItems
                            .where((item) {
                              final qtyText =
                                  item['quantity']?.toString() ?? '0';
                              final minQtyText =
                                  item['min_quantity']?.toString() ?? '5';
                              final qty = _parseQuantity(qtyText);
                              final minQty = _parseQuantity(minQtyText);
                              return qty <= minQty;
                            })
                            .length
                            .toString(),
                        color: Colors.orange,
                      ),
                      _buildSummaryItem(
                        Icons.error,
                        'Critical',
                        _inventoryItems
                            .where((item) {
                              final qtyText =
                                  item['quantity']?.toString() ?? '0';
                              final minQtyText =
                                  item['min_quantity']?.toString() ?? '5';
                              final qty = _parseQuantity(qtyText);
                              final minQty = _parseQuantity(minQtyText);
                              return qty <= minQty ~/ 2;
                            })
                            .length
                            .toString(),
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: _inventoryItems.length,
                    itemBuilder: (context, index) {
                      final item = _inventoryItems[index];
                      final quantityText = item['quantity']?.toString() ?? '0';
                      final minQuantityText =
                          item['min_quantity']?.toString() ?? '5';
                      final statusColor = _getStockColor(
                        quantityText,
                        minQuantityText,
                      );
                      final statusMessage = _getStockStatus(
                        quantityText,
                        minQuantityText,
                      );
                      final statusIcon = _getStatusIcon(
                        quantityText,
                        minQuantityText,
                      );

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: statusColor.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(statusIcon, color: statusColor),
                            ),
                            title: Text(
                              item['name'] ?? 'Unknown Item',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[900],
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item['category']} • Qty: ${item['quantity']}',
                                ),
                                Text(
                                  statusMessage,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteItem(item['id']),
                              tooltip: 'Delete Item',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(builder: (context) => const AddItemScreen()),
              )
              .then((_) => _loadItems());
        },
        backgroundColor: Colors.green[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSummaryItem(
    IconData icon,
    String label,
    String value, {
    Color? color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color ?? Colors.green[700], size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.green[700],
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
