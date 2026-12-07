import 'package:flutter/material.dart';
import 'models/product.dart';
import 'services/catalog_service.dart';

const ink = Color(0xFF172521);
const forest = Color(0xFF256B58);
const paper = Color(0xFFF7F6F1);
const muted = Color(0xFF77827D);

class CartStore extends ChangeNotifier {
  CartStore._();
  static final CartStore instance = CartStore._();
  final Map<String, int> items = {};
  final Map<String, Product> savedProducts = {};
  void add(Product product) {
    savedProducts[product.id] = product;
    items.update(product.id, (n) => n + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void remove(Product product) {
    final n = items[product.id] ?? 0;
    if (n <= 1) {
      items.remove(product.id);
      savedProducts.remove(product.id);
    } else {
      items[product.id] = n - 1;
    }
    notifyListeners();
  }
}

void main() => runApp(const MiniKatalogApp());

class MiniKatalogApp extends StatelessWidget {
  const MiniKatalogApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Nova — Mini Katalog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: paper,
          colorScheme: ColorScheme.fromSeed(seedColor: forest, surface: paper),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
              backgroundColor: paper, foregroundColor: ink, elevation: 0),
        ),
        onGenerateRoute: (settings) {
          if (settings.name == '/detail') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
                builder: (_) =>
                    ProductDetailScreen(product: Product.fromJson(args)));
          }
          return null;
        },
        home: const CatalogShell(),
      );
}

class CatalogShell extends StatefulWidget {
  const CatalogShell({super.key});
  @override
  State<CatalogShell> createState() => _CatalogShellState();
}

class _CatalogShellState extends State<CatalogShell> {
  final service = CatalogService();
  CatalogSource source = CatalogSource.wantApi;
  List<Product> products = [];
  bool loading = true, offline = false;
  String sourceMessage = '';
  int tab = 0;

  @override
  void initState() {
    super.initState();
    CartStore.instance.addListener(_cartChanged);
    _load();
  }

  @override
  void dispose() {
    CartStore.instance.removeListener(_cartChanged);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final result = await service.load(source);
    if (!mounted) return;
    setState(() {
      products = result.products;
      offline = result.offline;
      sourceMessage = result.message;
      loading = false;
    });
  }

  Map<String, int> get cart => CartStore.instance.items;
  int get cartCount => cart.values.fold(0, (sum, quantity) => sum + quantity);
  void _cartChanged() {
    if (mounted) setState(() {});
  }

  void add(Product product) => CartStore.instance.add(product);
  void remove(Product product) => CartStore.instance.remove(product);

