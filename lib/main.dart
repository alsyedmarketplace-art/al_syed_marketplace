import 'package:flutter/material.dart';

void main() => runApp(const AlSyedApp());

class AlSyedApp extends StatelessWidget {
  const AlSyedApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AL-SYED MARKETPLACE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B1120),
          cardColor: const Color(0xFF151F32),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF2563EB),
            onPrimary: Colors.white,
            surface: Color(0xFF151F32),
          ),
          useMaterial3: true,
        ),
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
  final IconData icon;
  const Product(this.sellerId, this.title, this.price, this.icon);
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
  String _q = '';
  final List<Seller> _sellers = [
    Seller('S-101', 'Lahore Tech Hub', '0300-1234567', orders: 5, pending: 4, sales: 14020, paid: 200),
    Seller('S-102', 'Al-Noor Garments', '0321-7654321', orders: 1, pending: 0, sales: 4000, paid: 200),
  ];
  final List<Product> _products = [
    const Product('S-101', 'Pro Wireless Headphones', 4500, Icons.headphones),
    const Product('S-101', '65W Fast Charger', 2400, Icons.bolt),
    const Product('S-102', 'Classic Leather Bag', 3800, Icons.work_outline),
    const Product('S-101', 'Smart Watch Ultra', 6900, Icons.watch),
  ];
  final List<OrderItem> _orders = [];
  Seller _byId(String id) => _sellers.firstWhere((s) => s.id == id);

  void _ask(String title, List<String> labels, void Function(List<String>) onOk) {
    final cs = labels.map((_) => TextEditingController()).toList();
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF151F32),
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(labels.length, (i) => TextField(controller: cs.elementAt(i), decoration: InputDecoration(labelText: labels.elementAt(i)))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () { onOk(cs.map((e) => e.text.trim()).toList()); Navigator.pop(c); }, child: const Text('Save')),
        ],
      ),
    );
  }

  Widget _ledger(Seller s) => Card(
        color: const Color(0xFF151F32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text('${s.shop} (${s.id})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
              Chip(label: Text(s.blocked ? 'BLOCKED' : 'ACTIVE', style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: s.blocked ? const Color(0xFF991B1B) : const Color(0xFF166534)),
            ]),
            Text('Phone: ${s.phone}'),
            const Divider(),
            Text('Total Orders: ${s.orders} (Pending: ${s.pending})'),
            Text('Total Sales Payment: Rs. ${s.sales.toStringAsFixed(0)}'),
            Text('Aapka 5% Hissa: Rs. ${s.fee.toStringAsFixed(0)}'),
            Text('Seller Ne Diya: Rs. ${s.paid.toStringAsFixed(0)}'),
            Text('Baqi Pending: Rs. ${s.due.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFBBF24))),
            if (s.tid.isNotEmpty) Text('Latest TID: ${s.tid}', style: const TextStyle(color: Color(0xFF60A5FA))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _sellers.elementAt(_sel);
    final items = _products.where((p) => !_byId(p.sellerId).blocked && p.title.toLowerCase().contains(_q)).toList();
    final sOrders = _orders.where((o) => o.sellerId == s.id).toList();
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0B1120), title: const Text('AL-SYED MARKETPLACE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      body: IndexedStack(index: _tab, children: [
        ListView(padding: const EdgeInsets.all(12), children: [
          TextField(
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            decoration: InputDecoration(hintText: 'Search products, shops, categories...', prefixIcon: const Icon(Icons.search, color: Colors.white54), filled: true, fillColor: const Color(0xFF151F32), contentPadding: EdgeInsets.zero, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF1E293B)]), borderRadius: BorderRadius.circular(14)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Grand Marketplace Sale - Up to 35% Off', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Direct seller delivery • Cash on Delivery', style: TextStyle(fontSize: 12, color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 14),
          const Text('Followed Shops', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: _sellers.map((sh) => Padding(padding: const EdgeInsets.only(right: 14), child: Column(children: [CircleAvatar(radius: 22, backgroundColor: const Color(0xFF151F32), child: Text(sh.shop.substring(0, 1), style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold))), const SizedBox(height: 4), Text(sh.shop.split(' ').first, style: const TextStyle(fontSize: 11, color: Colors.white70))]))).toList()),
          const SizedBox(height: 14),
          const Text('Flash Deals', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.72),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final p = items.elementAt(i);
              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF151F32), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Container(width: double.infinity, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: Icon(p.icon, size: 46, color: const Color(0xFF0F172A)))),
                  const SizedBox(height: 6),
                  Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('Rs. ${p.price}', style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  SizedBox(width: double.infinity, height: 32, child: FilledButton(onPressed: () => _ask('Order ${p.title}', ['Naam', 'Phone', 'Shehar / Pata', 'Qty'], (v) { final q = int.tryParse(v.elementAt(3)) ?? 1; if (v.elementAt(0).isNotEmpty && v.elementAt(1).isNotEmpty && q > 0) setState(() => _orders.insert(0, OrderItem('ORD-${1001 + _orders.length}', p.sellerId, p.title, v.elementAt(0), v.elementAt(1), v.elementAt(2), q, (p.price * q).toDouble()))); }), child: const Text('Order'))),
                ]),
              );
            },
          ),
        ]),
        ListView(padding: const EdgeInsets.all(14), children: [
          Row(children: [
            Expanded(child: DropdownButtonFormField<int>(initialValue: _sel, decoration: const InputDecoration(labelText: 'Active Seller Account', border: OutlineInputBorder()), items: List.generate(_sellers.length, (i) => DropdownMenuItem<int>(value: i, child: Text(_sellers.elementAt(i).shop))), onChanged: (v) { if (v != null) setState(() => _sel = v); })),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: () => _ask('Naya Seller', ['Shop naam', 'Phone'], (v) { if (v.elementAt(0).isNotEmpty) setState(() { _sellers.add(Seller('S-${101 + _sellers.length}', v.elementAt(0), v.elementAt(1))); _sel = _sellers.length - 1; }); }), icon: const Icon(Icons.person_add)),
          ]),
          const SizedBox(height: 10),
