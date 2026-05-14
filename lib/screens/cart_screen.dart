import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_providers.dart';
import '../models/cart_item.dart';

// ============================================================
// CART SCREEN — layar utama aplikasi
// ConsumerWidget agar bisa membaca Riverpod provider
// ============================================================
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Shopping Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {},
          ),
        ],
      ),
      // SafeArea: konten tidak tertutup notch/navigation bar
      body: SafeArea(
        // LayoutBuilder = "otak responsif"
        // Membaca maxWidth dari parent widget
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Lebih dari 600px → tampilan Tablet
            // 600px ke bawah → tampilan Mobile
            if (constraints.maxWidth > 600) {
              return _buildTabletLayout(ref);
            } else {
              return _buildMobileLayout(ref);
            }
          },
        ),
      ),
    );
  }

  // ============================================================
  // LAYOUT MOBILE: vertikal, checkout di bawah
  // ============================================================
  Widget _buildMobileLayout(WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(totalCartPrice);

    return Column(
      children: [
        Expanded(
          child: _CartItemList(items: items, ref: ref),
        ),
        _CheckoutPanel(total: total, isMobile: true),
      ],
    );
  }

  // ============================================================
  // LAYOUT TABLET: berdampingan, kiri list - kanan checkout
  // ============================================================
  Widget _buildTabletLayout(WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(totalCartPrice);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 60% lebar layar untuk daftar item
        Expanded(
          flex: 6,
          child: _CartItemList(items: items, ref: ref),
        ),
        const VerticalDivider(width: 1, color: Colors.white24),
        // 40% lebar layar untuk panel checkout
        Expanded(
          flex: 4,
          child: _CheckoutPanel(total: total, isMobile: false),
        ),
      ],
    );
  }
}

// ============================================================
// WIDGET: Daftar Item Keranjang
// ============================================================
class _CartItemList extends StatelessWidget {
  final List<CartItem> items;
  final WidgetRef ref;

  const _CartItemList({required this.items, required this.ref});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'Keranjang kosong',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _CartItemCard(item: items[index], ref: ref);
      },
    );
  }
}

// ============================================================
// WIDGET: Kartu satu item
// ============================================================
class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final WidgetRef ref;

  const _CartItemCard({required this.item, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF253048),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Gambar produk
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.imageUrl,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 70,
                    height: 70,
                    color: const Color(0xFF4E342E),
                    child: const Icon(Icons.coffee, color: Colors.white54),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            // Nama dan harga
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatHarga(item.price)}',
                    style: const TextStyle(
                      color: Color(0xFF64B5F6),
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Subtotal: Rp ${_formatHarga(item.subtotal)}',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Tombol + dan -
            Row(
              children: [
                _CircleIconButton(
                  icon: Icons.remove,
                  onPressed: () =>
                      ref.read(cartProvider.notifier).decrement(item.id),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _CircleIconButton(
                  icon: Icons.add,
                  onPressed: () =>
                      ref.read(cartProvider.notifier).increment(item.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatHarga(double harga) {
    return harga.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
    );
  }
}

// ============================================================
// WIDGET: Tombol bulat + dan -
// ============================================================
class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _CircleIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFF1A237E),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

// ============================================================
// WIDGET: Panel Checkout
// isMobile = true  → tampil di bawah layar (mobile)
// isMobile = false → tampil di kolom kanan (tablet)
// ============================================================
class _CheckoutPanel extends StatelessWidget {
  final double total;
  final bool isMobile;

  const _CheckoutPanel({required this.total, required this.isMobile});

  String _formatHarga(double harga) {
    return harga.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF253048),
        borderRadius: isMobile
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : BorderRadius.zero,
      ),
      child: Column(
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul "Checkout" hanya muncul di tampilan tablet
          if (!isMobile) ...[
            const Text(
              'Checkout',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white24),
            const SizedBox(height: 12),
          ],
          // Baris total harga
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                'Rp ${_formatHarga(total)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Tombol Checkout
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Checkout berhasil! Terima kasih 🎉'),
                    backgroundColor: Color(0xFF1A237E),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}