  @override
  Widget build(BuildContext context) {
    final titles = ['Nova', 'Katalog', 'Sepetim'];
    return Scaffold(
      appBar: AppBar(
        title: tab == 0
            ? Row(children: [
                const Icon(Icons.circle, color: forest, size: 13),
                const SizedBox(width: 8),
                Text(titles[tab],
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, letterSpacing: -.4))
              ])
            : Text(titles[tab],
                style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
              onPressed: _load,
              tooltip: 'Yenile',
              icon: const Icon(Icons.refresh_rounded)),
          const SizedBox(width: 8)
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(index: tab, children: [
              HomeScreen(
                  products: products,
                  source: source,
                  message: sourceMessage,
                  offline: offline,
                  onSource: (s) {
                    setState(() => source = s);
                    _load();
                  },
                  onCatalog: () => setState(() => tab = 1),
                  onAdd: add),
              CatalogScreen(
                  products: products,
                  source: source,
                  message: sourceMessage,
                  offline: offline,
                  onSource: (s) {
                    setState(() => source = s);
                    _load();
                  },
                  onAdd: add),
              CartScreen(
                  products: CartStore.instance.savedProducts.values.toList(),
                  cart: cart,
                  onAdd: add,
                  onRemove: remove),
            ]),
      bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Keşfet'),
            const NavigationDestination(
                icon: Icon(Icons.grid_view_rounded), label: 'Katalog'),
            NavigationDestination(
                icon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: const Icon(Icons.shopping_bag_outlined)),
                selectedIcon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: const Icon(Icons.shopping_bag_rounded)),
                label: 'Sepet'),
          ]),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen(
      {super.key,
      required this.products,
      required this.source,
      required this.message,
      required this.offline,
      required this.onSource,
      required this.onCatalog,
      required this.onAdd});
  final List<Product> products;
  final CatalogSource source;
  final String message;
  final bool offline;
  final ValueChanged<CatalogSource> onSource;
  final VoidCallback onCatalog;
  final ValueChanged<Product> onAdd;
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 28), children: [
        Text('Güzel seçimler,\nözenle bir arada.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w800,
                height: 1.08,
                letterSpacing: -1.1)),
        const SizedBox(height: 8),
        const Text('Günlük hayatına iyi gelecek parçaları keşfet.',
            style: TextStyle(color: muted)),
        const SizedBox(height: 22),
        Container(
            height: 178,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: const Color(0xFFDCE8E0),
                borderRadius: BorderRadius.circular(24)),
            child: Stack(fit: StackFit.expand, children: [
              Image.network('https://wantapi.com/assets/banner.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const _BannerArt()),
              DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                ink.withValues(alpha: .74),
                Colors.transparent
              ], begin: Alignment.centerLeft, end: Alignment.centerRight))),
              Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text('NOVA SEÇKİSİ',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5)),
                        const SizedBox(height: 6),
                        const Text('Az ama iyi.',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 9),
                        TextButton.icon(
                            onPressed: onCatalog,
                            style: TextButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: ink),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('Ürünlere göz at'))
                      ]))
            ])),
        const SizedBox(height: 22),
        _SourcePicker(
            source: source,
            message: message,
            offline: offline,
            onChanged: onSource),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Öne çıkanlar',
              style: TextStyle(
                  fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
          TextButton(onPressed: onCatalog, child: const Text('Tümünü gör'))
        ]),
        const SizedBox(height: 8),
        SizedBox(
            height: 246,
            child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: products.take(5).length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => SizedBox(
                    width: 165,
                    child: ProductCard(
                        product: products[i],
                        onAdd: () => onAdd(products[i]))))),
        const SizedBox(height: 20),
        const Text('Kategoriler',
            style: TextStyle(
                fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 12),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Ses', 'Giyilebilir', 'Yaşam']
                .map((c) => ActionChip(
                    avatar: const Icon(Icons.arrow_outward, size: 15),
                    label: Text(c),
                    onPressed: onCatalog))
                .toList()),
      ]);
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen(
      {super.key,
      required this.products,
      required this.source,
      required this.message,
      required this.offline,
      required this.onSource,
      required this.onAdd});
  final List<Product> products;
  final CatalogSource source;
  final String message;
  final bool offline;
  final ValueChanged<CatalogSource> onSource;
  final ValueChanged<Product> onAdd;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String query = '', category = 'Tümü';
  @override
  Widget build(BuildContext context) {
    final categories = [
      'Tümü',
      ...widget.products.map((p) => p.category).toSet()
    ];
    final shown = widget.products
        .where((p) =>
            (category == 'Tümü' || p.category == category) &&
            ('${p.title} ${p.brand} ${p.category}'
                .toLowerCase()
                .contains(query.toLowerCase())))
        .toList();
    return Column(children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(children: [
            TextField(
                decoration: InputDecoration(
                    hintText: 'Ürün ara',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12)),
                onChanged: (v) => setState(() => query = v)),
            const SizedBox(height: 12),
            SizedBox(
                height: 38,
                child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ChoiceChip(
                        label: Text(categories[i]),
                        selected: category == categories[i],
                        onSelected: (_) =>
                            setState(() => category = categories[i])))),
            _SourcePicker(
                source: widget.source,
                message: widget.message,
                offline: widget.offline,
                onChanged: widget.onSource),
          ])),
      Expanded(
          child: shown.isEmpty
              ? const Center(child: Text('Bu aramada ürün bulunamadı.'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                  itemCount: shown.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: .69),
                  itemBuilder: (_, i) => ProductCard(
                      product: shown[i], onAdd: () => widget.onAdd(shown[i])))),
    ]);
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onAdd});
  final Product product;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.pushNamed(context, '/detail',
              arguments: product.toJson()),
          child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Stack(children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: ProductArtwork(image: product.image)),
                      Positioned(
                          right: 7,
                          top: 7,
                          child: CircleAvatar(
                              radius: 14,
                              backgroundColor:
                                  Colors.white.withValues(alpha: .9),
                              child: const Icon(Icons.favorite_border,
                                  size: 16, color: ink)))
                    ])),
                    const SizedBox(height: 10),
                    Text(product.category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: muted,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .9)),
                    const SizedBox(height: 3),
                    Text(product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                    const SizedBox(height: 7),
                    Row(children: [
                      Expanded(
                          child: Text(_price(product.price, product.currency),
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: ink))),
                      InkWell(
                          onTap: onAdd,
                          child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                  color: forest,
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.add,
                                  color: Colors.white, size: 17)))
                    ])
                  ]))));
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Ürün detayı')),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: SizedBox(
                    height: 310, child: ProductArtwork(image: product.image))),
            const SizedBox(height: 20),
            Text(product.category.toUpperCase(),
                style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    fontSize: 11)),
            const SizedBox(height: 6),
            Text(product.title,
                style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: ink,
                    letterSpacing: -.6)),
            if (product.rating != null || product.brand.isNotEmpty)
              Row(children: [
                if (product.rating != null) ...[
                  const Icon(Icons.star_rounded,
                      color: Color(0xFFE2A83B), size: 19),
                  const SizedBox(width: 4),
                  Text(product.rating!.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
                if (product.rating != null && product.brand.isNotEmpty)
                  const SizedBox(width: 8),
                if (product.brand.isNotEmpty)
                  Text(product.brand, style: const TextStyle(color: muted)),
              ]),
            const SizedBox(height: 18),
            Text(product.description,
                style: const TextStyle(
                    color: Color(0xFF59645F), height: 1.55, fontSize: 15)),
            if (product.stock != null) ...[
              const SizedBox(height: 22),
              const Divider(),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.inventory_2_outlined, color: forest),
                const SizedBox(width: 10),
                Text('Stokta ${product.stock} adet',
                    style: const TextStyle(
                        color: ink, fontWeight: FontWeight.w600))
              ]),
            ],
            const SizedBox(height: 25),
            Row(children: [
              Expanded(
                  child: Text(_price(product.price, product.currency),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: ink))),
              FilledButton.icon(
                  onPressed: () {
                    CartStore.instance.add(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ürün sepete eklendi')));
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Sepete ekle'),
                  style: FilledButton.styleFrom(
                      backgroundColor: forest,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 15)))
            ])
          ]));
}

