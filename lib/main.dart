import 'package:flutter/material.dart';

void main() => runApp(const RechkaApp());

const navy = Color(0xff17243d);
const blue = Color(0xff246bfd);
const paleBlue = Color(0xffeaf1ff);
const green = Color(0xff20a66a);
const bg = Color(0xfff7f8fc);

class Product {
  const Product(this.name, this.price, this.market, this.emoji, this.color, {this.original = false});
  final String name;
  final int price;
  final String market;
  final String emoji;
  final Color color;
  final bool original;
}

const products = <Product>[
  Product('Беспроводные наушники Pro', 189, 'Taobao', '🎧', Color(0xffe5efff)),
  Product('Женская сумка из экокожи', 246, '1688', '👜', Color(0xffffe6e0)),
  Product('Кроссовки New Balance 530', 520, 'Poizon', '👟', Color(0xffe8f6ea), original: true),
  Product('Умные часы для спорта', 315, 'Pinduoduo', '⌚', Color(0xfffff0d8)),
  Product('Льняной костюм oversize', 430, 'Taobao', '👕', Color(0xfff1e8ff)),
  Product('Мини-проектор для дома', 690, '1688', '📽️', Color(0xffe0f5f4)),
  Product('Набор уходовой косметики', 158, 'Pinduoduo', '🧴', Color(0xffffe7f0)),
  Product('Рюкзак городской водостойкий', 210, 'Taobao', '🎒', Color(0xffe5e8ed)),
];

class CartItem {
  CartItem(this.product);
  final Product product;
  int count = 1;
}

class Order {
  Order(this.number, this.total);
  final String number;
  final int total;
  String status = 'Ожидает оплаты';
}

class Store extends ChangeNotifier {
  final cart = <CartItem>[];
  final orders = <Order>[];
  final favorites = <String>{};

  int get count => cart.fold(0, (sum, item) => sum + item.count);
  int get total => cart.fold(0, (sum, item) => sum + item.product.price * item.count);

  void add(Product product) {
    final found = cart.where((item) => item.product.name == product.name);
    if (found.isEmpty) {
      cart.add(CartItem(product));
    } else {
      found.first.count++;
    }
    notifyListeners();
  }

  void remove(CartItem item) {
    item.count == 1 ? cart.remove(item) : item.count--;
    notifyListeners();
  }

  void favorite(Product product) {
    favorites.contains(product.name) ? favorites.remove(product.name) : favorites.add(product.name);
    notifyListeners();
  }

  void checkout() {
    orders.insert(0, Order('#RK${1001 + orders.length}', total + 45));
    cart.clear();
    notifyListeners();
  }
}

class RechkaApp extends StatelessWidget {
  const RechkaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Речка',
        theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: bg, colorScheme: ColorScheme.fromSeed(seedColor: blue), appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: navy, elevation: 0)),
        home: Shell(store: Store()),
      );
}

