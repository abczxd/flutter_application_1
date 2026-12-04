import 'dart:io';

enum PizzaSize {
  small('Маленькая', 0),
  medium('Средняя', 800),
  large('Большая', 1500);

  final String label;
  final int surcharge;

  const PizzaSize(this.label, this.surcharge);

  int applyToBasePrice(int basePrice) => basePrice + surcharge;
}

class Topping {
  final String name;
  final int price;

  const Topping(this.name, this.price);
}

abstract class Pizza {
  final String name;
  final int basePrice;
  final PizzaSize size;
  final List<Topping> toppings;

  Pizza({
    required this.name,
    required this.basePrice,
    required this.size,
    List<Topping>? toppings,
  }) : toppings = List.unmodifiable(toppings ?? const []);

  String getDescription();

  int getPrice() {
    final toppingsPrice = toppings.fold<int>(0, (sum, t) => sum + t.price);
    return size.applyToBasePrice(basePrice) + toppingsPrice;
  }
}

class MargheritaPizza extends Pizza {
  MargheritaPizza({required super.size, super.toppings})
      : super(name: 'Маргарита', basePrice: 2200);

  @override
  String getDescription() => 'Классическая пицца с томатным соусом и моцареллой';
}

class PepperoniPizza extends Pizza {
  PepperoniPizza({required super.size, super.toppings})
      : super(name: 'Пепперони', basePrice: 2700);

  @override
  String getDescription() => 'Пицца с острой пепперони, моцареллой и томатами';
}

class FourCheesePizza extends Pizza {
  FourCheesePizza({required super.size, super.toppings})
      : super(name: 'Четыре сыра', basePrice: 2900);

  @override
  String getDescription() => 'Сливочная пицца с миксом благородных сыров';
}

class Order {
  final List<Pizza> _items = [];

  void addPizza(Pizza pizza) {
    _items.add(pizza);
  }

  List<Pizza> getItems() => List.unmodifiable(_items);

  int getSubtotal() {
    return _items.fold<int>(0, (sum, pizza) => sum + pizza.getPrice());
  }

  int getDiscountAmount(String? promoCode) {
    if (promoCode == null) return 0;
    final normalized = promoCode.trim().toUpperCase();
    if (normalized.isEmpty) return 0;

    const promoDiscounts = <String, double>{
      'PIZZA10': 0.10,
      'PIZZA20': 0.20,
    };

    final discountRate = promoDiscounts[normalized];
    if (discountRate == null) return 0;

    return (getSubtotal() * discountRate).round();
  }

  int getTotal(String? promoCode) {
    final subtotal = getSubtotal();
    final discount = getDiscountAmount(promoCode);
    final total = subtotal - discount;
    return total < 0 ? 0 : total;
  }

  void printReceipt({
    required String? promoCode,
    required PaymentMethod paymentMethod,
  }) {
    final subtotal = getSubtotal();
    final discount = getDiscountAmount(promoCode);
    final total = getTotal(promoCode);

    print('\n========== ЧЕК ПИЦЦЕРИИ ==========');
    if (_items.isEmpty) {
      print('Заказ пуст.');
    } else {
      for (var i = 0; i < _items.length; i++) {
        final pizza = _items[i];
        final toppingsText = pizza.toppings.isEmpty
            ? 'без добавок'
            : pizza.toppings.map((t) => '${t.name} (+${t.price})').join(', ');
        print('${i + 1}. ${pizza.name} [${pizza.size.label}] — ${pizza.getPrice()}');
        print('   ${pizza.getDescription()}');
        print('   Добавки: $toppingsText');
      }
    }

    print('----------------------------------');
    print('Сумма без скидки: $subtotal');
    if (promoCode != null && promoCode.trim().isNotEmpty) {
      print('Промокод: ${promoCode.trim().toUpperCase()} (скидка: -$discount)');
    } else {
      print('Промокод: отсутствует (скидка: 0)');
    }
    print('К оплате: $total');
    print('Способ оплаты: ${paymentMethod.title}');
    print('==================================\n');
  }
}

abstract class PaymentMethod {
  String get title;
  void pay(int amount);
}

