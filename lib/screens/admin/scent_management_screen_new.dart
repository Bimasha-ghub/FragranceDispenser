import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/admin_provider.dart';
import '../../models/location_model.dart';
import '../../models/scent_model.dart';
import '../../widgets/loading_indicator.dart';

class ScentManagementScreenNew extends StatefulWidget {
  const ScentManagementScreenNew({super.key});

  @override
  State<ScentManagementScreenNew> createState() =>
      _ScentManagementScreenNewState();
}

class _ScentManagementScreenNewState extends State<ScentManagementScreenNew> {
  LocationModel? _selectedLocation;
  Map<int, ScentModel?> _slots = {1: null, 2: null, 3: null};
  bool _isLoadingSlots = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<AdminProvider>(context, listen: false).fetchLocations();
    });
  }

  Future<void> _loadSlotsForLocation(LocationModel location) async {
    setState(() {
      _isLoadingSlots = true;
    });

    try {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      final slots =
          await provider.getScentsByLocationSlots(location.locationId);
      setState(() {
        _slots = slots;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading scents: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingSlots = false;
      });
    }
  }

  void _showSlotDialog(int slotNumber) {
    if (_selectedLocation == null) return;

    final existingScent = _slots[slotNumber];
    final nameController =
        TextEditingController(text: existingScent?.name ?? '');
    final brandController =
        TextEditingController(text: existingScent?.brand ?? '');
    final priceController = TextEditingController(
      text: existingScent?.pricePerPuff.toString() ?? '0.50',
    );
    bool availability = existingScent?.availability ?? true;
    File? selectedImage;
    String? existingPhotoUrl = existingScent?.photoUrl;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existingScent == null
              ? 'Add Scent to Slot $slotNumber'
              : 'Edit Slot $slotNumber'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image Picker
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 800,
                        maxHeight: 800,
                        imageQuality: 80,
                      );
                      if (image != null) {
                        setDialogState(() {
                          selectedImage = File(image.path);
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        image: selectedImage != null
                            ? DecorationImage(
                                image: FileImage(selectedImage!),
                                fit: BoxFit.cover,
                              )
                            : existingPhotoUrl != null &&
                                    existingPhotoUrl.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(existingPhotoUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                      ),
                      child: selectedImage == null &&
                              (existingPhotoUrl == null ||
                                  existingPhotoUrl.isEmpty)
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate,
                                    size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to add photo',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Name
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Scent Name',
                      prefixIcon: Icon(Icons.local_florist),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter scent name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Brand
                  TextFormField(
                    controller: brandController,
                    decoration: const InputDecoration(
                      labelText: 'Brand',
                      prefixIcon: Icon(Icons.business),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter brand name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Price
                  TextFormField(
                    controller: priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price per Puff (\$)',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Please enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Availability
                  SwitchListTile(
                    title: const Text('Available'),
                    subtitle: Text(availability
                        ? 'Scent is available'
                        : 'Scent is unavailable'),
                    value: availability,
                    onChanged: (value) {
                      setDialogState(() {
                        availability = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (existingScent != null)
              TextButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Scent'),
                      content: Text(
                          'Remove ${existingScent.name} from slot $slotNumber?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style:
                              TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && mounted) {
                    Navigator.pop(context);
                    await _deleteSlot(slotNumber);
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context);
                  await _saveSlot(
                    slotNumber: slotNumber,
                    name: nameController.text.trim(),
                    brand: brandController.text.trim(),
                    price: double.parse(priceController.text.trim()),
                    availability: availability,
                    imageFile: selectedImage,
                    existingPhotoUrl: existingPhotoUrl,
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveSlot({
    required int slotNumber,
    required String name,
    required String brand,
    required double price,
    required bool availability,
    File? imageFile,
    String? existingPhotoUrl,
  }) async {
    if (_selectedLocation == null) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const OverlayLoadingIndicator(message: 'Saving scent...'),
    );

    try {
      final provider = Provider.of<AdminProvider>(context, listen: false);

      String photoUrl = existingPhotoUrl ?? '';

      // Upload image if new one selected
      if (imageFile != null) {
        final uploadedUrl = await provider.uploadScentImage(imageFile);
        if (uploadedUrl != null) {
          photoUrl = uploadedUrl;
        }
      }

      await provider.addOrUpdateScentForSlot(
        locationId: _selectedLocation!.locationId,
        slotNumber: slotNumber,
        name: name,
        brand: brand,
        photoUrl: photoUrl,
        pricePerPuff: price,
        availability: availability,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading
        await _loadSlotsForLocation(_selectedLocation!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scent saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving scent: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSlot(int slotNumber) async {
    if (_selectedLocation == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const OverlayLoadingIndicator(message: 'Deleting scent...'),
    );

    try {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      await provider.deleteScentFromSlot(
          _selectedLocation!.locationId, slotNumber);

      if (mounted) {
        Navigator.pop(context);
        await _loadSlotsForLocation(_selectedLocation!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scent deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting scent: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const LoadingIndicator(message: 'Loading...');
          }

          return Column(
            children: [
              // Location Selector
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Location',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<LocationModel>(
                      value: _selectedLocation,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.location_on),
                        hintText: 'Choose a location',
                      ),
                      items: provider.locations.map((location) {
                        return DropdownMenuItem(
                          value: location,
                          child: Text(location.locationName),
                        );
                      }).toList(),
                      onChanged: (location) {
                        setState(() {
                          _selectedLocation = location;
                        });
                        if (location != null) {
                          _loadSlotsForLocation(location);
                        }
                      },
                    ),
                  ],
                ),
              ),

              // Slots Section
              Expanded(
                child: _selectedLocation == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.touch_app,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Select a location to manage scents',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                          ],
                        ),
                      )
                    : _isLoadingSlots
                        ? const LoadingIndicator(message: 'Loading slots...')
                        : RefreshIndicator(
                            onRefresh: () =>
                                _loadSlotsForLocation(_selectedLocation!),
                            child: ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                // Location Info Card
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor:
                                              Theme.of(context).primaryColor,
                                          child: const Icon(Icons.location_on,
                                              color: Colors.white),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _selectedLocation!.locationName,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              Text(
                                                _selectedLocation!.address,
                                                style: TextStyle(
                                                    color: Colors.grey[600]),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Text(
                                  'Scent Slots',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap a slot to add or edit scent',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),

                                const SizedBox(height: 16),

                                // Slot Cards
                                ...[1, 2, 3].map(
                                    (slotNumber) => _buildSlotCard(slotNumber)),
                              ],
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSlotCard(int slotNumber) {
    final scent = _slots[slotNumber];
    final isEmpty = scent == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showSlotDialog(slotNumber),
        child: Container(
          height: 120,
          decoration: isEmpty
              ? BoxDecoration(
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Slot $slotNumber',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Icon(Icons.add_circle_outline,
                          size: 32, color: Colors.grey[400]),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to add scent',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : Row(
                  children: [
                    // Slot Number Badge
                    Container(
                      width: 40,
                      color: Theme.of(context).primaryColor,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'SLOT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$slotNumber',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Image
                    SizedBox(
                      width: 100,
                      child: scent.photoUrl.isNotEmpty
                          ? Image.network(
                              scent.photoUrl,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.image, size: 40),
                                );
                              },
                            )
                          : Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.local_florist, size: 40),
                            ),
                    ),

                    // Details
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              scent.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              scent.brand,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '\$${scent.pricePerPuff.toStringAsFixed(2)}/puff',
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scent.availability
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    scent.availability
                                        ? 'Available'
                                        : 'Unavailable',
                                    style: TextStyle(
                                      color: scent.availability
                                          ? Colors.green
                                          : Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Edit Icon
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(Icons.edit, color: Colors.grey[400]),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