class Shell extends StatefulWidget {
  const Shell({required this.store, super.key});
  final Store store;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [Home(store: widget.store), Cart(store: widget.store), Orders(store: widget.store), Profile(store: widget.store)];
    return AnimatedBuilder(
      animation: widget.store,
      builder: (_, __) => Scaffold(
        body: IndexedStack(index: tab, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (value) => setState(() => tab = value),
          backgroundColor: Colors.white,
          indicatorColor: paleBlue,
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: blue), label: 'Главная'),
            NavigationDestination(icon: Badge(isLabelVisible: widget.store.count > 0, label: Text('${widget.store.count}'), child: const Icon(Icons.shopping_bag_outlined)), selectedIcon: const Icon(Icons.shopping_bag, color: blue), label: 'Корзина'),
            const NavigationDestination(icon: Icon(Icons.local_shipping_outlined), selectedIcon: Icon(Icons.local_shipping, color: blue), label: 'Заказы'),
            const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: blue), label: 'Профиль'),
          ],
        ),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({required this.store, super.key});
  final Store store;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final search = TextEditingController();
  String market = 'Все';
  @override
  void initState() { super.initState(); search.addListener(() => setState(() {})); }
  @override
  void dispose() { search.dispose(); super.dispose(); }
  List<Product> get visible => products.where((product) {
        final q = search.text.toLowerCase();
        return (market == 'Все' || product.market == market) && (q.isEmpty || product.name.toLowerCase().contains(q));
      }).toList();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(child: _header(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(child: _searchBar(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(child: _promo()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            sliver: SliverToBoxAdapter(child: _sectionTitle(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Expanded(child: _quickAction(context, Icons.auto_awesome, 'AI-помощник', 'Опишите, что ищете', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Assistant())))),
                const SizedBox(width: 10),
                Expanded(child: _quickAction(context, Icons.photo_camera_outlined, 'Поиск по фото', 'Найдём похожие товары', () => message(context, 'Поиск по фото', 'Подключите камеру или выберите фото из галереи.'))),
              ]),
            ),
          ),
          SliverToBoxAdapter(child: _marketplaces()),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
            sliver: SliverToBoxAdapter(child: Text('Рекомендуем', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy))),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((_, index) => CardProduct(product: visible[index], store: widget.store), childCount: visible.length),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 14, childAspectRatio: .68),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) => Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.water, color: Colors.white)),
        const SizedBox(width: 11),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Речка', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: navy)), Text('Покупки из Китая', style: TextStyle(fontSize: 12, color: Colors.black54))]),
        const Spacer(),
        IconButton(onPressed: () => message(context, 'Уведомления', 'У вас нет новых уведомлений.'), icon: const Icon(Icons.notifications_none_rounded, color: navy)),
      ]);

  Widget _searchBar(BuildContext context) => Row(children: [
        Expanded(child: TextField(controller: search, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'Найти товар или вставить ссылку', prefixIcon: Icon(Icons.search, color: blue), border: InputBorder.none))),
        const SizedBox(width: 10),
        Container(height: 52, width: 52, decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(16)), child: IconButton(onPressed: () => message(context, 'Поиск по фото', 'Здесь можно подключить камеру или галерею.'), icon: const Icon(Icons.camera_alt_outlined, color: Colors.white))),
      ]);

  Widget _promo() => Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xff1f58dc), Color(0xff5895ff)]), borderRadius: BorderRadius.circular(22)), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Доставка от 29,8 сомони/кг', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)), SizedBox(height: 7), Text('Рассчитайте стоимость заранее', style: TextStyle(color: Colors.white70, fontSize: 12))])), const Text('📦', style: TextStyle(fontSize: 52))]));

  Widget _sectionTitle(BuildContext context) => Row(children: [const Text('Площадки', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)), const Spacer(), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Calculator())), child: const Text('Калькулятор'))]);

  Widget _marketplaces() {
    const names = ['Все', 'Taobao', '1688', 'Pinduoduo', 'Poizon'];
    return SizedBox(
      height: 86,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        scrollDirection: Axis.horizontal,
        children: names.map((name) {
          final selected = market == name;
          final label = name == 'Все' ? '✨' : name == '1688' ? name : name[0];
          return GestureDetector(
            onTap: () => setState(() => market = name),
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Column(children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(color: selected ? blue : Colors.white, borderRadius: BorderRadius.circular(17)),
                  child: Center(child: Text(label, style: TextStyle(color: selected ? Colors.white : blue, fontWeight: FontWeight.w800, fontSize: name == '1688' ? 12 : 20))),
                ),
                const SizedBox(height: 6),
                Text(name, style: const TextStyle(fontSize: 11)),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
        child: Row(
          children: [
            Icon(icon, color: blue, size: 25),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(height: 3),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardProduct extends StatelessWidget {
  const CardProduct({required this.product, required this.store, super.key});
  final Product product;
  final Store store;
  @override
  Widget build(BuildContext context) {
    final isFavorite = store.favorites.contains(product.name);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductPage(product: product, store: store))),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(height: 135, width: double.infinity, color: product.color, child: Center(child: Text(product.emoji, style: const TextStyle(fontSize: 60)))),
                if (product.original)
                  Positioned(left: 8, top: 8, child: Container(padding: const EdgeInsets.all(5), color: navy, child: const Text('ОРИГИНАЛ', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)))),
                Positioned(right: 4, top: 3, child: IconButton(onPressed: () => store.favorite(product), icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : navy))),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, color: navy)),
                  const SizedBox(height: 7),
                  Text('${product.price} сомони', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: navy)),
                  const SizedBox(height: 8),
                  Row(children: [Text(product.market, style: const TextStyle(fontSize: 11, color: Colors.black45)), const Spacer(), const Icon(Icons.add_circle, color: blue, size: 24)]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  const ProductPage({required this.product, required this.store, super.key});
  final Product product;
  final Store store;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(product.market), actions: [IconButton(onPressed: () => store.favorite(product), icon: Icon(store.favorites.contains(product.name) ? Icons.favorite : Icons.favorite_border))]),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(height: 280, decoration: BoxDecoration(color: product.color, borderRadius: BorderRadius.circular(28)), child: Center(child: Text(product.emoji, style: const TextStyle(fontSize: 125)))),
            const SizedBox(height: 22),
            Text(product.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 8),
            Text('${product.price} сомони', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: blue)),
            const SizedBox(height: 20),
            const Text('О товаре', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 8),
            const Text('Товар проверяется перед отправкой на склад. Цена указана ориентировочно и уточняется перед оформлением заказа.', style: TextStyle(color: Colors.black54, height: 1.5)),
            const SizedBox(height: 25),
            FilledButton.icon(onPressed: () { store.add(product); Navigator.pop(context); }, icon: const Icon(Icons.shopping_bag_outlined), label: const Text('Добавить в корзину'), style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54))),
          ],
        ),
      );
}

