import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/address.dart';
import '../../models/app_provider.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() =>
      _AddressScreenState();
}

class _AddressScreenState
    extends State<AddressScreen> {

  final _fullNameController =
      TextEditingController();

  final _phoneController =
      TextEditingController();

  final _cityController =
      TextEditingController();

  final _districtController =
      TextEditingController();

  final _postalController =
      TextEditingController();

  final _streetController =
      TextEditingController();

  bool isLoading = false;

  @override
  void initState() {

    super.initState();

    final address =
        context
            .read<AppProvider>()
            .address;

    // AUTO FILL SAVED ADDRESS
    if (address != null) {

      _fullNameController.text =
          address.fullName;

      _phoneController.text =
          address.phone;

      _cityController.text =
          address.city;

      _districtController.text =
          address.district;

      _postalController.text =
          address.postalCode;

      _streetController.text =
          address.street;
    }
  }

  @override
  void dispose() {

    _fullNameController.dispose();

    _phoneController.dispose();

    _cityController.dispose();

    _districtController.dispose();

    _postalController.dispose();

    _streetController.dispose();

    super.dispose();
  }

  Future<void> saveAddress() async {

    setState(() {
      isLoading = true;
    });

    final address = Address(

      fullName:
          _fullNameController.text.trim(),

      phone:
          _phoneController.text.trim(),

      city:
          _cityController.text.trim(),

      district:
          _districtController.text.trim(),

      postalCode:
          _postalController.text.trim(),

      street:
          _streetController.text.trim(),
    );

    await context
        .read<AppProvider>()
        .saveAddress(address);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(
        content: Text(
          'Address Saved Successfully',
        ),
      ),
    );

    Navigator.pop(context);
  }

  Widget buildField({

    required String label,

    required TextEditingController
        controller,

    TextInputType keyboard =
        TextInputType.text,

    int maxLines = 1,

  }) {

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Text(
          label,

          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        TextField(

          controller: controller,

          keyboardType: keyboard,

          maxLines: maxLines,

          decoration: InputDecoration(

            filled: true,

            fillColor:
                const Color(0xFFF5F5F5),

            border: OutlineInputBorder(

              borderRadius:
                  BorderRadius.circular(14),

              borderSide:
                  BorderSide.none,
            ),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(

        backgroundColor: Colors.white,

        elevation: 0,

        centerTitle: true,

        iconTheme:
            const IconThemeData(
          color: Colors.black,
        ),

        title: Text(

          'Delivery Address',

          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding:
              const EdgeInsets.all(20),

          child: Column(

            children: [

              buildField(
                label: 'Full Name',
                controller:
                    _fullNameController,
              ),

              buildField(
                label: 'Phone Number',
                controller:
                    _phoneController,
                keyboard:
                    TextInputType.phone,
              ),

              buildField(
                label: 'City',
                controller:
                    _cityController,
              ),

              buildField(
                label: 'District',
                controller:
                    _districtController,
              ),

              buildField(
                label: 'Postal Code',
                controller:
                    _postalController,
                keyboard:
                    TextInputType.number,
              ),

              buildField(
                label: 'Street Address',
                controller:
                    _streetController,
                maxLines: 3,
              ),

              const SizedBox(height: 20),

              SizedBox(

                width: double.infinity,

                height: 55,

                child: ElevatedButton(

                  onPressed:
                      isLoading
                          ? null
                          : saveAddress,

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        Colors.black,

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),
                    ),
                  ),

                  child: isLoading

                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )

                      : Text(

                          'Save Address',

                          style:
                              GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w600,
                            color: Colors.white,
                          ),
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