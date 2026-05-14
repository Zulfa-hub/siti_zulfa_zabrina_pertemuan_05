import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';

class CartNotifier extends Notifier<List<CartItem>> {

  @override
  List<CartItem> build() {
    // State awal: 3 item kopi
    return [
      CartItem(id: '1', name: 'Kopi Arabika',
          price: 35000, imageUrl: '...', quantity: 2),
      CartItem(id: '2', name: 'Kopi Caffee Latte',
          price: 42000, imageUrl: '...', quantity: 2),
      CartItem(id: '3', name: 'Kopi Cappuccino',
          price: 38000, imageUrl: '...', quantity: 2),
    ];
  }

  void increment(String id) {
    state = [               // state = list baru (immutable update)
      for (final item in state)
        if (item.id == id)
          CartItem(id: item.id, name: item.name,
              price: item.price, imageUrl: item.imageUrl,
              quantity: item.quantity + 1)
        else item,
    ];
  }

  void decrement(String id) {
    state = [
      for (final item in state)
        if (item.id == id && item.quantity > 1)
          CartItem(id: item.id, name: item.name,
              price: item.price, imageUrl: item.imageUrl,
              quantity: item.quantity - 1)
        else item,
    ];
  }

  void removeItem(String id) {
    state = state.where((item) => item.id != id).toList();
  }
}

// Provider global — bisa diakses dari widget mana pun
final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

// Provider terpisah untuk total harga (efisien: hanya rebuild widget yang watch ini)
final totalCartPrice = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.subtotal);
});