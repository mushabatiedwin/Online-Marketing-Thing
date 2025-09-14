import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async'; // Required for Future.delayed in ChatScreen

// Data Models
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl = 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
  });
}

class Transaction {
  final String id;
  final String description;
  final double amount;
  final DateTime date;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
  });
}

class Order {
  final String id;
  final List<Product> items;
  final double totalAmount;
  final DateTime orderDate;

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.orderDate,
  });
}

class ChatMessage {
  final String text;
  final bool isUserMessage;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUserMessage,
    required this.timestamp,
  });
}

// Providers
class CartProvider extends ChangeNotifier {
  final List<Product> _cartItems = [];

  List<Product> get cartItems => List.unmodifiable(_cartItems);

  double get totalPrice {
    return _cartItems.fold(0.0, (sum, item) => sum + item.price);
  }

  void addItem(Product product) {
    _cartItems.add(product);
    notifyListeners();
  }

  void removeItem(Product product) {
    _cartItems.remove(product);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

class BudgetProvider extends ChangeNotifier {
  double _totalBudget = 1000.0; // Initial budget
  final List<Transaction> _transactions = [];
  double _currentBalance = 0.0;

  BudgetProvider() {
    // Initialize with a starting deposit to make the balance non-zero from start
    _transactions.add(Transaction(
        id: 't-initial',
        description: 'Initial Fund',
        amount: _totalBudget,
        date: DateTime.now().subtract(const Duration(days: 30))));
    _currentBalance = _calculateCurrentBalance();
  }

  double get totalBudget => _totalBudget;
  double get currentBalance => _currentBalance;
  List<Transaction> get transactions => List.unmodifiable(_transactions);

  void setBudget(double amount) {
    if (amount >= 0) {
      _totalBudget = amount;
      _currentBalance = _calculateCurrentBalance(); // Recalculate based on new budget
      notifyListeners();
    }
  }

  void addTransaction(String description, double amount) {
    final newTransaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: description,
      amount: amount,
      date: DateTime.now(),
    );
    _transactions.add(newTransaction);
    _currentBalance = _calculateCurrentBalance();
    notifyListeners();
  }

  double _calculateCurrentBalance() {
    // Sum transactions (includes initial fund)
    double transactionSum = _transactions.fold(0.0, (sum, t) => sum + t.amount);
    return transactionSum;
  }
}

class OrdersProvider extends ChangeNotifier {
  final List<Order> _pastOrders = [];

  List<Order> get pastOrders => List.unmodifiable(_pastOrders);

