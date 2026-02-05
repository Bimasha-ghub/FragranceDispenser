import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/scanner_provider.dart';
import '../../models/location_model.dart';
import '../../widgets/scent_card.dart';
import '../../widgets/loading_indicator.dart';

class ScentSelectionScreen extends StatefulWidget {
  const ScentSelectionScreen({super.key});

  @override
  State<ScentSelectionScreen> createState() => _ScentSelectionScreenState();
}

class _ScentSelectionScreenState extends State<ScentSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    final location = ModalRoute.of(context)!.settings.arguments as LocationModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Scent'),
      ),
      body: Consumer<ScannerProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const LoadingIndicator(message: 'Loading scents...');
          }

          if (provider.availableScents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_florist,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No scents available',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please check back later',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Location Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Theme.of(context).primaryColor,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      location.locationName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      location.address,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Scents Grid
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.refreshScents(),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: provider.availableScents.length,
                    itemBuilder: (context, index) {
                      final scent = provider.availableScents[index];
                      return ScentCard(
                        scent: scent,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/purchase',
                            arguments: {
                              'scent': scent,
                              'location': location,
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
