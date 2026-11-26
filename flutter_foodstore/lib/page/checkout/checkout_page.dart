
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foodstore/bloc/location/location_cubit.dart';
import 'package:flutter_foodstore/bloc/shipping_cost/shipping_cost_cubit.dart';
import 'package:flutter_foodstore/resource/model/location_model.dart';
import 'package:flutter_foodstore/resource/model/shipping_cost_model.dart';
import 'package:go_router/go_router.dart';

class CheckoutPage extends StatefulWidget {
  final int totalPrice;
  final int totalWeight;

  const CheckoutPage({
    super.key,
    required this.totalPrice,
    required this.totalWeight,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController addressController =
      TextEditingController();

  final TextEditingController locationController =
      TextEditingController();

  final _formKey = GlobalKey<FormState>();

  LocationModel? selectLocation;
  ShippingCostModel? selectedService;

  String? selectedShipping;
  int selectShippingCost = 0;

  final List<Map<String, String>> shippingMethods = [
    {'name': 'POS', 'code': 'pos'},
    {'name': 'JNE', 'code': 'jne'},
    {'name': 'SiCepat', 'code': 'sicepat'},
    {'name': 'J&T', 'code': 'jnt'},
    {'name': 'Ninja', 'code': 'ninja'},
    {'name': 'Anteraja', 'code': 'anteraja'},
    {'name': 'Wahana', 'code': 'wahana'},
  ];

  @override
  void dispose() {
    addressController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void _getShippingCost(String? courier) {
    if (selectLocation?.id == null || courier == null) return;

    setState(() {
      selectedService = null;
      selectShippingCost = 0;
    });

    context.read<ShippingCostCubit>().getShippingCost(
          selectLocation!.id!,
          widget.totalWeight,
          courier,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  title: 'Shipping Information',
                  icon: Icons.location_on_outlined,
                  child: Column(
                    children: [
                      _buildLocation(),
                      _buildAddressField(),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                _buildSection(
                  title: 'Select Shipping Method',
                  icon: Icons.local_shipping_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildShippingMethodDropdown(),
                      const SizedBox(height: 12),
                      _buildShippingCostList(),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildTotalPayment(),
    );
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
        ),
      ),
      title: const Text(
        'Checkout',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildLocation() {
    return Column(
      children: [
        TextFormField(
          controller: locationController,
          decoration: InputDecoration(
            hintText: 'Search location',
            suffixIcon: IconButton(
              onPressed: () {
                if (locationController.text.trim().isNotEmpty) {
                  context.read<LocationCubit>().getLocation(
                        locationController.text.trim(),
                      );
                }
              },
              icon: const Icon(Icons.search),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        BlocBuilder<LocationCubit, LocationState>(
          builder: (context, state) {
            return state.maybeWhen(
              loading: () => const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
              loaded: (locations) => _buildLocationList(locations),
              error: (message) => Text(message.toString()),
              orElse: () => const SizedBox(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLocationList(List<LocationModel> locations) {
    return SizedBox(
      width: double.infinity,
      height: 200,
      child: ListView.builder(
        itemCount: locations.length,
        itemBuilder: (context, index) {
          final location = locations[index];

          return ListTile(
            title: Text(location.label ?? ''),
            onTap: () {
              setState(() {
                selectLocation = location;
                locationController.text = location.label ?? '';
                selectedService = null;
                selectedShipping = null;
                selectShippingCost = 0;
              });

              context.read<LocationCubit>().clearLocation();
              context.read<ShippingCostCubit>().resetShippingCost();
            },
          );
        },
      ),
    );
  }

  Widget _buildAddressField() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextFormField(
        controller: addressController,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Address',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your address';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildShippingMethodDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedShipping,
      decoration: InputDecoration(
        hintText: 'Select Shipping Method',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      items: shippingMethods.map((method) {
        return DropdownMenuItem<String>(
          value: method['code'],
          child: Text(method['name']!),
        );
      }).toList(),
      onChanged: (value) {
        if (selectLocation == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pilih lokasi tujuan terlebih dahulu'),
            ),
          );
          return;
        }

        setState(() {
          selectedShipping = value;
        });

        _getShippingCost(value);
      },
    );
  }

  Widget _buildShippingCostList() {
    return BlocBuilder<ShippingCostCubit, ShippingCostState>(
      builder: (context, state) {
        return state.maybeWhen(
          initial: () => const SizedBox(),

          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),

          loaded: (shippingCosts) {
            if (shippingCosts.isEmpty) {
              return const Text('Tarif pengiriman tidak tersedia');
            }

            return Column(
              children: shippingCosts.map((shipping) {
                final isSelected = selectedService == shipping;

                return Card(
                  child: ListTile(
                    onTap: () {
                      setState(() {
                        selectedService = shipping;
                        selectShippingCost = shipping.cost ?? 0;
                      });
                    },
                    title: Text(
                      '${shipping.name ?? ''} - ${shipping.service ?? ''}',
                    ),
                    subtitle: Text(
                      '${shipping.description ?? ''}\n'
                      'Estimasi: ${shipping.etd ?? '-'} hari',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Rp ${shipping.cost ?? 0}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },

          error: (message) => Text(
            message.toString(),
            style: const TextStyle(color: Colors.red),
          ),

          orElse: () => const SizedBox(),
        );
      },
    );
  }

  Widget _buildTotalPayment() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPriceRow(
            title: 'Total Items:',
            price: widget.totalPrice,
          ),
          _buildPriceRow(
            title: 'Shipping Cost:',
            price: selectShippingCost,
          ),
          const Divider(thickness: 1),
          _buildPriceRow(
            title: 'Grand Total:',
            price: widget.totalPrice + selectShippingCost,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow({
    required String title,
    required int price,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            'Rp ${price.toString()}',
            style: TextStyle(
              fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
