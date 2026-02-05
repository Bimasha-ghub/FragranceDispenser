import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:payhere_mobilesdk_flutter/payhere_mobilesdk_flutter.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/scent_model.dart';
import '../../models/location_model.dart';
import '../../services/payhere_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_indicator.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _numberOfPuffsController = TextEditingController(text: '1');
  int _numberOfPuffs = 1;
  
  @override
  void dispose() {
    _numberOfPuffsController.dispose();
    super.dispose();
  }

  String _generateOrderId() {
    return 'ORDER_${DateTime.now().millisecondsSinceEpoch}';
  }

  void _startPayHerePayment(ScentModel scent, LocationModel location) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;
    
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to make a purchase'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if running on web - PayHere SDK only works on mobile
    if (kIsWeb) {
      _showWebPaymentFallback(scent, location);
      return;
    }

    final totalAmount = _numberOfPuffs * scent.pricePerPuff;
    final orderId = _generateOrderId();
    
    // Split user name into first and last name
    final nameParts = currentUser.userName.split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : 'Customer';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    // Create PayHere payment object using the config
    Map paymentObject = PayHereConfig.createPaymentObject(
      orderId: orderId,
      itemDescription: "${scent.name} - $_numberOfPuffs puff(s)",
      amount: totalAmount,
      currency: "USD",
      firstName: firstName,
      lastName: lastName,
      email: currentUser.email,
      phone: "",
      address: "N/A",
      city: "Colombo",
      country: "Sri Lanka",
    );

    // Start PayHere payment
    PayHere.startPayment(
      paymentObject,
      (paymentId) {
        // Payment Success
        debugPrint("PayHere Payment Success. Payment Id: $paymentId");
        _onPaymentSuccess(scent, location, paymentId, orderId);
      },
      (error) {
        // Payment Error
        debugPrint("PayHere Payment Error: $error");
        _onPaymentError(error);
      },
      () {
        // Payment Dismissed
        debugPrint("PayHere Payment Dismissed");
        _onPaymentDismissed();
      },
    );
  }

  // Web fallback - Demo payment for testing on web
  void _showWebPaymentFallback(ScentModel scent, LocationModel location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange),
            SizedBox(width: 8),
            Text('Web Platform'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PayHere payment is only available on Android/iOS devices.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'For testing purposes, you can simulate a successful payment:',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Scent: ${scent.name}'),
                  Text('Puffs: $_numberOfPuffs'),
                  Text('Total: \$${(_numberOfPuffs * scent.pricePerPuff).toStringAsFixed(2)}'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Simulate successful payment for web testing
              final orderId = _generateOrderId();
              _onPaymentSuccess(scent, location, 'WEB_TEST_${DateTime.now().millisecondsSinceEpoch}', orderId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simulate Payment'),
          ),
        ],
      ),
    );
  }
  Future<void> _onPaymentSuccess(ScentModel scent, LocationModel location, String paymentId, String orderId) async {
    if (!mounted) return;

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const OverlayLoadingIndicator(message: 'Completing purchase...'),
    );

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final transaction = await userProvider.processPurchase(
      scentId: scent.scentId,
      scentName: scent.name,
      locationName: location.locationName,
      numberOfPuffs: _numberOfPuffs,
      pricePerPuff: scent.pricePerPuff,
      slotNumber: scent.slotNumber,
      paymentId: paymentId,
      orderId: orderId,
    );

    if (mounted) Navigator.pop(context); // Close loading

    if (transaction != null && mounted) {
      // Generate and share invoice
      await userProvider.generateAndShareInvoice(transaction);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment successful! ID: $paymentId'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Navigate to history
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/history',
          (route) => route.settings.name == '/home',
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment recorded but failed to save transaction.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _onPaymentError(String error) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment failed: $error'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _onPaymentDismissed() {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment cancelled'),
        backgroundColor: Colors.grey,
      ),
    );
  }

  void _showPaymentDialog(ScentModel scent, LocationModel location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment Summary:'),
            const SizedBox(height: 8),
            Text('Scent: ${scent.name}'),
            Text('Puffs: $_numberOfPuffs'),
            Text('Price per Puff: \$${scent.pricePerPuff.toStringAsFixed(2)}'),
            const Divider(),
            Text(
              'Total: \$${(_numberOfPuffs * scent.pricePerPuff).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.payment, size: 20, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Secure payment via PayHere',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Sandbox mode - Use test cards',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startPayHerePayment(scent, location);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Pay Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final scent = args['scent'] as ScentModel;
    final location = args['location'] as LocationModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Scent Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                scent.photoUrl,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 250,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 64),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Scent Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scent.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.business, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          scent.brand,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          location.locationName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Price per Puff:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '\$${scent.pricePerPuff.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Number of Puffs Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Number of Puffs',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (_numberOfPuffs > 1) {
                              setState(() {
                                _numberOfPuffs--;
                                _numberOfPuffsController.text = _numberOfPuffs.toString();
                              });
                            }
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                          iconSize: 36,
                          color: Theme.of(context).primaryColor,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _numberOfPuffsController,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(vertical: 16),
                            ),
                            onChanged: (value) {
                              final puffs = int.tryParse(value);
                              if (puffs != null && puffs >= 1 && puffs <= 100) {
                                setState(() => _numberOfPuffs = puffs);
                              }
                            },
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (_numberOfPuffs < 100) {
                              setState(() {
                                _numberOfPuffs++;
                                _numberOfPuffsController.text = _numberOfPuffs.toString();
                              });
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline),
                          iconSize: 36,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Min: 1, Max: 100',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Total Price
            Card(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount:',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '\$${(_numberOfPuffs * scent.pricePerPuff).toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Proceed to Payment Button
            CustomButton(
              text: 'Proceed to Payment',
              icon: Icons.payment,
              onPressed: () => _showPaymentDialog(scent, location),
              height: 60,
            ),
          ],
        ),
      ),
    );
  }
}
