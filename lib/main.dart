import 'package:flutter/material.dart';

void main() => runApp(const AlSyedApp());

class AlSyedApp extends StatelessWidget {
  const AlSyedApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AL-SYED MARKETPLACE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true),
        home: const HomePage(),
      );
}

class Seller {
  final String id, shop, phone;
  bool blocked;
  int orders, pending;
  double sales, paid;
  String tid;
  Seller(this.id, this.shop, this.phone, {this.blocked = false, this.orders = 0, this.pending = 0, this.sales = 0, this.paid = 0, this.tid = ''});
  double get fee => sales * 0.05;
  double get due => (fee - paid) < 0 ? 0 : (fee - paid);
}

class Product {
  final String sellerId, title;
  final int price;
  const Product(this.sellerId, this.title, this.price);
}

class OrderItem {
  final String id, sellerId, title, name, phone, addr;
  final int qty;
  final double total;
  bool delivered = false;
  OrderItem(this.id, this.sellerId, this.title, this.name, this.phone, this.addr, this.qty, this.total);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0, _sel = 0;
  final List<Seller> _sellers = [
    Seller('S-101', 'Lahore Tech Hub', '0300-1234567', orders: 3, pending: 2, sales: 12000, paid: 200),
    Seller('S-102', 'Al-Noor Garments', '0321-7654321', orders: 1, pending: 0, sales: 4000, paid: 200),
  ];
  final List<Product> _products = [
    const Product('S-101', 'Wireless Earbuds Pro', 4500),
    const Product('S-101', '65W Fast Charger', 2400),
    const Product('S-102', 'Cotton Kurta Suit', 3800),
  ];
  final List<OrderItem> _orders = [];
  Seller _byId(String id) => _sellers.firstWhere((s) => s.id == id);

  void _ask(String title, List<String> labels, void Function(List<String>) onOk) {
    final ctrls = labels.map((_) => TextEditingController()).toList();
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(labels.length, (i) => TextField(controller: ctrls[i], decoration: InputDecoration(labelText: labels[i]))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () { onOk(ctrls.map((e) => e.text.trim()).toList()); Navigator.pop(c); }, child: const Text('OK')),
        ],
      ),
    );
  }

  Widget _ledger(Seller s) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${s.shop} (${s.id}) - ${s.blocked ? "BLOCKED" : "ACTIVE"}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Orders: ${s.orders} | Pending: ${s.pending} | Sales: Rs. ${s.sales.toStringAsFixed(0)}'),
            Text('5% Hissa: Rs. ${s.fee.toStringAsFixed(0)} | Diya: Rs. ${s.paid.toStringAsFixed(0)} | Baqi: Rs. ${s.due.toStringAsFixed(0)}'),
            if (s.tid.isNotEmpty) Text('TID: ${s.tid}'),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _sellers[_sel];
    final items = _products.where((p) => !_byId(p.sellerId).blocked).toList();
    final sOrders = _orders.where((o) => o.sellerId == s.id).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('AL-SYED MARKETPLACE')),
      body: IndexedStack(index: _tab, children: [
        ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final p = items[i];
            return Card(
              child: ListTile(
                title: Text(p.title),
                subtitle: Text('${_byId(p.sellerId).shop} - Rs. ${p.price}'),
                trailing: FilledButton(
                  onPressed: () => _ask('Order ${p.title}', ['Naam', 'Phone', 'Shehar/Pata', 'Qty'], (v) {
                    final q = int.tryParse(v[3]) ?? 1;
                    if (v[0].isEmpty || v[1].isEmpty || q < 1) return;
                    setState(() => _orders.insert(0, OrderItem('ORD-${1001 + _orders.length}', p.sellerId, p.title, v[0], v[1], v[2], q, (p.price * q).toDouble())));
                  }),
                  child: const Text('Order'),
                ),
              ),
            );
          },
        ),
        ListView(padding: const EdgeInsets.all(12), children: [
          Row(children: [
            Expanded(child: DropdownButton<int>(isExpanded: true, value: _sel, items: List.generate(_sellers.length, (i) => DropdownMenuItem<int>(value: i, child: Text(_sellers[i].shop))), onChanged: (v) { if (v != null) setState(() => _sel = v); })),
            IconButton(icon: const Icon(Icons.person_add), onPressed: () => _ask('Naya Seller', ['Shop naam', 'Phone'], (v) { if (v[0].isNotEmpty) setState(() { _sellers.add(Seller('S-${101 + _sellers.length}', v[0], v[1])); _sel = _sellers.length - 1; }); })),
          ]),
          if (s.blocked) const Card(color: Colors.red, child: Padding(padding: EdgeInsets.all(10), child: Text('Account BLOCK hai. Pending payment clear karwayein.'))),
          if (!s.blocked && s.pending >= 2 && s.due > 0) Card(color: Colors.orange, child: ListTile(title: Text('Warning: ${s.pending} orders (Rs. ${s.due.toStringAsFixed(0)}) pending hain.'), trailing: TextButton(onPressed: () => _ask('JazzCash/EasyPaisa TID', ['TID'], (v) { if (v[0].isNotEmpty) setState(() => s.tid = v[0]); }), child: const Text('TID')))),
          _ledger(s),
          FilledButton(onPressed: s.blocked ? null : () => _ask('Naya Product', ['Product naam', 'Qeemat Rs.'], (v) { final pr = int.tryParse(v[1]) ?? 0; if (v[0].isNotEmpty && pr > 0) setState(() => _products.insert(0, Product(s.id, v[0], pr))); }), child: const Text('Naya Product Add Karein')),
          ...sOrders.map((o) => Card(child: ListTile(title: Text('${o.title} x${o.qty} (${o.id})'), subtitle: Text('${o.name} | ${o.phone} | ${o.addr}'), trailing: o.delivered ? const Text('DONE') : FilledButton(onPressed: () { if (!s.blocked) setState(() { o.delivered = true; s.orders++; s.pending++; s.sales += o.total; }); }, child: const Text('Deliver'))))),
        ]),
        ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _sellers.length,
          itemBuilder: (_, i) {
            final x = _sellers[i];
            return Column(children: [
              _ledger(x),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => _ask('Payment Wasool', ['Raqam Rs.'], (v) { final a = double.tryParse(v[0]) ?? 0; if (a > 0) setState(() { x.paid = (x.paid + a).clamp(0, x.fee); if (x.due <= 0) { x.pending = 0; x.tid = ''; } else if (x.pending > 0) { x.pending--; } }); }), child: const Text('Clear'))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(onPressed: () => setState(() => x.blocked = !x.blocked), child: Text(x.blocked ? 'Unblock' : 'Block'))),
              ]),
            ]);
          },
        ),
      ]),
      bottomNavigationBar: NavigationBar(selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.shopping_bag), label: 'Shop'),
        NavigationDestination(icon: Icon(Icons.storefront), label: 'Seller'),
        NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
      ]),
    );
  }
}