class CartScreen extends StatelessWidget {
  const CartScreen(
      {super.key,
      required this.products,
      required this.cart,
      required this.onAdd,
      required this.onRemove});
  final List<Product> products;
  final Map<String, int> cart;
  final ValueChanged<Product> onAdd;
  final ValueChanged<Product> onRemove;

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<Product, int>>[];
    for (final entry in cart.entries) {
      final product = _findProduct(products, entry.key);
      if (product != null) rows.add(MapEntry(product, entry.value));
    }
    final totals = <String, double>{};
    for (final row in rows) {
      totals.update(
          row.key.currency, (total) => total + row.key.price * row.value,
          ifAbsent: () => row.key.price * row.value);
    }

    if (rows.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                  color: Color(0xFFE8EDE8), shape: BoxShape.circle),
              child: const Icon(Icons.shopping_bag_outlined,
                  size: 38, color: forest),
            ),
            const SizedBox(height: 18),
            const Text('Sepetin şimdilik boş',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(height: 6),
            const Text('Kataloğa göz atıp ilk ürününü ekle.',
                style: TextStyle(color: muted)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final product = rows[index].key;
              final count = rows[index].value;
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                          width: 74,
                          height: 74,
                          child: ProductArtwork(image: product.image)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, color: ink)),
                          const SizedBox(height: 5),
                          Text(_price(product.price, product.currency),
                              style: const TextStyle(
                                  color: forest, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    IconButton(
                        onPressed: () => onRemove(product),
                        icon: const Icon(Icons.remove_circle_outline)),
                    Text('$count',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    IconButton(
                        onPressed: () => onAdd(product),
                        icon: const Icon(Icons.add_circle_outline,
                            color: forest)),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ara toplam', style: TextStyle(color: muted)),
                    Text(_priceSummary(totals),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 17)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Demo sipariş'),
                        content: const Text(
                            'Bu eğitim uygulamasında ödeme işlemi simüle edilir.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Anladım'))
                        ],
                      ),
                    ),
                    style: FilledButton.styleFrom(
                        backgroundColor: forest,
                        padding: const EdgeInsets.all(15)),
                    child: const Text('Siparişi tamamla (demo)'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SourcePicker extends StatelessWidget {
  const _SourcePicker(
      {required this.source,
      required this.message,
      required this.offline,
      required this.onChanged});
  final CatalogSource source;
  final String message;
  final bool offline;
  final ValueChanged<CatalogSource> onChanged;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
            color: offline ? muted : forest, size: 17),
        const SizedBox(width: 8),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
              const Text('ÜRÜN KAYNAĞI',
                  style: TextStyle(
                      fontSize: 9,
                      color: muted,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .7)),
              Text(message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: ink))
            ])),
        DropdownButton<CatalogSource>(
            value: source,
            underline: const SizedBox(),
            icon: const Icon(Icons.expand_more),
            items: CatalogSource.values
                .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s.label, style: const TextStyle(fontSize: 12))))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            })
      ]));
}