class Cart extends StatelessWidget {
  const Cart({required this.store, super.key});
  final Store store;
  @override
  Widget build(BuildContext context) {
    if (store.cart.isEmpty) return const SafeArea(child: Empty(title: 'Корзина пока пустая', icon: Icons.shopping_bag_outlined));
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Корзина', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: navy)),
          const SizedBox(height: 18),
          ...store.cart.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  Container(width: 72, height: 72, color: item.product.color, child: Center(child: Text(item.product.emoji, style: const TextStyle(fontSize: 35)))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w700, color: navy))),
                  IconButton(onPressed: () => store.remove(item), icon: const Icon(Icons.remove_circle_outline)),
                  Text('${item.count}'),
                  IconButton(onPressed: () => store.add(item.product), icon: const Icon(Icons.add_circle_outline, color: blue)),
                ]),
              )),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              Row(children: [const Text('Товары'), const Spacer(), Text('${store.total} сомони', style: const TextStyle(fontWeight: FontWeight.bold))]),
              const SizedBox(height: 10),
              const Row(children: [Text('Доставка'), Spacer(), Text('от 45 сомони')]),
              const Divider(height: 26),
              Row(children: [const Text('Итого', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const Spacer(), Text('${store.total + 45} сомони', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: blue))]),
              const SizedBox(height: 15),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Checkout(store: store))), child: const Text('Оформить заказ'))),
            ]),
          ),
        ],
      ),
    );
  }
}

class Empty extends StatelessWidget {
  const Empty({required this.title, required this.icon, super.key});
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 90, height: 90, decoration: const BoxDecoration(color: paleBlue, shape: BoxShape.circle), child: Icon(icon, color: blue, size: 43)), const SizedBox(height: 18), Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: navy)), const SizedBox(height: 8), const Text('Добавьте товары из каталога, чтобы продолжить.', style: TextStyle(color: Colors.black54))]));
}

class Checkout extends StatelessWidget {
  const Checkout({required this.store, super.key});
  final Store store;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Оформление заказа')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Куда доставить?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 10),
            option(Icons.location_on_outlined, 'Душанбе, ул. Рудаки, 80', 'Пункт выдачи · бесплатно'),
            const SizedBox(height: 22),
            const Text('Способ оплаты', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 10),
            option(Icons.account_balance_wallet_outlined, 'Баланс Речки', 'Доступно 420 сомони'),
            const SizedBox(height: 22),
            Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(20)), child: Row(children: [const Text('К оплате', style: TextStyle(color: Colors.white70)), const Spacer(), Text('${store.total + 45} сомони', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold))])),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () { store.checkout(); Navigator.pop(context); }, child: const Text('Подтвердить заказ'))),
          ],
        ),
      );
}

Widget option(IconData icon, String title, String subtitle) => Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: Row(children: [Icon(icon, color: blue, size: 28), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54))]), const Spacer(), const Icon(Icons.chevron_right, color: Colors.black45)]));

class Orders extends StatelessWidget {
  const Orders({required this.store, super.key});
  final Store store;
  @override
  Widget build(BuildContext context) {
    if (store.orders.isEmpty) return const SafeArea(child: Empty(title: 'Заказов пока нет', icon: Icons.local_shipping_outlined));
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Мои заказы', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: navy)),
      const SizedBox(height: 17),
      ...store.orders.map((order) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Row(children: [const Icon(Icons.inventory_2_outlined, color: blue), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(order.number, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)), const SizedBox(height: 5), Text('${order.total} сомони · ${order.status}', style: const TextStyle(color: Colors.black54))])), const Icon(Icons.chevron_right)]))),
    ]));
  }
}