  void addOrder(Order order) {
    _pastOrders.add(order);
    notifyListeners();
  }
}

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [
    ChatMessage(text: "Hello! How can I help you today?", isUserMessage: false, timestamp: DateTime.now().subtract(const Duration(minutes: 5))),
    ChatMessage(text: "I need some information about the marketplace.", isUserMessage: true, timestamp: DateTime.now().subtract(const Duration(minutes: 4))),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void addMessage(String text, {required bool isUserMessage}) {
    _messages.add(ChatMessage(text: text, isUserMessage: isUserMessage, timestamp: DateTime.now()));
    notifyListeners();
  }
}

// Screens
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kim, Joe & Eds thing')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 24),
              Text(
                'Your personalized AI-powered platform.',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Navigate through the bottom bar to explore our features: Chat, Marketplace, Budget management, QR Pay, and Order history.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  // In a real app, this might navigate to a specific feature or tutorial
                },
                icon: const Icon(Icons.explore),
                label: const Text('Start Exploring'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final userMessage = _messageController.text.trim();
      chatProvider.addMessage(userMessage, isUserMessage: true);
      _messageController.clear();

      // Scroll to bottom after sending message
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });

      // Simulate an AI response after a short delay
      Future.delayed(const Duration(seconds: 1), () {
        chatProvider.addMessage("Thank you for your message. How else can I assist?", isUserMessage: false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Chat Assistant')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8.0),
                  itemCount: chatProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatProvider.messages[index];
                    return Align(
                      alignment: message.isUserMessage ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        padding: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          color: message.isUserMessage ? Colors.blue[100] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        child: Text(message.text),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Enter your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  final List<Product> _availableProducts = const [
    Product(
      id: 'p1',
      name: 'Smart Home Hub',
      description: 'Central control for all your smart devices.',
      price: 129.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
    Product(
      id: 'p2',
      name: 'AI Robot Vacuum',
      description: 'Intelligent cleaning with obstacle avoidance.',
      price: 299.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
    Product(
      id: 'p3',
      name: 'Wireless Earbuds Pro',
      description: 'Premium sound and noise cancellation.',
      price: 89.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
    Product(
      id: 'p4',
      name: 'Smart Security Camera',
      description: '24/7 surveillance with motion detection.',
      price: 79.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
    Product(
      id: 'p5',
      name: 'Portable Power Bank',
      description: 'High capacity power bank for on-the-go charging.',
      price: 39.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
    Product(
      id: 'p6',
      name: 'Ergonomic Desk Chair',
      description: 'Comfortable and supportive for long hours of work.',
      price: 199.99,
      imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Marketplace'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {
                  _showCartDialog(context, cartProvider);
                },
              ),
              if (cartProvider.cartItems.isNotEmpty)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${cartProvider.cartItems.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.75, // Adjust as needed to prevent overflow
        ),
        itemCount: _availableProducts.length,
        itemBuilder: (context, index) {
          final product = _availableProducts[index];
          return Card(
            elevation: 4.0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(10.0)),
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 14.0,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      ElevatedButton.icon(
                        onPressed: () {
                          cartProvider.addItem(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart!'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('Add to Cart'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 36), // full width button
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCartDialog(BuildContext context, CartProvider cartProvider) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Your Cart'),
          content: Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.cartItems.isEmpty) {
                return const Text('Your cart is empty.');
              }
              return SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: cart.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cart.cartItems[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(item.imageUrl),
                        // MUST be a void callback; previously returned a widget
                        onBackgroundImageError: (exception, stackTrace) {},
                      ),
                      title: Text(item.name),
                      subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          cart.removeItem(item);
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Continue Shopping'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            ElevatedButton(
              onPressed: cartProvider.cartItems.isEmpty
                  ? null
                  : () {
                      _processCheckout(dialogContext, cartProvider);
                    },
              child: Text('Checkout (\$${cartProvider.totalPrice.toStringAsFixed(2)})'),
            ),
          ],
        );
      },
    );
  }

  void _processCheckout(BuildContext dialogContext, CartProvider cartProvider) {
    final ordersProvider = Provider.of<OrdersProvider>(dialogContext, listen: false);
    final budgetProvider = Provider.of<BudgetProvider>(dialogContext, listen: false);

    if (cartProvider.cartItems.isNotEmpty) {
      final total = cartProvider.totalPrice;

      if (budgetProvider.currentBalance >= total) {
        final newOrder = Order(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          items: List.from(cartProvider.cartItems), // Create a copy of the list
          totalAmount: total,
          orderDate: DateTime.now(),
        );
        ordersProvider.addOrder(newOrder);
        budgetProvider.addTransaction('Marketplace Purchase: ${newOrder.id}', -total); // Subtract from budget
        cartProvider.clearCart();
        Navigator.of(dialogContext).pop(); // Close the dialog
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Purchase successful!')),
        );
      } else {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Insufficient funds in your budget!')),
        );
      }
    }
  }
}

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final TextEditingController amountController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Management')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance:',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${budgetProvider.currentBalance.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: budgetProvider.currentBalance >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              'Add/Subtract Transaction:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (\$)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final amountText = amountController.text;
                      final description = descriptionController.text;
                      if (amountText.isNotEmpty && double.tryParse(amountText) != null && description.isNotEmpty) {
                        final amount = double.parse(amountText);
                        budgetProvider.addTransaction(description, amount);
                        amountController.clear();
                        descriptionController.clear();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid description and amount.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.add_circle),
                    label: const Text('Add Income'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green[400]),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final amountText = amountController.text;
                      final description = descriptionController.text;
                      if (amountText.isNotEmpty && double.tryParse(amountText) != null && description.isNotEmpty) {
                        final amount = double.parse(amountText);
                        budgetProvider.addTransaction(description, -amount); // Subtract amount
                        amountController.clear();
                        descriptionController.clear();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid description and amount.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.remove_circle),
                    label: const Text('Add Expense'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red[400]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Transaction History:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: budgetProvider.transactions.isEmpty
                  ? const Center(child: Text('No transactions yet.'))
                  : ListView.builder(
                      itemCount: budgetProvider.transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = budgetProvider.transactions[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: ListTile(
                            leading: Icon(
                              transaction.amount > 0 ? Icons.arrow_circle_up : Icons.arrow_circle_down,
                              color: transaction.amount > 0 ? Colors.green : Colors.red,
                            ),
                            title: Text(transaction.description),
                            subtitle: Text(transaction.date.toLocal().toString().split(' ')[0]),
                            trailing: Text(
                              '${transaction.amount > 0 ? '+' : ''}\$${transaction.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: transaction.amount > 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class QrPayScreen extends StatelessWidget {
  const QrPayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Pay')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 120,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 30),
              Text(
                'Scan to Pay or Receive',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Easily make payments or receive funds by scanning QR codes. Fast, secure, and convenient.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Scanning QR code (simulated)...')),
                  );
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text('Open QR Scanner'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: Colors.deepPurpleAccent,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generating QR code (simulated)...')),
                  );
                },
                icon: const Icon(Icons.qr_code),
                label: const Text('Show My QR Code'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  side: const BorderSide(color: Colors.deepPurpleAccent),
                  foregroundColor: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ordersProvider = Provider.of<OrdersProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: ordersProvider.pastOrders.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No past orders yet.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    'Make a purchase in the Marketplace to see it here!',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: ordersProvider.pastOrders.length,
              itemBuilder: (context, index) {
                final order = ordersProvider.pastOrders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order ID: ${order.id}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Order Date: ${order.orderDate.toLocal().toString().split('.')[0]}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const Divider(),
                        ...order.items.map<Widget>((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(fontSize: 14.0),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text('\$${item.price.toStringAsFixed(2)}'),
                                ],
                              ),
                            )),
                        const Divider(),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Total: \$${order.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0, color: Colors.deepPurple),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// Main Application
class AIPlatformApp extends StatefulWidget {
  const AIPlatformApp({super.key});

  @override
  State<AIPlatformApp> createState() => _AIPlatformAppState();
}

class _AIPlatformAppState extends State<AIPlatformApp> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    ChatScreen(),
    MarketplaceScreen(),
    BudgetScreen(),
    QrPayScreen(),
    OrdersScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.store_outlined),
            activeIcon: Icon(Icons.store),
            label: 'Marketplace',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            activeIcon: Icon(Icons.qr_code_scanner), // No filled icon for scanner usually
            label: 'QR Pay',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Ensures all labels are visible
        showUnselectedLabels: true,
      ),
    );
  }
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<CartProvider>(
          create: (context) => CartProvider(),
        ),
        ChangeNotifierProvider<BudgetProvider>(
          create: (context) => BudgetProvider(),
        ),
        ChangeNotifierProvider<OrdersProvider>(
          create: (context) => OrdersProvider(),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (context) => ChatProvider(),
        ),
      ],
      builder: (context, child) {
        return MaterialApp(
          title: 'AI Platform',
          theme: ThemeData(
            primarySwatch: Colors.deepPurple,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              centerTitle: true,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
            // <-- FIXED: use CardThemeData (new Material API expects CardThemeData)
            cardTheme: const CardThemeData(
              elevation: 4,
              margin: EdgeInsets.all(8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            // Apply Google Fonts safely without relying on Theme.of(context) here
            textTheme: GoogleFonts.latoTextTheme().copyWith(
              displaySmall: GoogleFonts.oswald(fontWeight: FontWeight.bold),
              headlineMedium: GoogleFonts.oswald(),
              headlineSmall: GoogleFonts.oswald(),
              titleLarge: GoogleFonts.sourceSans3(fontWeight: FontWeight.bold),
              titleMedium: GoogleFonts.sourceSans3(fontWeight: FontWeight.w600),
            ),
          ),
          home: const AIPlatformApp(),
          debugShowCheckedModeBanner: false,
        );
      },
    ),
  );
}

