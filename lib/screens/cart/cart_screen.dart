import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cartItems = provider.cartItems;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      body: SafeArea(
        child: Column(
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),

              child: Row(
                children: [

                  GestureDetector(
                    onTap: () => Navigator.pop(context),

                    child: Container(
                      width: 44,
                      height: 44,

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius:
                            BorderRadius.circular(14),

                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromRGBO(
                              0,
                              0,
                              0,
                              0.08,
                            ),

                            blurRadius: 12,

                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Text(
                    'CART',

                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0D0D0D),
                    ),
                  ),
                ],
              ),
            ),

            // CART ITEMS
            Expanded(
              child: cartItems.isEmpty

                  // EMPTY CART
                  ? Center(
                      child: Text(
                        'Your cart is empty',

                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: const Color(0xFF8E8E8E),
                        ),
                      ),
                    )

                  // CART LIST
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),

                      itemCount: cartItems.length,

                      separatorBuilder: (_, _) =>
                          const SizedBox(height: 14),

                      itemBuilder: (context, index) {

                        final item =
                            cartItems[index];

                        return Container(

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(18),

                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color.fromRGBO(
                                  0,
                                  0,
                                  0,
                                  0.05,
                                ),

                                blurRadius: 10,

                                offset:
                                    const Offset(0, 4),
                              ),
                            ],
                          ),

                          child: Row(
                            children: [

                              // IMAGE
                              ClipRRect(
                                borderRadius:
                                    const BorderRadius.only(
                                  topLeft:
                                      Radius.circular(18),

                                  bottomLeft:
                                      Radius.circular(18),
                                ),

                                child: Image.network(
                                  item.product.imageUrl,

                                  width: 110,
                                  height: 140,

                                  fit: BoxFit.cover,

                                  errorBuilder:
                                      (_, _, _) =>
                                          Container(
                                    width: 110,
                                    height: 140,

                                    color:
                                        const Color(
                                      0xFFF2F2F2,
                                    ),

                                    child: const Icon(
                                      Icons
                                          .image_not_supported,

                                      color: Colors.grey,
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),

                              // DETAILS
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.all(
                                    16,
                                  ),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,

                                    children: [

                                      // NAME + DELETE
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,

                                        children: [

                                          Expanded(
                                            child: Text(
                                              item.product.name
                                                  .toUpperCase(),

                                              maxLines: 2,

                                              overflow:
                                                  TextOverflow
                                                      .ellipsis,

                                              style:
                                                  GoogleFonts
                                                      .inter(
                                                fontSize: 14,

                                                fontWeight:
                                                    FontWeight
                                                        .w700,

                                                color:
                                                    const Color(
                                                  0xFF0D0D0D,
                                                ),
                                              ),
                                            ),
                                          ),

                                          // DELETE BUTTON
                                          IconButton(
                                            onPressed:
                                                () async {

                                              await provider
                                                  .removeFromCart(
                                                index,
                                              );
                                            },

                                            icon:
                                                const Icon(
                                              Icons
                                                  .delete_outline,

                                              color:
                                                  Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(
                                        height: 8,
                                      ),

                                      // PRICE
                                      Text(
                                        '\$${item.product.price.toStringAsFixed(2)}',

                                        style:
                                            GoogleFonts
                                                .inter(
                                          fontSize: 16,

                                          fontWeight:
                                              FontWeight
                                                  .bold,

                                          color:
                                              const Color(
                                            0xFF0D0D0D,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 12,
                                      ),

                                      // SIZE
                                      Text(
                                        'Size: ${item.selectedSize}',

                                        style:
                                            GoogleFonts
                                                .inter(
                                          fontSize: 13,

                                          color:
                                              const Color(
                                            0xFF8E8E8E,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 12,
                                      ),

                                      // QUANTITY
                                      Row(
                                        children: [

                                          // MINUS
                                          GestureDetector(
                                            onTap:
                                                () async {

                                              await provider
                                                  .updateQuantity(
                                                index,

                                                item.quantity -
                                                    1,
                                              );
                                            },

                                            child:
                                                Container(
                                              width: 30,
                                              height: 30,

                                              decoration:
                                                  BoxDecoration(
                                                color:
                                                    const Color(
                                                  0xFFF6F6F6,
                                                ),

                                                borderRadius:
                                                    BorderRadius.circular(
                                                  10,
                                                ),
                                              ),

                                              alignment:
                                                  Alignment
                                                      .center,

                                              child:
                                                  const Icon(
                                                Icons.remove,

                                                size: 18,

                                                color: Colors
                                                    .black,
                                              ),
                                            ),
                                          ),

                                          const SizedBox(
                                            width: 8,
                                          ),

                                          Text(
                                            '${item.quantity}',

                                            style:
                                                GoogleFonts
                                                    .inter(
                                              fontSize: 14,

                                              fontWeight:
                                                  FontWeight
                                                      .w700,
                                            ),
                                          ),

                                          const SizedBox(
                                            width: 8,
                                          ),

                                          // PLUS
                                          GestureDetector(
                                            onTap:
                                                () async {

                                              await provider
                                                  .updateQuantity(
                                                index,

                                                item.quantity +
                                                    1,
                                              );
                                            },

                                            child:
                                                Container(
                                              width: 30,
                                              height: 30,

                                              decoration:
                                                  BoxDecoration(
                                                color:
                                                    Colors
                                                        .black,

                                                borderRadius:
                                                    BorderRadius.circular(
                                                  10,
                                                ),
                                              ),

                                              alignment:
                                                  Alignment
                                                      .center,

                                              child:
                                                  const Icon(
                                                Icons.add,

                                                size: 18,

                                                color: Colors
                                                    .white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            // BOTTOM TOTAL
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),

              decoration: const BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),

              child: Row(
                children: [

                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        'Total',

                        style: GoogleFonts.inter(
                          fontSize: 12,

                          color: const Color(
                            0xFF8E8E8E,
                          ),
                        ),
                      ),

                      Text(
                        '\$${provider.cartTotal.toStringAsFixed(2)}',

                        style: GoogleFonts.inter(
                          fontSize: 20,

                          fontWeight:
                              FontWeight.bold,

                          color:
                              const Color(
                            0xFF0D0D0D,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  SizedBox(
                    height: 50,

                    child: ElevatedButton(
                      onPressed:
                          cartItems.isEmpty
                              ? null
                              : () {

                                  Navigator.pushNamed(
                                    context,
                                    '/checkout',
                                  );
                                },

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.black,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            24,
                          ),
                        ),
                      ),

                      child: Text(
                        'Checkout (${provider.cartCount})',

                        style: GoogleFonts.inter(
                          fontSize: 14,

                          fontWeight:
                              FontWeight.w700,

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
}