import 'package:flutter/material.dart';

void main() => runApp(const AlSyedApp());

class AlSyedApp extends StatelessWidget {
  const AlSyedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AL-SYED MARKETPLACE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
        cardColor: const Color(0xFF151F32),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF3B82F6)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Seller {
  final String id, shop, phone;
  bool blocked;
  int orders, pending;
  double sales, paid;
  String tid;

  Seller(this.id, this.shop, this.phone,
      {this.blocked = false,
      this.orders = 0,
      this.pending = 0,
      this.sales = 0,
      this.paid = 0,
      this.tid = ''});

  double get fee => sales * 0.05;
  double get due => (fee - paid) < 0 ? 0 : (fee - paid);
  bool get warn => pending >= 2 && due > 0;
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
  OrderItem(this.id, this.sellerId, this.title, this.name, this.phone,
      this.addr, this.qty, this.total);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  int _sel = 0;

  final List<Seller> _sellers = [
    Seller('S-101', 'Lahore Tech Hub', '0300-1234567',
        orders: 3, pending: 2, sales: 12000, paid: 200),
    Seller('S-102', 'Al-Noor Garments', '0321-7654321',
        orders: 1, pending: 0, sales: 4000, paid: 200),
  ];

  final List<Product> _products = [
    const Product('S-101', 'Wireless Earbuds Pro', 4500),
    const Product('S-101', '65W Fast Charger', 2400),
    const Product('S-102', 'Cotton Kurta Suit', 3800),
  ];

  final List<OrderItem> _orders = [];

  Seller _byId(String id) => _sellers.firstWhere((s) => s.id == id);

  void _msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  void _orderForm(Product p) {
    final n = TextEditingController();
    final ph = TextEditingController();
    final ad = TextEditingController();
    final q = TextEditingController(text: '1');
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Order: ${p.title}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, decoration: const InputDecoration(labelText: 'Naam')),
          TextField(controller: ph, decoration: const InputDecoration(labelText: 'Phone')),
          TextField(controller: ad, decoration: const InputDecoration(labelText: 'Shehar / Pata')),
          TextField(controller: q, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final qty = int.tryParse(q.text.trim()) ?? 1;
              if (n.text.trim().isEmpty || ph.text.trim().isEmpty || qty < 1) return;
              final tot = (p.price * qty).toDouble();
              setState(() => _orders.insert(0, OrderItem('ORD-${1001 + _orders.length}', p.sellerId, p.title, n.text.trim(), ph.text.trim(), ad.text.trim(), qty, tot)));
              Navigator.pop(c);
              _msg('COD order place ho gaya! Rs. ${tot.toStringAsFixed(0)}');
            },
            child: const Text('Order COD'),
          ),
        ],
      ),
    );
  }

  void _inputDialog(String title, String l1, String l2, bool num2, void Function(String, String) ok) {
    final a = TextEditingController();
    final b = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: a, decoration: InputDecoration(labelText: l1)),
          if (l2.isNotEmpty)
            TextField(controller: b, keyboardType: num2 ? TextInputType.number : TextInputType.text, decoration: InputDecoration(labelText: l2)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () { if (a.text.trim().isNotEmpty) { ok(a.text.trim(), b.text.trim()); Navigator.pop(c); } }, child: const Text('Save')),
        ],
      ),
    );
  }

  Widget _card(Seller s) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${s.shop} (${s.id})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Chip(label: Text(s.blocked ? 'BLOCKED' : 'ACTIVE')),
            ]),
            Text('Phone: ${s.phone}'),
            const Divider(),
            Text('Total Orders: ${s.orders} (Pending: ${s.pending})'),
            Text('Total Sales: Rs. ${s.sales.toStringAsFixed(0)}'),
            Text('Aapka 5% Hissa: Rs. ${s.fee.toStringAsFixed(0)}'),
            Text('Seller Ne Diya: Rs. ${s.paid.toStringAsFixed(0)}'),
            Text('Baqi Pending: Rs. ${s.due.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFBBF24))),
            if (s.tid.isNotEmpty) Text('Latest TID: ${s.tid}', style: const TextStyle(color: Color(0xFF60A5FA))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _sellers[_sel];
    final items = _products.where((p) => !_byId(p.sellerId).blocked).toList();
    final sOrders = _orders.where((o) => o.sellerId == s.id).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('AL-SYED MARKETPLACE', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
      body: IndexedStack(index: _tab, children: [
        ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: items.length,
          itemBuilder: (ctx, i) {
            final p = items[i];
            return Card(
              child: ListTile(
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${_byId(p.sellerId).shop} - Rs. ${p.price}'),
                trailing: FilledButton(onPressed: () => _orderForm(p), child: const Text('Order')),
              ),
            );
          },
        ),
        ListView(padding: const EdgeInsets.all(14), children: [
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _sel,
                items: List.generate(_sellers.length, (i) => DropdownMenuItem<int>(value: i, child: Text(_sellers[i].shop))),
                onChanged: (v) { if (v != null) setState(() => _sel = v); },
              ),
            ),
            IconButton.filled(
              icon: const Icon(Icons.person_add),
              onPressed: () => _inputDialog('Naya Seller', 'Shop naam', 'Phone', false, (a, b) {
                setState(() { _sellers.add(Seller('S-${101 + _sellers.length}', a, b)); _sel = _sellers.length - 1; });
              }),
            ),
          ]),
          const SizedBox(height: 10),
          if (s.blocked)
            const Card(color: Color(0xFF7F1D1D), child: Padding(padding: EdgeInsets.all(12), child: Text('Account BLOCK hai. Pending 5% payment clear karwayein.')))
          else if (s.warn)
            Card(
              color: const Color(0xFF78350F),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Warning: ${s.pending} orders ki payment (Rs. ${s.due.toStringAsFixed(0)}) pending hai, clear karein warna account block ho sakta hai.'),
                  OutlinedButton(
                    onPressed: () => _inputDialog('JazzCash / EasyPaisa TID', 'TID likhein', '', false, (a, _) { setState(() => s.tid = a); _msg('TID bhej diya gaya!'); }),
                    child: const Text('TID Bhejein'),
                  ),
                ]),
              ),
            ),
          _card(s),
          FilledButton.icon(
            onPressed: s.blocked ? null : () => _inputDialog('Naya Product', 'Product naam', 'Qeemat Rs.', true, (a, b) {
              final pr = int.tryParse(b) ?? 0;
              if (pr > 0) setState(() => _products.insert(0, Product(s.id, a, pr)));
            }),
            icon: const Icon(Icons.add_box),
            label: const Text('Naya Product Add Karein'),
          ),
          const SizedBox(height: 12),
          ...sOrders.map((o) => Card(
                child: ListTile(
                  title: Text('${o.title} x${o.qty} (${o.id})'),
                  subtitle: Text('${o.name} | ${o.phone}\n${o.addr} - Rs. ${o.total.toStringAsFixed(0)}'),
                  isThreeLine: true,
                  trailing: o.delivered
                      ? const Chip(label: Text('DELIVERED'))
                      : FilledButton(
                          onPressed: () {
                            if (s.blocked) return;
                            setState(() { o.delivered = true; s.orders++; s.pending++; s.sales += o.total; });
                          },
                          child: const Text('Deliver'),
                        ),
                ),
              )),
        ]),
        ListView.builder(
          padding: const EdgeInsets.all(14),