class Profile extends StatelessWidget {
  const Profile({required this.store, super.key});
  final Store store;
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [const Text('Профиль', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: navy)), const SizedBox(height: 17), Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(22)), child: const Row(children: [CircleAvatar(radius: 27, backgroundColor: Colors.white24, child: Icon(Icons.person_outline, color: Colors.white)), SizedBox(width: 13), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Гость', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), SizedBox(height: 4), Text('Войдите, чтобы сохранять заказы', style: TextStyle(color: Colors.white70, fontSize: 12))])])), const SizedBox(height: 15), Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(19)), child: const Row(children: [Icon(Icons.account_balance_wallet_outlined, color: blue), SizedBox(width: 12), Text('Баланс', style: TextStyle(color: navy, fontWeight: FontWeight.bold)), Spacer(), Text('420 сомони', style: TextStyle(color: blue, fontWeight: FontWeight.bold))])), const SizedBox(height: 22), const Text('Сервисы', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)), tile(context, Icons.calculate_outlined, 'Калькулятор доставки', 'Узнайте стоимость заранее', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Calculator()))), tile(context, Icons.location_on_outlined, 'Пункты выдачи', '13 пунктов в 8 городах', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PickupPoints()))), tile(context, Icons.auto_awesome, 'AI-помощник', 'Подберите товар по описанию', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Assistant()))), tile(context, Icons.support_agent_outlined, 'Связаться с нами', 'Поддержка отвечает каждый день', () => message(context, 'Поддержка', 'Напишите нам: support@rechka.tj')), const SizedBox(height: 12), tile(context, Icons.notifications_none, 'Уведомления', 'Включены', () => message(context, 'Уведомления', 'Уведомления включены.'))]));
}

Widget tile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(onTap: onTap, contentPadding: const EdgeInsets.symmetric(vertical: 3), leading: Container(width: 43, height: 43, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: blue)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)), trailing: const Icon(Icons.chevron_right, color: Colors.black38));

class Assistant extends StatefulWidget {
  const Assistant({super.key});
  @override
  State<Assistant> createState() => _AssistantState();
}

class _AssistantState extends State<Assistant> {
  final query = TextEditingController();
  bool searched = false;
  @override
  void dispose() { query.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('AI-помощник')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(20)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.auto_awesome, color: blue), SizedBox(width: 10), Expanded(child: Text('Опишите, что вы ищете. Например: «лёгкая куртка для осени до 300 сомони».', style: TextStyle(color: navy, height: 1.4)))])),
            const SizedBox(height: 18),
            TextField(controller: query, maxLines: 4, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'Что подобрать для вас?')),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => setState(() => searched = query.text.trim().isNotEmpty), icon: const Icon(Icons.search), label: const Text('Подобрать товары'))),
            if (searched) ...[
              const SizedBox(height: 25),
              const Text('Подходящие варианты', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy)),
              const SizedBox(height: 12),
              ...products.take(3).map((product) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 4), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), leading: Container(width: 48, height: 48, color: product.color, child: Center(child: Text(product.emoji, style: const TextStyle(fontSize: 25)))), title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)), subtitle: Text('${product.price} сомони · ${product.market}'), trailing: const Icon(Icons.chevron_right, color: blue))),
            ],
          ],
        ),
      );
}

class PickupPoints extends StatelessWidget {
  const PickupPoints({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Пункты выдачи')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(height: 145, decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(22)), child: const Center(child: Icon(Icons.map_outlined, color: blue, size: 65))),
            const SizedBox(height: 18),
            const Text('Доступные пункты', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 10),
            ...['Душанбе, ул. Рудаки, 80', 'Душанбе, пр. Нусратулло Махсум, 61', 'Худжанд, пр. Исмоили Сомони, 12', 'Бохтар, ул. Айни, 24'].map((address) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: Row(children: [const Icon(Icons.location_on_outlined, color: blue), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(address, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)), const SizedBox(height: 5), const Text('Ежедневно · 09:00–20:00', style: TextStyle(fontSize: 12, color: Colors.black54))])), IconButton(onPressed: () => message(context, 'Маршрут', 'Маршрут до пункта будет открыт в картах.'), icon: const Icon(Icons.directions_outlined, color: blue))]))),
          ],
        ),
      );
}

class Calculator extends StatefulWidget {
  const Calculator({super.key});
  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  final weight = TextEditingController(text: '1');
  @override
  Widget build(BuildContext context) { final value = (double.tryParse(weight.text) ?? 0) * 29.8; return Scaffold(appBar: AppBar(title: const Text('Калькулятор доставки')), body: ListView(padding: const EdgeInsets.all(20), children: [const Text('Стоимость доставки по весу', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: navy)), const SizedBox(height: 8), const Text('Тариф — 29,8 сомони за 1 кг', style: TextStyle(color: Colors.black54)), const SizedBox(height: 20), TextField(controller: weight, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Вес посылки', suffixText: 'кг', filled: true, fillColor: Colors.white)), const SizedBox(height: 22), Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Ориентировочно', style: TextStyle(color: Colors.white70)), const SizedBox(height: 7), Text('${value.toStringAsFixed(1)} сомони', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800))]))])); }
}

void message(BuildContext context, String title, String text) => showDialog<void>(context: context, builder: (_) => AlertDialog(title: Text(title), content: Text(text), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Понятно'))]));
