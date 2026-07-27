import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/api/models/address_model.dart';
import '../../core/providers/addresses_provider.dart';

class ShippingAddressesScreen extends ConsumerStatefulWidget {
  const ShippingAddressesScreen({super.key});

  @override
  ConsumerState<ShippingAddressesScreen> createState() => _ShippingAddressesScreenState();
}

class _ShippingAddressesScreenState extends ConsumerState<ShippingAddressesScreen> {
  final _formKey = GlobalKey<FormState>();

  final _labelController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController(text: 'Iraq');
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _streetController = TextEditingController();

  // 🌟 NEW: All the extra controllers
  final _buildingController = TextEditingController();
  final _floorController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _notesController = TextEditingController();

  bool _setAsDefault = false;

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _streetController.dispose();
    // 🌟 NEW: Dispose the new controllers
    _buildingController.dispose();
    _floorController.dispose();
    _apartmentController.dispose();
    _postalCodeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showAddressModal(BuildContext context, {CustomerAddressModel? existingAddress}) {
    final l10n = AppLocalizations.of(context);
    if (existingAddress != null) {
      _labelController.text = existingAddress.label;
      _nameController.text = existingAddress.fullName;
      _phoneController.text = existingAddress.phoneNumber;
      _countryController.text = existingAddress.country;
      _cityController.text = existingAddress.city;
      _areaController.text = existingAddress.area ?? '';
      _streetController.text = existingAddress.street;
      // 🌟 NEW: Pre-fill the extra fields
      _buildingController.text = existingAddress.building ?? '';
      _floorController.text = existingAddress.floor ?? '';
      _apartmentController.text = existingAddress.apartment ?? '';
      _postalCodeController.text = existingAddress.postalCode ?? '';
      _notesController.text = existingAddress.notes ?? '';
      _setAsDefault = existingAddress.isDefault;
    } else {
      _labelController.clear();
      _nameController.clear();
      _phoneController.clear();
      _countryController.text = 'Iraq';
      _cityController.clear();
      _areaController.clear();
      _streetController.clear();
      // 🌟 NEW: Clear the extra fields
      _buildingController.clear();
      _floorController.clear();
      _apartmentController.clear();
      _postalCodeController.clear();
      _notesController.clear();
      _setAsDefault = false;
    }

    final bool isAlreadyDefault = existingAddress != null && existingAddress.isDefault;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        existingAddress == null
                            ? (l10n?.addressAddNew ?? 'Add New Address')
                            : (l10n?.addressEditTitle ?? 'Edit Address'),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _labelController,
                        decoration: InputDecoration(labelText: l10n?.addressLabelField ?? 'Label (e.g. Home, Work)'),
                        validator: (value) => value!.isEmpty ? (l10n?.addressEnterLabel ?? 'Name this address') : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(labelText: l10n?.addressFullName ?? 'Full name'),
                        validator: (value) =>
                            value!.isEmpty ? (l10n?.addressEnterFullName ?? "Enter the recipient's name") : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        decoration: InputDecoration(labelText: l10n?.addressPhone ?? 'Phone number'),
                        validator: (value) =>
                            value!.isEmpty ? (l10n?.addressEnterPhone ?? 'Enter a phone number') : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              decoration: InputDecoration(labelText: l10n?.addressCity ?? 'City'),
                              validator: (value) =>
                                  value!.isEmpty ? (l10n?.addressEnterCity ?? 'Enter the city') : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _areaController,
                              decoration: InputDecoration(labelText: l10n?.addressArea ?? 'Area / neighborhood'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _streetController,
                        decoration: InputDecoration(labelText: l10n?.addressStreet ?? 'Street name / no.'),
                        validator: (value) => value!.isEmpty ? (l10n?.addressEnterStreet ?? 'Enter the street') : null,
                      ),
                      const SizedBox(height: 12),
                      // 🌟 NEW: Building, Floor, Apartment grouped cleanly in a Row
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _buildingController,
                              decoration: InputDecoration(labelText: l10n?.addressBuilding ?? 'Bldg / block'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _floorController,
                              decoration: InputDecoration(labelText: l10n?.addressFloor ?? 'Floor'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _apartmentController,
                              decoration: InputDecoration(labelText: l10n?.addressApt ?? 'Apt no.'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // 🌟 NEW: Postal Code & Notes
                      TextFormField(
                        controller: _postalCodeController,
                        decoration: InputDecoration(labelText: l10n?.addressPostalCode ?? 'Postal code (optional)'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText: l10n?.addressDeliveryNotes ?? 'Delivery notes (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        title: Text(
                          isAlreadyDefault ? 'This is your Default Address' : 'Set as Default Address',
                          style: TextStyle(color: isAlreadyDefault ? Colors.grey : null),
                        ),
                        subtitle: isAlreadyDefault
                            ? Text(
                                l10n?.addressDefaultLocked ??
                                    'To remove this as default, set a different address as default first.',
                                style: const TextStyle(fontSize: 12),
                              )
                            : null,
                        value: _setAsDefault,
                        onChanged: isAlreadyDefault
                            ? null
                            : (val) {
                                setModalState(() {
                                  _setAsDefault = val ?? false;
                                });
                              },
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final newAddressData = CustomerAddressModel(
                                id: existingAddress?.id ?? const Uuid().v4(),
                                label: _labelController.text,
                                fullName: _nameController.text,
                                phoneNumber: _phoneController.text,
                                country: _countryController.text,
                                city: _cityController.text,
                                area: _areaController.text,
                                street: _streetController.text,
                                // 🌟 NEW: Pass all the extra fields to the model
                                building: _buildingController.text,
                                floor: _floorController.text,
                                apartment: _apartmentController.text,
                                postalCode: _postalCodeController.text,
                                notes: _notesController.text,
                                isDefault: _setAsDefault,
                              );

                              if (existingAddress == null) {
                                ref.read(customerAddressesProvider.notifier).addAddress(newAddressData);
                              } else {
                                ref.read(customerAddressesProvider.notifier).updateAddress(newAddressData);
                              }

                              Navigator.pop(context);
                            }
                          },
                          child: Text(existingAddress == null ? 'Save Address' : 'Update Address'),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(customerAddressesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.shippingAddresses ?? 'Shipping Addresses',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerAddressesProvider);
          await ref.read(customerAddressesProvider.future);
        },
        child: addressesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text(l10n?.addressLoadFailed(error.toString()) ?? 'Error: $error')),
          data: (addresses) {
            if (addresses.isEmpty) {
              // Scrollable so the empty state can still be pulled to refresh.
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 140),
                  Icon(Icons.location_off_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.addressNoneSaved ?? 'No saved addresses',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final address = addresses[index];

                return Dismissible(
                  key: Key(address.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    ref.read(customerAddressesProvider.notifier).deleteAddress(address.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n?.addressDeleted ?? 'Address deleted'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: ListTile(
                      onTap: () => _showAddressModal(context, existingAddress: address),
                      contentPadding: const EdgeInsets.all(16),
                      title: Row(
                        children: [
                          Text(address.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (address.isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l10n?.addressDefaultBadge ?? 'Default',
                                style: TextStyle(fontSize: 10, color: theme.colorScheme.onPrimaryContainer),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(address.formattedAddress),
                            const SizedBox(height: 4),
                            Text(address.phoneNumber, style: TextStyle(color: Colors.grey.shade700)),
                          ],
                        ),
                      ),
                      trailing: const Icon(Icons.edit_outlined, color: Colors.grey),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddressModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
