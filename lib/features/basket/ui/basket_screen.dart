import 'package:flutter/material.dart';

import '../../../core/widgets/api_content.dart';
import '../../checkout/ui/checkout_screen.dart';
import '../data/library_cart.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = LibraryCart.shared;
    return Scaffold(
      appBar: AppBar(
        title: Text(words(context, 'سلة الاستعارة', 'Borrowing cart')),
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          final items = cart.lines;
          if (items.isEmpty) {
            return Center(
              child: Text(words(context, 'السلة فاضية', 'Your cart is empty')),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              for (final line in items)
                ListTile(
                  title: Text(line.book.title),
                  subtitle: Text('${line.book.price} SYP'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => cart.decrease(line.book),
                        icon: const Icon(Icons.remove),
                      ),
                      Text('${line.quantity}'),
                      IconButton(
                        onPressed: () => cart.add(line.book),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
              Text(
                '${items.fold<num>(0, (total, line) => total + line.book.price * line.quantity)} SYP',
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    ),
                child: Text(words(context, 'كمّل الطلب', 'Checkout')),
              ),
            ],
          );
        },
      ),
    );
  }
}
