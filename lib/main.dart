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
  String lastTid;

  SellerAccount({
    required this.id,
    required this.shopName,
    required this.phone,
    this.isBlocked = false,
    this.totalOrders = 0,
    this.pendingCommissionOrders = 0,
    this.totalSales = 0,
    this.paidCommission = 0,
    this.lastTid = '',
  });

  double get totalCommission => totalSales * 0.05;

  double get remainingCommission {
    final due = totalCommission - paidCommission;
    return due < 0 ? 0 : due;
  }

  bool get needsWarning =>
      pendingCommissionOrders >= 2 && remainingCommission > 0;
}

class ProductItem {
  final String id;
  final String sellerId;
  final String title;
  final int pricePkr;

  const ProductItem({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.pricePkr,
  });
}

class CustomerOrder {
  final String id;
  final String sellerId;
  final String productTitle;
  final String customerName;
  final String customerPhone;
  final String cityAddress;
  final int qty;
  final double totalAmount;
  bool delivered;

  CustomerOrder({
    required this.id,
    required this.sellerId,
    required this.productTitle,
    required this.customerName,
    required this.customerPhone,
    required this.cityAddress,
    required this.qty,
    required this.totalAmount,
    this.delivered = false,
  });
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

  final List<ProductItem> _products = [
    const ProductItem(
      id: 'P-1',
      sellerId: 'S-101',
      title: 'Wireless Earbuds Pro',
      pricePkr: 4500,
    ),
    const ProductItem(
      id: 'P-2',
      sellerId: 'S-101',
      title: '65W Fast Charger',
      pricePkr: 2400,
    ),
    const ProductItem(
      id: 'P-3',
      sellerId: 'S-102',
      title: 'Cotton Kurta Suit',
      pricePkr: 3800,
    ),
  ];

  final List<CustomerOrder> _orders = [];

  SellerAccount _findSeller(String id) {
    return _sellers.firstWhere((s) => s.id == id);
  }

  void _placeCustomerOrder({
    required ProductItem product,
    required String name,
    required String phone,
    required String address,
    required int qty,
  }) {
    final total = (product.pricePkr * qty).toDouble();
    setState(() {
      _orders.insert(
        0,
        CustomerOrder(
          id: 'ORD-${1001 + _orders.length}',
          sellerId: product.sellerId,
          productTitle: product.title,
          customerName: name,
          customerPhone: phone,
          cityAddress: address,
          qty: qty,
          totalAmount: total,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'COD order place ho gaya! Total: Rs. ${total.toStringAsFixed(0)}',
        ),
      ),
    );
  }

  void _markOrderDelivered(CustomerOrder order) {
    if (order.delivered) return;
    final seller = _findSeller(order.sellerId);
    if (seller.isBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account block hai. Pehle pending payment clear karein.'),
        ),
      );
      return;
    }
    setState(() {
      order.delivered = true;
      seller.totalOrders += 1;
      seller.pendingCommissionOrders += 1;
      seller.totalSales += order.totalAmount;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Order delivered! Aapka 5% hissa: Rs. ${(order.totalAmount * 0.05).toStringAsFixed(0)}',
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
        seller.lastTid = '';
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
      body: IndexedStack(
        index: _tab,
        children: [
          _ShopScreen(
            products: _products
                .where((p) => !_findSeller(p.sellerId).isBlocked)
                .toList(),
            findSeller: _findSeller,
            onPlaceOrder: _placeCustomerOrder,
          ),
          _SellerPanel(
            sellers: _sellers,
            selectedIndex: _selectedSellerIndex,
            orders:
                _orders.where((o) => o.sellerId == activeSeller.id).toList(),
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
            onAddProduct: (title, price) {
              setState(() {
                _products.insert(
                  0,
                  ProductItem(
                    id: 'P-${_products.length + 1}',
                    sellerId: activeSeller.id,
                    title: title,
                    pricePkr: price,
                  ),
                );
              });
            },
            onDeliverOrder: _markOrderDelivered,
            onSubmitTid: (tid) {
              setState(() => activeSeller.lastTid = tid);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('TID Admin ko bhej diya gaya hai!'),
                ),
              );
            },
          ),
          _AdminPanel(
            sellers: _sellers,
            onAddPayment: _markCommissionPaid,
            onToggleBlock: (seller) {
              setState(() => seller.isBlocked = !seller.isBlocked);
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151F32),
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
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

class _ShopScreen extends StatelessWidget {
  final List<ProductItem> products;
  final SellerAccount Function(String id) findSeller;
  final void Function({
    required ProductItem product,
    required String name,
    required String phone,
    required String address,
    required int qty,
  }) onPlaceOrder;

  const _ShopScreen({
    required this.products,
    required this.findSeller,
    required this.onPlaceOrder,
  });

  void _openOrderForm(BuildContext context, ProductItem product) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Order: ${product.title}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Customer ka naam'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration:
                    const InputDecoration(labelText: 'Phone / WhatsApp'),
              ),
