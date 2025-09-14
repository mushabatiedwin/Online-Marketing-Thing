import 'package:flutter/material.dart';

class QRScreen extends StatefulWidget {
  const QRScreen({super.key});

  @override
  State<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends State<QRScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _scannedCode = '';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Add listeners to text controllers to rebuild the generator tab's display
    // whenever the amount or description changes.
    _amountController.addListener(_updateGeneratorDisplay);
    _descriptionController.addListener(_updateGeneratorDisplay);
  }

  void _updateGeneratorDisplay() {
    // Calling setState here ensures that the SimulatedGeneratorTab, which uses
    // _amountController and _descriptionController, rebuilds to show updated data.
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.removeListener(_updateGeneratorDisplay);
    _descriptionController.removeListener(_updateGeneratorDisplay);
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showPaymentConfirmation(String qrData) {
    // Parse QR data (in a real app, this would be properly encrypted and formatted)
    double amount = 0.00;
    String descriptionInfo = 'No Description';
    String merchantInfo = 'Simulated Merchant'; // Hardcoded for this simulation

    final parts = qrData.split('|');
    if (parts.length >= 2 && parts[0] == 'PAYMENT') {
      try {
        amount = double.parse(parts[1]);
      } catch (e) {
        amount = 0.00; // Default to 0 if parsing fails
      }
      if (parts.length >= 3) {
        descriptionInfo = parts[2];
      }
    } else {
      // If the format doesn't match 'PAYMENT|amount|description|timestamp', treat as generic data.
      descriptionInfo = qrData;
      amount = 0.00; // No amount can be parsed from non-standard data
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Simulated Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: \$${amount.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('Merchant: $merchantInfo'),
            const SizedBox(height: 8),
            Text('Description: $descriptionInfo'),
            const SizedBox(height: 16),
            const Text('Would you like to proceed with this simulated payment?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Simulate payment processing
              Navigator.of(ctx).pop();
              _showPaymentSuccess();
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  void _showPaymentSuccess() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Simulated Payment Successful'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 64),
            SizedBox(height: 16),
            Text('Your simulated payment has been processed successfully!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Generates the string data that would be encoded in a QR code.
  String _generateQRData() {
    final amount = _amountController.text.isEmpty
        ? '0.00'
        : (double.tryParse(_amountController.text)?.toStringAsFixed(2) ?? '0.00');
    final description = _descriptionController.text.isEmpty
        ? 'No description'
        : _descriptionController.text;
    // In a real app, this would be properly formatted and encrypted,
    // potentially including a unique transaction ID or merchant details.
    return 'PAYMENT|$amount|$description|${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulated QR Payment'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Simulate Scan'),
            Tab(text: 'Simulate Generate'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SimulatedScannerTab(
            onScanComplete: (scannedData) {
              setState(() {
                _scannedCode = scannedData;
              });
              _showPaymentConfirmation(scannedData);
            },
            lastScannedCode: _scannedCode,
          ),
          SimulatedGeneratorTab(
            amountController: _amountController,
            descriptionController: _descriptionController,
            generateQrData: _generateQRData,
          ),
        ],
      ),
    );
  }
}

class SimulatedScannerTab extends StatefulWidget {
  final ValueChanged<String> onScanComplete;
  final String lastScannedCode;

  const SimulatedScannerTab({
    required this.onScanComplete,
    required this.lastScannedCode,
    super.key,
  });

  @override
  State<SimulatedScannerTab> createState() => _SimulatedScannerTabState();
}

class _SimulatedScannerTabState extends State<SimulatedScannerTab> {
  final TextEditingController _simulatedScanController = TextEditingController();

  @override
  void dispose() {
    _simulatedScanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _simulatedScanController,
            decoration: InputDecoration(
              labelText: 'Enter simulated QR code data',
              hintText: 'e.g., PAYMENT|10.50|Coffee',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () {
                  final simulatedData = _simulatedScanController.text;
                  if (simulatedData.isNotEmpty) {
                    widget.onScanComplete(simulatedData);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter some data to simulate scan.')),
                    );
                  }
                },
              ),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                widget.onScanComplete(value);
              }
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Simulate QR code scanning by entering data above and tapping the icon or pressing enter.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (widget.lastScannedCode.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Last Simulated Scan:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  SelectableText(
                    widget.lastScannedCode,
                    style: TextStyle(color: Colors.blueGrey[700]),
                  ),
                ],
              ),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}

class SimulatedGeneratorTab extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final String Function() generateQrData;

  const SimulatedGeneratorTab({
    required this.amountController,
    required this.descriptionController,
    required this.generateQrData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: amountController,
            decoration: const InputDecoration(
              labelText: 'Amount (\$)',
              prefixIcon: Icon(Icons.attach_money),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              prefixIcon: Icon(Icons.description),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  // Replaced deprecated withOpacity with direct alpha value
                  color: Colors.grey.withAlpha(51), // 0.2 * 255 = 51
                  spreadRadius: 2,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text('Simulated QR Code Data:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SelectableText(
                  generateQrData(), // Call the passed function to get the current QR data string
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.blueGrey),
                ),
                const SizedBox(height: 8),
                const Text('This is the data that would be encoded in a QR code.'),
                const SizedBox(height: 4),
                Text(
                  'Make sure to include amount for a valid payment string.',
                  style: TextStyle(color: Colors.red[400], fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'The data above is what would be contained in a generated QR code for payment.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulated QR Payment',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const QRScreen(),
    );
  }
}