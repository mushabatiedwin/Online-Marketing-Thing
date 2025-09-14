import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Active Orders'),
              Tab(text: 'Past Orders'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(status: 'pending'),
            _OrderList(status: 'delivered'),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final String status;

  const _OrderList({required this.status});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrdersProvider>(
      builder: (ctx, ordersProvider, child) {
        final orders = ordersProvider.getOrdersByStatus(status);

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == 'pending' ? Icons.pending_actions : Icons.inventory_2,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  status == 'pending'
                      ? 'No active orders'
                      : 'No past orders',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (ctx, i) => Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    'Order #${orders[i].id.substring(0, 8)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(orders[i].dateTime),
                  ),
                  trailing: Text(
                    '\$${orders[i].amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders[i].products.length,
                  itemBuilder: (ctx, j) => ListTile(
                    dense: true,
                    title: Text(orders[i].products[j].title),
                    trailing: Text(
                      '${orders[i].products[j].quantity}x \$${orders[i].products[j].price.toStringAsFixed(2)}',
                    ),
                  ),
                ),
                if (status == 'pending') _buildOrderStatus(orders[i]),
                if (status == 'delivered') _buildReviewButton(context, orders[i]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderStatus(OrderItem order) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Status',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: 0.5, // This would be dynamic in a real app
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Order Placed'),
              Text(
                'Estimated Delivery: ${DateFormat('MMM dd').format(DateTime.now().add(const Duration(days: 3)))}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewButton(BuildContext context, OrderItem order) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton.icon(
        onPressed: () {
          // Show review dialog
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Write a Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_border, size: 32),
                      Icon(Icons.star_border, size: 32),
                      Icon(Icons.star_border, size: 32),
                      Icon(Icons.star_border, size: 32),
                      Icon(Icons.star_border, size: 32),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Share your experience...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // Submit review
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Review submitted successfully!'),
                      ),
                    );
                  },
                  child: const Text('Submit'),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.rate_review),
        label: const Text('Write a Review'),
      ),
    );
  }
}