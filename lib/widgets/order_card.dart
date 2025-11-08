import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import 'peso_text.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate;

    if (timestamp != null) {
      formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(timestamp.toDate());
    } else {
      formattedDate = 'Date not available';
    }

    final num? totalNum = orderData['totalPrice'] is num
        ? orderData['totalPrice'] as num
        : num.tryParse('${orderData['totalPrice']}');
    final double total = (totalNum ?? 0).toDouble();

    final int itemCount = orderData['itemCount'] is num
        ? (orderData['itemCount'] as num).toInt()
        : int.tryParse('${orderData['itemCount']}') ?? 0;

    final String status = (orderData['status']?.toString().isNotEmpty ?? false)
        ? orderData['status'].toString()
        : 'Pending';

  final String? nicknameRaw = orderData['userNickname']?.toString();
  final String displayUser = (nicknameRaw != null && nicknameRaw.trim().isNotEmpty)
    ? nicknameRaw.trim()
    : 'Me';

    // Status colors
    Color statusColor;
    Color statusBgColor;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
        statusColor = Colors.green.shade700;
        statusBgColor = Colors.green.shade50;
        statusIcon = Icons.check_circle_outline;
        break;
      case 'processing':
      case 'shipped':
        statusColor = kCaramel;
        statusBgColor = kCream;
        statusIcon = Icons.local_shipping_outlined;
        break;
      case 'cancelled':
        statusColor = Colors.red.shade700;
        statusBgColor = Colors.red.shade50;
        statusIcon = Icons.cancel_outlined;
        break;
      default:
        statusColor = kMocha;
        statusBgColor = kLatte.withOpacity(0.3);
        statusIcon = Icons.hourglass_empty;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: kFoam,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kEspresso.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Date and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: kMocha),
                    const SizedBox(width: 6),
                    Text(
                      formattedDate,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: kMocha,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        status,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Order details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Nickname (who placed it)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Placed By',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: kMocha,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person, size: 16, color: kCoffeeBean),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              displayUser,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: kEspresso,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Items count
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Items',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: kMocha,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.coffee_outlined, size: 16, color: kCoffeeBean),
                        const SizedBox(width: 4),
                        Text(
                          '$itemCount',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: kEspresso,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Total price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: kMocha,
                      ),
                    ),
                    const SizedBox(height: 4),
                    PesoText(
                      amount: total,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kCoffeeBean,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