class ProductArtwork extends StatelessWidget {
  const ProductArtwork({super.key, required this.image});
  final String image;
  @override
  Widget build(BuildContext context) {
    final fallback = const _ProductPlaceholder();
    if (image.startsWith('http'))
      return SizedBox.expand(
          child: Image.network(image,
              fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback));
    return SizedBox.expand(
        child: Image.asset(image,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback));
  }
}

class _ProductPlaceholder extends StatelessWidget {
  const _ProductPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
      color: const Color(0xFFE8EDE8),
      child: const Center(
          child: Icon(Icons.headphones_rounded, color: forest, size: 46)));
}

class _BannerArt extends StatelessWidget {
  const _BannerArt();
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(
            right: -20,
            top: -30,
            child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                    color: const Color(0xFFB9CFC1),
                    borderRadius: BorderRadius.circular(110)))),
        const Positioned(
            right: 40,
            bottom: -35,
            child: Icon(Icons.headphones_rounded,
                size: 160, color: Color(0xFF6F907B)))
      ]);
}

Product? _findProduct(List<Product> products, String id) {
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
}

String _priceSummary(Map<String, double> totals) =>
    totals.entries.map((entry) => _price(entry.value, entry.key)).join(' · ');

String _price(double value, String currency) {
  final isWhole = value == value.roundToDouble();
  final parts = value.toStringAsFixed(isWhole ? 0 : 2).split('.');
  final grouping = currency == 'USD' || currency == 'GBP' ? ',' : '.';
  final decimal = currency == 'USD' || currency == 'GBP' ? '.' : ',';
  final digits = parts.first;
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0 && digits[i] != '-')
      grouped.write(grouping);
    grouped.write(digits[i]);
  }
  final amount =
      parts.length == 1 ? grouped.toString() : '$grouped$decimal${parts[1]}';
  return switch (currency) {
    'USD' => '\$$amount',
    'EUR' => '€$amount',
    'GBP' => '£$amount',
    'TRY' => '$amount ₺',
    _ => '$amount $currency',
  };
}