class CardPayment implements PaymentMethod {
  @override
  String get title => 'Банковская карта';

  @override
  void pay(int amount) {
    print('Оплата картой на сумму $amount прошла успешно.');
  }
}

class CashPayment implements PaymentMethod {
  final int cashReceived;

  CashPayment(this.cashReceived);

  @override
  String get title => 'Наличные';

  @override
  void pay(int amount) {
    if (cashReceived < amount) {
      print('Недостаточно наличных: внесено $cashReceived, требуется $amount.');
      return;
    }
    final change = cashReceived - amount;
    print('Оплата наличными на сумму $amount принята. Сдача: $change.');
  }
}

const List<Topping> availableToppings = [
  Topping('Дополнительный сыр', 350),
  Topping('Халапеньо', 250),
  Topping('Грибы', 300),
  Topping('Бекон', 450),
];

String? _readLineSafe() => stdin.readLineSync();

int _readChoice(String prompt, int min, int max) {
  while (true) {
    stdout.write(prompt);
    final raw = _readLineSafe()?.trim();
    final value = int.tryParse(raw ?? '');
    if (value != null && value >= min && value <= max) {
      return value;
    }
    print('Введите число от $min до $max.');
  }
}

PizzaSize _chooseSize() {
  print('Выберите размер:');
  for (var i = 0; i < PizzaSize.values.length; i++) {
    final s = PizzaSize.values[i];
    print('${i + 1}. ${s.label} (+${s.surcharge})');
  }
  final choice = _readChoice('Ваш выбор: ', 1, PizzaSize.values.length);
  return PizzaSize.values[choice - 1];
}

List<Topping> _chooseToppings() {
  final selected = <Topping>[];
  while (true) {
    print('Добавки (текущих: ${selected.length}):');
    for (var i = 0; i < availableToppings.length; i++) {
      final t = availableToppings[i];
      print('${i + 1}. ${t.name} (+${t.price})');
    }
    print('0. Завершить выбор добавок');
    final choice = _readChoice('Ваш выбор: ', 0, availableToppings.length);
    if (choice == 0) break;
    selected.add(availableToppings[choice - 1]);
  }
  return selected;
}

Pizza _buildPizza() {
  print('\nВыберите пиццу:');
  print('1. Маргарита (базовая 2200)');
  print('2. Пепперони (базовая 2700)');
  print('3. Четыре сыра (базовая 2900)');
  final pizzaChoice = _readChoice('Ваш выбор: ', 1, 3);

  final size = _chooseSize();
  final toppings = _chooseToppings();

  switch (pizzaChoice) {
    case 1:
      return MargheritaPizza(size: size, toppings: toppings);
    case 2:
      return PepperoniPizza(size: size, toppings: toppings);
    case 3:
    default:
      return FourCheesePizza(size: size, toppings: toppings);
  }
}

String? _readPromoCode() {
  stdout.write('Введите промокод (или нажмите Enter, если его нет): ');
  final input = _readLineSafe()?.trim();
  if (input == null || input.isEmpty) {
    return null;
  }
  return input;
}

PaymentMethod _choosePaymentMethod(int totalAmount) {
  print('Выберите способ оплаты:');
  print('1. Карта');
  print('2. Наличные');
  final choice = _readChoice('Ваш выбор: ', 1, 2);

  if (choice == 1) {
    return CardPayment();
  }

  final cash = _readChoice(
    'Введите сумму наличных (к оплате $totalAmount): ',
    0,
    100000000,
  );
  return CashPayment(cash);
}

void main() {
  final order = Order();

  while (true) {
    final pizza = _buildPizza();
    order.addPizza(pizza);

    final more = _readChoice(
      'Добавить ещё одну пиццу? (1 — да, 2 — перейти к оплате): ',
      1,
      2,
    );
    if (more == 2) break;
  }

  final promoCode = _readPromoCode();
  final totalToPay = order.getTotal(promoCode);
  final paymentMethod = _choosePaymentMethod(totalToPay);

  paymentMethod.pay(totalToPay);
  order.printReceipt(promoCode: promoCode, paymentMethod: paymentMethod);
}