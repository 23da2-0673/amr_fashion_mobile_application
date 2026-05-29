import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../../screens/address/address_screen.dart';
import '../orders/order_history_screen.dart';

class CheckoutScreen extends StatefulWidget {

  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {

  bool _isPlacingOrder = false;

  // =========================
  // PLACE ORDER
  // =========================

  Future<void> _handlePlaceOrder(
      AppProvider provider) async {

    // GUARD: no address
    if (provider.address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add a delivery address first.',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'Add Address',
            textColor: Colors.white,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddressScreen(),
              ),
            ),
          ),
        ),
      );
      return;
    }

    // GUARD: empty cart
    if (provider.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your cart is empty.',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {

      await provider.placeOrder();

      if (!mounted) return;

      // SUCCESS — go to order history
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🎉 Order placed successfully!',
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const OrderHistoryScreen(),
        ),
        (route) => route.isFirst,
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to place order: ${e.toString()}',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
        ),
      );

    } finally {

      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<AppProvider>();

    final subtotal = provider.cartTotal;
    final shipping = subtotal > 0 ? 100.0 : 0.0;
    final tax = subtotal > 0 ? 15.0 : 0.0;
    final total = subtotal + shipping + tax;
    final address = provider.address;

    // BUTTON ENABLED ONLY IF cart has items
    final canOrder = subtotal > 0 && !_isPlacingOrder;

    return Scaffold(

      backgroundColor: const Color(0xFFF8F8F8),

      body: SafeArea(

        child: Column(

          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.08),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                          Icons.arrow_back_ios_new, size: 18),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Order Confirmation',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0D0D0D),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [

                    const SizedBox(height: 10),

                    // SHIPPING ADDRESS SECTION
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Shipping Address',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0D0D0D),
                          ),
                        ),
                        // EDIT / ADD ADDRESS BUTTON
                        TextButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddressScreen(),
                            ),
                          ),
                          icon: Icon(
                            address == null
                                ? Icons.add
                                : Icons.edit_outlined,
                            size: 16,
                          ),
                          label: Text(
                            address == null ? 'Add' : 'Change',
                            style: GoogleFonts.inter(
                                fontSize: 13),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ADDRESS CARD
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: address == null
                            ? Border.all(
                                color: Colors.red.shade200,
                                width: 1.5,
                              )
                            : null,
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.05),
                            blurRadius: 12,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: address == null
                          ? Row(
                              children: [
                                const Icon(
                                  Icons.location_off_outlined,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'No address saved. Please add a delivery address to continue.',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  address.fullName,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(address.phone,
                                    style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: Colors.grey[600])),
                                const SizedBox(height: 4),
                                Text(
                                  '${address.street}, ${address.city}',
                                  style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${address.district}, ${address.postalCode}',
                                  style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: Colors.grey[600]),
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 24),

                    // ORDER SUMMARY
                    Text(
                      'Summary',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0D0D0D),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.05),
                            blurRadius: 12,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow('SUBTOTAL', subtotal),
                          const SizedBox(height: 12),
                          _buildSummaryRow('SHIPPING', shipping),
                          const SizedBox(height: 12),
                          _buildSummaryRow('TAX', tax),
                        ],
                      ),
                    ),

                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ),

            // BOTTOM BAR — TOTAL + PLACE ORDER
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.06),
                    blurRadius: 10,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Row(
                children: [

                  // TOTAL AMOUNT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL:',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF8E8E8E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0D0D0D),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // PLACE ORDER BUTTON
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(

                      onPressed: canOrder
                          ? () => _handlePlaceOrder(provider)
                          : null,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28),
                      ),

                      child: _isPlacingOrder
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Place Order',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF4A4A4A),
          ),
        ),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0D0D0D),
          ),
        ),
      ],
    );
  }
}
