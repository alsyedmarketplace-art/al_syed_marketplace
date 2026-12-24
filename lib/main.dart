import 'package:flutter/material.dart';

void main() {
  runApp(const AlSyedMarketplaceApp());
}

class AlSyedMarketplaceApp extends StatelessWidget {
  const AlSyedMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AL-SYED MARKETPLACE',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
        cardColor: const Color(0xFF151F32),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          surface: Color(0xFF151F32),
        ),
        useMaterial3: true,
      ),
      home: const MarketplaceHome(),
    );
  }
}

class SellerAccount {
  final String id;
  final String shopName;
  final String phone;
  bool isBlocked;
  int totalOrders;
  int pendingCommissionOrders;
  double totalSales;
  double paidCommission;

  SellerAccount({
    required this.id,
    required this.shopName,
    required this.phone,
    this.isBlocked = false,
    this.totalOrders = 0,
    this.pendingCommissionOrders = 0,
    this.totalSales = 0,
    this.paidCommission = 0,
  });

  double get totalCommission => totalSales * 0.05;

  double get remainingCommission {
    final due = totalCommission - paidCommission;
    return due < 0 ? 0 : due;
  }

  bool get needsWarning =>
      pendingCommissionOrders >= 2 && remainingCommission > 0;
}

class MarketplaceHome extends StatefulWidget {
  const MarketplaceHome({super.key});

  @override
  State<MarketplaceHome> createState() => _MarketplaceHomeState();
}

class _MarketplaceHomeState extends State<MarketplaceHome> {
  int _tab = 0;
  int _selectedSellerIndex = 0;

  final List<SellerAccount> _sellers = [
    SellerAccount(
      id: 'S-101',
      shopName: 'Lahore Tech Hub',
      phone: '0300-1234567',
      totalOrders: 3,
      pendingCommissionOrders: 2,
      totalSales: 12000,
      paidCommission: 200,
    ),
    SellerAccount(
      id: 'S-102',
      shopName: 'Al-Noor Garments',
      phone: '0321-7654321',
      totalOrders: 1,
      pendingCommissionOrders: 0,
      totalSales: 4000,
      paidCommission: 200,
    ),
  ];

  void _recordSellerOrder(SellerAccount seller, double orderAmount) {
    if (seller.isBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account block hai. Pehle pending payment clear karein.'),
        ),
      );
      return;
    }
    setState(() {
      seller.totalOrders += 1;
      seller.pendingCommissionOrders += 1;
      seller.totalSales += orderAmount;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order deliver hua! Aapka 5% hissa: Rs. ${(orderAmount * 0.05).toStringAsFixed(0)}',
        ),
      ),
    );
  }

  void _markCommissionPaid(SellerAccount seller, double amount) {
    setState(() {
      seller.paidCommission += amount;
      if (seller.paidCommission > seller.totalCommission) {
        seller.paidCommission = seller.totalCommission;
      }
      if (seller.remainingCommission <= 0) {
        seller.pendingCommissionOrders = 0;
      } else if (seller.pendingCommissionOrders > 0) {
        seller.pendingCommissionOrders -= 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeSeller = _sellers[_selectedSellerIndex];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        title: const Text(
          'AL-SYED MARKETPLACE',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: _tab == 0
          ? _SellerPanel(
              sellers: _sellers,
              selectedIndex: _selectedSellerIndex,
              onSelectSeller: (i) => setState(() => _selectedSellerIndex = i),
              onCreateSeller: (shop, phone) {
                setState(() {
                  _sellers.add(
                    SellerAccount(
                      id: 'S-${101 + _sellers.length}',
                      shopName: shop,
                      phone: phone,
                    ),
                  );
                  _selectedSellerIndex = _sellers.length - 1;
                });
              },
              onDeliverOrder: (amount) =>
                  _recordSellerOrder(activeSeller, amount),
            )
          : _AdminPanel(
              sellers: _sellers,
              onAddPayment: _markCommissionPaid,
              onToggleBlock: (seller) {
                setState(() => seller.isBlocked = !seller.isBlocked);
              },
            ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151F32),
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront),
            label: 'Seller Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin Hisab',
          ),
        ],
      ),
    );
  }
}

class _SellerPanel extends StatelessWidget {
  final List<SellerAccount> sellers;
  final int selectedIndex;
  final ValueChanged<int> onSelectSeller;
  final void Function(String shop, String phone) onCreateSeller;
  final ValueChanged<double> onDeliverOrder;

  const _SellerPanel({
    required this.sellers,
    required this.selectedIndex,
    required this.onSelectSeller,
    required this.onCreateSeller,
    required this.onDeliverOrder,
  });

