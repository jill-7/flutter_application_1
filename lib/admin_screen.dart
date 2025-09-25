// lib/admin_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedIndex = 0;
  final TextEditingController _messageController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _allFarmers = [
    {
      'name': 'John Kamau',
      'email': 'john@farm.com',
      'items': 15,
      'lowStock': 3,
      'phone': '+254712345678',
      'lastLogin': '2025-09-24',
    },
    {
      'name': 'Mary Wanjiku',
      'email': 'mary@farm.com',
      'items': 8,
      'lowStock': 1,
      'phone': '+254723456789',
      'lastLogin': '2025-09-28',
    },
    {
      'name': 'Peter Omondi',
      'email': 'peter@farm.com',
      'items': 22,
      'lowStock': 5,
      'phone': '+254734567890',
      'lastLogin': '2025-09-25',
    },
    {
      'name': 'Grace Achieng',
      'email': 'grace@farm.com',
      'items': 12,
      'lowStock': 2,
      'phone': '+254745678901',
      'lastLogin': '2025-09-26',
    },
  ];

  final List<Map<String, dynamic>> _systemStats = [
    {
      'title': 'Total Farmers',
      'value': '47',
      'icon': Icons.people,
      'color': Colors.blue,
    },
    {
      'title': 'Active Today',
      'value': '12',
      'icon': Icons.online_prediction,
      'color': Colors.green,
    },
    {
      'title': 'Total Items',
      'value': '384',
      'icon': Icons.inventory,
      'color': Colors.orange,
    },
    {
      'title': 'Low Stock Alerts',
      'value': '23',
      'icon': Icons.warning,
      'color': Colors.red,
    },
  ];

  final List<Map<String, dynamic>> _restockNotifications = [
    {
      'farmer': 'John Kamau',
      'item': 'Maize Seeds',
      'currentQty': '2 kg',
      'minQty': '10 kg',
      'priority': 'HIGH',
    },
    {
      'farmer': 'Peter Omondi',
      'item': 'Fertilizer',
      'currentQty': '1 bag',
      'minQty': '5 bags',
      'priority': 'CRITICAL',
    },
    {
      'farmer': 'Mary Wanjiku',
      'item': 'Animal Feed',
      'currentQty': '3 kg',
      'minQty': '15 kg',
      'priority': 'MEDIUM',
    },
  ];

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _sendNotification(String farmerName, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📧 Notification sent to $farmerName: $message'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
    _messageController.clear();
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📊 Data exported successfully!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  // REAL search filter
  List<Map<String, dynamic>> get _filteredFarmers {
    if (_searchQuery.isEmpty) return _allFarmers;
    return _allFarmers
        .where(
          (farmer) =>
              farmer['name'].toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              farmer['email'].toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.orange[700],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportData,
            tooltip: 'Export Data',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? _buildDashboard()
          : _selectedIndex == 1
          ? _buildFarmersList()
          : _buildRestockAlerts(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Farmers'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: _systemStats.length,
            itemBuilder: (context, index) {
              final stat = _systemStats[index];
              return Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(stat['icon'], size: 40, color: stat['color']),
                      const SizedBox(height: 8),
                      Text(
                        stat['value'],
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: stat['color'],
                        ),
                      ),
                      Text(
                        stat['title'],
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 30),
          Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),

          ..._allFarmers
              .take(3)
              .map(
                (farmer) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange[100],
                      child: Text(
                        farmer['name'][0],
                        style: TextStyle(color: Colors.orange[800]),
                      ),
                    ),
                    title: Text(farmer['name']),
                    subtitle: Text(
                      '${farmer['items']} items • ${farmer['lowStock']} low stock',
                    ),
                    trailing: Text(
                      farmer['lastLogin'],
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildFarmersList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search farmers...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {},
                tooltip: 'Filters',
              ),
            ],
          ),
        ),

        if (_filteredFarmers.isEmpty && _searchQuery.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No farmers found for "$_searchQuery"',
              style: TextStyle(color: Colors.grey[600]),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: _filteredFarmers.length,
              itemBuilder: (context, index) {
                final farmer = _filteredFarmers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: Text(
                        farmer['name'][0],
                        style: TextStyle(color: Colors.green[800]),
                      ),
                    ),
                    title: Text(
                      farmer['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${farmer['email']} • ${farmer['phone']}'),
                        Text(
                          'Items: ${farmer['items']} • Low Stock: ${farmer['lowStock']}',
                        ),
                        Text(
                          'Last login: ${farmer['lastLogin']}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: Text('View Details'),
                        ),
                        const PopupMenuItem(
                          value: 'message',
                          child: Text('Send Message'),
                        ),
                        const PopupMenuItem(
                          value: 'call',
                          child: Text('Call Farmer'),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'message') {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Message ${farmer['name']}'),
                              content: TextField(
                                controller: _messageController,
                                decoration: const InputDecoration(
                                  hintText: 'Type your message...',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    _sendNotification(
                                      farmer['name'],
                                      _messageController.text,
                                    );
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Send'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildRestockAlerts() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.red[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[700], size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Restock Alerts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                        Text(
                          '${_restockNotifications.length} farmers need immediate attention',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _restockNotifications.length,
            itemBuilder: (context, index) {
              final alert = _restockNotifications[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: alert['priority'] == 'CRITICAL'
                          ? Colors.red[100]
                          : alert['priority'] == 'HIGH'
                          ? Colors.orange[100]
                          : Colors.yellow[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inventory,
                      color: alert['priority'] == 'CRITICAL'
                          ? Colors.red
                          : alert['priority'] == 'HIGH'
                          ? Colors.orange
                          : Colors.yellow[700],
                    ),
                  ),
                  title: Text(
                    alert['item'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Farmer: ${alert['farmer']}'),
                      Text(
                        'Current: ${alert['currentQty']} • Minimum: ${alert['minQty']}',
                      ),
                      Chip(
                        label: Text(
                          alert['priority'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: alert['priority'] == 'CRITICAL'
                            ? Colors.red
                            : alert['priority'] == 'HIGH'
                            ? Colors.orange
                            : Colors.yellow[700],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.notification_add,
                      color: Colors.blue,
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Notify ${alert['farmer']}'),
                          content: const Text(
                            'Send restock reminder via SMS/Email?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                _sendNotification(
                                  alert['farmer'],
                                  'Please restock ${alert['item']}. Current: ${alert['currentQty']}',
                                );
                                Navigator.pop(context);
                              },
                              child: const Text('Send Reminder'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
