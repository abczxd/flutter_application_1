//Main2.dart (Кофейня с экранами)

import 'package:flutter/material.dart';

void main() {
  runApp(const CoffeeShopApp());
}

// Модель данных для позиции меню
class CoffeeItem {
  final String name;
  final String description;
  final double price;
  final IconData icon;

  const CoffeeItem({
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
  });
}

// Элемент корзины (позиция + количество)
class CartEntry {
  final CoffeeItem item;
  int quantity;

  CartEntry({required this.item, this.quantity = 1});
}

// Тестовые данные меню
const List<CoffeeItem> kMenuItems = [
  CoffeeItem(
    name: 'Капучино',
    description: 'Эспрессо с плотной молочной пенкой и лёгкой горчинкой.',
    price: 1200,
    icon: Icons.coffee,
  ),
  CoffeeItem(
    name: 'Латте Ваниль',
    description: 'Мягкий кофейный напиток с большим объёмом молока и ванилью.',
    price: 1400,
    icon: Icons.local_cafe,
  ),
  CoffeeItem(
    name: 'Американо',
    description: 'Двойной эспрессо, разбавленный горячей водой.',
    price: 950,
    icon: Icons.coffee_maker,
  ),
  CoffeeItem(
    name: 'Матча Латте',
    description: 'Японский зелёный чай матча на овсяном или обычном молоке.',
    price: 1550,
    icon: Icons.emoji_food_beverage,
  ),
  CoffeeItem(
    name: 'Круассан',
    description: 'Слоёная выпечка на сливочном масле с хрустящей корочкой.',
    price: 850,
    icon: Icons.bakery_dining,
  ),
  CoffeeItem(
    name: 'Чизкейк',
    description: 'Нежный десерт с ягодным соусом к утреннему кофе.',
    price: 1600,
    icon: Icons.cake,
  ),
];

class CoffeeShopApp extends StatefulWidget {
  const CoffeeShopApp({super.key});

  @override
  State<CoffeeShopApp> createState() => _CoffeeShopAppState();
}

class _CoffeeShopAppState extends State<CoffeeShopApp> {
  final List<CartEntry> _cart = [];

  void _addToCart(CoffeeItem item) {
    setState(() {
      final index = _cart.indexWhere((entry) => entry.item.name == item.name);
      if (index >= 0) {
        _cart[index].quantity++;
      } else {
        _cart.add(CartEntry(item: item));
      }
    });
  }

  void _changeQuantity(int index, int delta) {
    setState(() {
      final nextQty = _cart[index].quantity + delta;
      if (nextQty <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index].quantity = nextQty;
      }
    });
  }

  int get _totalCount =>
      _cart.fold(0, (sum, entry) => sum + entry.quantity);

  double get _totalPrice =>
      _cart.fold(0, (sum, entry) => sum + entry.item.price * entry.quantity);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кофейня',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      home: MenuScreen(
        items: kMenuItems,
        cartCount: _totalCount,
        onAddToCart: _addToCart,
        onOpenCart: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CartScreen(
                cart: _cart,
                totalPrice: _totalPrice,
                onChangeQuantity: _changeQuantity,
                onCartUpdated: () => setState(() {}),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Экран 1: Меню с GridView.builder
class MenuScreen extends StatelessWidget {
  final List<CoffeeItem> items;
  final int cartCount;
  final void Function(CoffeeItem) onAddToCart;
  final void Function(BuildContext) onOpenCart;

  const MenuScreen({
    super.key,
    required this.items,
    required this.cartCount,
    required this.onAddToCart,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Меню кофейни'),
        actions: [
          IconButton(
            onPressed: () => onOpenCart(context),
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ItemDetailsScreen(
                      item: item,
                      onAddToCart: () {
                        onAddToCart(item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${item.name} добавлен в заказ')),
                        );
                      },
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      child: Icon(item.icon, size: 28),
                    ),
                    Column(
                      children: [
                        Text(
                          item.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.price.toStringAsFixed(0)} ₸',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        onAddToCart(item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${item.name} добавлен в заказ')),
                        );
                      },
                      child: const Text('В заказ'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Экран 2: Детали позиции
class ItemDetailsScreen extends StatefulWidget {
  final CoffeeItem item;
  final VoidCallback onAddToCart;

  const ItemDetailsScreen({
    super.key,
    required this.item,
    required this.onAddToCart,
  });

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  String _selectedSize = 'M';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item.name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 56,
                child: Icon(widget.item.icon, size: 52),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.item.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(widget.item.description),
            const SizedBox(height: 20),
            const Text('Размер:'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'S', label: Text('S')),
                ButtonSegment(value: 'M', label: Text('M')),
                ButtonSegment(value: 'L', label: Text('L')),
              ],
              selected: {_selectedSize},
              onSelectionChanged: (value) {
                setState(() => _selectedSize = value.first);
              },
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onAddToCart();
                  Navigator.pop(context);
                },
                child: Text(
                  'Добавить ($_selectedSize) — ${widget.item.price.toStringAsFixed(0)} ₸',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Экран 3: Заказ с ListView.builder
class CartScreen extends StatefulWidget {
  final List<CartEntry> cart;
  final double totalPrice;
  final void Function(int index, int delta) onChangeQuantity;
  final VoidCallback onCartUpdated;

  const CartScreen({
    super.key,
    required this.cart,
    required this.totalPrice,
    required this.onChangeQuantity,
    required this.onCartUpdated,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double get _currentTotal =>
      widget.cart.fold(0, (sum, e) => sum + e.item.price * e.quantity);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ваш заказ')),
      body: widget.cart.isEmpty
          ? const Center(child: Text('Корзина пока пуста'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.cart.length,
                    itemBuilder: (context, index) {
                      final entry = widget.cart[index];
                      return ListTile(
                        leading: Icon(entry.item.icon),
                        title: Text(entry.item.name),
                        subtitle: Text(
                          '${entry.item.price.toStringAsFixed(0)} ₸ за шт.',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                widget.onChangeQuantity(index, -1);
                                widget.onCartUpdated();
                                setState(() {});
                              },
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${entry.quantity}'),
                            IconButton(
                              onPressed: () {
                                widget.onChangeQuantity(index, 1);
                                widget.onCartUpdated();
                                setState(() {});
                              },
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Итого: ${_currentTotal.toStringAsFixed(0)} ₸',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      FilledButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Заказ оформлен!')),
                          );
                        },
                        child: const Text('Оформить'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}