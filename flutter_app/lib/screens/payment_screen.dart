import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../providers/data_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  String _paymentMethod = 'cash';
  double _gpayAmount = 0;
  double _cashAmount = 0;
  String _creditorName = '';
  double _creditorPaidAmount = 0;
  double _creditorBalanceAmount = 0;
  List<Map<String, dynamic>> _extras = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _extraFields = [
    {'name': 'extras', 'amount': 0.0},
    {'name': 'cooldrinks', 'amount': 0.0},
    {'name': 'chocolate', 'amount': 0.0},
  ];

  @override
  void initState() {
    super.initState();
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    _cashAmount = cartProvider.totalAmount;
  }

  void _addExtraField() {
    setState(() {
      _extraFields.add({'name': '', 'amount': 0.0});
    });
  }

  void _updateExtra(int index, String field, dynamic value) {
    setState(() {
      _extraFields[index][field] = value;
    });
  }

  double get _totalAmount {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    double total = cartProvider.totalAmount;
    for (var extra in _extraFields) {
      total += (extra['amount'] as num?)?.toDouble() ?? 0;
    }
    return total;
  }

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final dataProvider = Provider.of<DataProvider>(context, listen: false);

      final now = DateTime.now();
      final transactionData = {
        'items': cartProvider.items.map((item) => {
          'id': item.id,
          'name': item.name,
          'price': item.price,
          'quantity': item.quantity,
        }).toList(),
        'totalAmount': _totalAmount.toStringAsFixed(2),
        'paymentMethod': _paymentMethod,
        'billerName': 'Staff', // You can customize this
        'extras': _extraFields.where((extra) => extra['name'].toString().isNotEmpty).toList(),
        'date': DateFormat('yyyy-MM-dd').format(now),
        'dayName': DateFormat('EEEE').format(now),
        'time': DateFormat('hh:mm a').format(now),
      };

      if (_paymentMethod == 'split') {
        transactionData['splitPayment'] = {
          'gpayAmount': _gpayAmount,
          'cashAmount': _cashAmount,
        };
      } else if (_paymentMethod == 'creditor') {
        transactionData['creditor'] = {
          'name': _creditorName,
          'totalAmount': _totalAmount,
          'paidAmount': _creditorPaidAmount,
          'balanceAmount': _creditorBalanceAmount,
        };
      }

      await dataProvider.createTransaction(transactionData);

      cartProvider.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment processed successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Order Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...cartProvider.items.map((item) => ListTile(
                      title: Text(item.name),
                      subtitle: Text('₹${item.price} x ${item.quantity}'),
                      trailing: Text('₹${item.totalPrice}'),
                    )),
                    const Divider(),
                    ListTile(
                      title: const Text('Subtotal'),
                      trailing: Text('₹${cartProvider.totalAmount}'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Extras
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Extras',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ..._extraFields.map((extra) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: extra['name'],
                              decoration: const InputDecoration(
                                labelText: 'Item name',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) => _updateExtra(
                                _extraFields.indexOf(extra),
                                'name',
                                value,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 100,
                            child: TextFormField(
                              initialValue: extra['amount'].toString(),
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) => _updateExtra(
                                _extraFields.indexOf(extra),
                                'amount',
                                double.tryParse(value) ?? 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                    ElevatedButton(
                      onPressed: _addExtraField,
                      child: const Text('Add Extra Item'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Payment Method
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Method',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _paymentMethod,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'cash', child: Text('Cash')),
                        DropdownMenuItem(value: 'gpay', child: Text('GPay')),
                        DropdownMenuItem(value: 'split', child: Text('Cash + GPay')),
                        DropdownMenuItem(value: 'creditor', child: Text('Creditor')),
                      ],
                      onChanged: (value) {
                        setState(() => _paymentMethod = value!);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Split Payment Fields
                    if (_paymentMethod == 'split') ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'GPay Amount',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                _gpayAmount = double.tryParse(value) ?? 0;
                                _cashAmount = _totalAmount - _gpayAmount;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Cash Amount',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              controller: TextEditingController(text: _cashAmount.toString()),
                              readOnly: true,
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Creditor Fields
                    if (_paymentMethod == 'creditor') ...[
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Creditor Name',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => _creditorName = value,
                        validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Paid Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          _creditorPaidAmount = double.tryParse(value) ?? 0;
                          _creditorBalanceAmount = _totalAmount - _creditorPaidAmount;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Balance Amount',
                          border: OutlineInputBorder(),
                        ),
                        controller: TextEditingController(text: _creditorBalanceAmount.toString()),
                        readOnly: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Total
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹${_totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _isLoading ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Complete Payment'),
            ),
          ],
        ),
      ),
    );
  }
}