  void _openNewSellerDialog(BuildContext context) {
    final shopCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Naya Seller Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: shopCtrl,
              decoration: const InputDecoration(labelText: 'Shop ka naam'),
            ),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'WhatsApp / Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (shopCtrl.text.trim().isNotEmpty) {
                onCreateSeller(shopCtrl.text.trim(), phoneCtrl.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Banayein'),
          ),
        ],
      ),
    );
  }

  void _openOrderDialog(BuildContext context) {
    final amountCtrl = TextEditingController(text: '2000');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Order Deliver Karein (5% Commission)'),
        content: TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Order ki qeemat (Rs.)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
              if (amt > 0) {
                onDeliverOrder(amt);
                Navigator.pop(context);
              }
            },
            child: const Text('Complete Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seller = sellers[selectedIndex];
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: selectedIndex,
                decoration: const InputDecoration(
                  labelText: 'Active Seller Account',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                  sellers.length,
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text(sellers[i].shopName),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) onSelectSeller(v);
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () => _openNewSellerDialog(context),
              icon: const Icon(Icons.person_add),
              tooltip: 'Naya Seller',
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (seller.isBlocked)
          const Card(
            color: Color(0xFF7F1D1D),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Aap ka seller account BLOCK kar diya gaya hai. Pending 5% payment clear kar ke Admin se unblock karwayein.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          )
        else if (seller.needsWarning)
          Card(
            color: const Color(0xFF78350F),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Warning: Aap ke ${seller.pendingCommissionOrders} orders ki payment (Rs. ${seller.remainingCommission.toStringAsFixed(0)}) pending hai. Baraye meharbani usay clear karein warna account block ho sakta hai.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        const SizedBox(height: 10),_LedgerCard(seller: seller),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed:
                seller.isBlocked ? null : () => _openOrderDialog(context),
            icon: const Icon(Icons.local_shipping),
            label: const Text('Naya Order Receive & Deliver Karein'),
          ),
        ),
      ],
    );
  }
}

class _AdminPanel extends StatelessWidget {
  final List<SellerAccount> sellers;
  final void Function(SellerAccount seller, double amount) onAddPayment;
  final ValueChanged<SellerAccount> onToggleBlock;

  const _AdminPanel({
    required this.sellers,
    required this.onAddPayment,
    required this.onToggleBlock,
  });

  void _openPayDialog(BuildContext context, SellerAccount seller) {
    final payCtrl = TextEditingController(
      text: seller.remainingCommission.toStringAsFixed(0),
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${seller.shopName} - Payment Wasool'),
        content: TextField(
          controller: payCtrl,
          keyboardType: TextInputType.number,
          decoration:
              const InputDecoration(labelText: 'Wasool shuda raqam (Rs.)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(payCtrl.text.trim()) ?? 0;
              if (amt > 0) {
                onAddPayment(seller, amt);
                Navigator.pop(context);
              }
            },
            child: const Text('Save Payment'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: sellers.length,
      itemBuilder: (context, i) {
        final s = sellers[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              _LedgerCard(seller: s),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _openPayDialog(context, s),
                      child: const Text('Payment Clear Karein'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: s.isBlocked
                            ? const Color(0xFF15803D)
                            : const Color(0xFFB91C1C),
                      ),
                      onPressed: () => onToggleBlock(s),
                      child: Text(
                        s.isBlocked ? 'Unblock Seller' : 'Block Seller',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LedgerCard extends StatelessWidget {
  final SellerAccount seller;
  const _LedgerCard({required this.seller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${seller.shopName} (${seller.id})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(seller.isBlocked ? 'BLOCKED' : 'ACTIVE'),
                  backgroundColor: seller.isBlocked
                      ? const Color(0xFF991B1B)
                      : const Color(0xFF166534),
                ),
              ],
            ),
            Text('Phone: ${seller.phone}'),
            const Divider(),
            Text(
              'Total Orders: ${seller.totalOrders} (Pending: ${seller.pendingCommissionOrders})',
            ),
            Text(
              'Total Sales Payment: Rs. ${seller.totalSales.toStringAsFixed(0)}',
            ),
            Text(
              'Aapka 5% Hissa: Rs. ${seller.totalCommission.toStringAsFixed(0)}',
            ),
            Text(
              'Seller Ne Diya: Rs. ${seller.paidCommission.toStringAsFixed(0)}',
            ),
            Text(
              'Baqi Pending: Rs. ${seller.remainingCommission.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFFBBF24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
