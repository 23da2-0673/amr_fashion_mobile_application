import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/order_model.dart';

class OrderHistoryScreen extends StatelessWidget {

  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final user =
        FirebaseAuth.instance.currentUser;

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(

        title: Text(
          'My Orders',

          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,

        elevation: 0,
      ),

      body: user == null

          ? const Center(
              child: Text(
                'User not logged in',
              ),
            )

          : StreamBuilder<QuerySnapshot>(

              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where(
                    'userId',
                    isEqualTo: user.uid,
                  )
                  .snapshots(),

              builder: (context, snapshot) {

                // LOADING
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                // ERROR
                if (snapshot.hasError) {

                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                    ),
                  );
                }

                // EMPTY
                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {

                  return Center(

                    child: Column(

                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Icon(
                          Icons.receipt_long_outlined,

                          size: 70,

                          color: Colors.grey[300],
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'No Orders Yet',

                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // SORT MANUALLY
                final docs =
                    snapshot.data!.docs;

                docs.sort((a, b) {

                  final aTime =
                      (a['createdAt']
                              as Timestamp)
                          .millisecondsSinceEpoch;

                  final bTime =
                      (b['createdAt']
                              as Timestamp)
                          .millisecondsSinceEpoch;

                  return bTime.compareTo(aTime);
                });

                // CONVERT TO MODEL
                final orders = docs
                    .map(
                      (doc) =>
                          OrderModel.fromFirestore(
                        doc,
                      ),
                    )
                    .toList();

                return ListView.builder(

                  padding:
                      const EdgeInsets.all(16),

                  itemCount: orders.length,

                  itemBuilder: (context, index) {

                    final order =
                        orders[index];

                    return _OrderCard(
                      order: order,
                      index: index,
                    );
                  },
                );
              },
            ),
    );
  }
}

// ===================================
// ORDER CARD
// ===================================

class _OrderCard extends StatelessWidget {

  final OrderModel order;

  final int index;

  const _OrderCard({

    required this.order,

    required this.index,
  });

  Color _statusColor(String status) {

    switch (status.toLowerCase()) {

      case 'delivered':
        return Colors.green;

      case 'cancelled':
        return Colors.red;

      case 'processing':
        return Colors.blue;

      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {

    final statusColor =
        _statusColor(order.status);

    return Container(

      margin:
          const EdgeInsets.only(bottom: 16),

      padding:
          const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(18),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withValues(
              alpha: 0.05,
            ),

            blurRadius: 10,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // ORDER HEADER
          Row(

            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [

              Text(
                'Order #${index + 1}',

                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              Container(

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(

                  color:
                      statusColor.withValues(
                    alpha: 0.12,
                  ),

                  borderRadius:
                      BorderRadius.circular(30),
                ),

                child: Text(

                  order.status,

                  style: GoogleFonts.inter(
                    fontWeight:
                        FontWeight.w600,

                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(),

          const SizedBox(height: 8),

          // ITEM COUNT
          Text(

            '${order.itemCount} item${order.itemCount > 1 ? 's' : ''}',

            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),

          const SizedBox(height: 8),

          // TOTAL
          Text(

            'Total: \$${order.total.toStringAsFixed(2)}',

            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          // DATE
          Text(

            'Placed on ${order.formattedDate} at ${order.formattedTime}',

            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),

          // ADDRESS
          if (order.address != null) ...[

            const SizedBox(height: 8),

            Text(

              'Deliver to: ${order.address!.fullName}, ${order.address!.city}',

              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }
}