import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/procurement_order.dart';

Color orderStageColor(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return const Color(0xFFEA580C); // Warm Tangerine Orange
    case OrderStage.accepted:
      return const Color(0xFF0D9488); // Crisp Care Teal
    case OrderStage.processing:
      return const Color(0xFF2563EB); // Vibrant Electric Blue / Cobalt
    case OrderStage.shipped:
      return const Color(0xFF7C3AED); // Deep Royal Purple
    case OrderStage.delivered:
      return const Color(0xFF059669); // Crisp Emerald Green
    case OrderStage.completed:
      return const Color(0xFF0F766E); // Deep Medical Teal
  }
}

Color orderStageBgColor(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return const Color(0xFFFFF7ED); // Orange 50
    case OrderStage.accepted:
      return const Color(0xFFF0FDFA); // Teal 50
    case OrderStage.processing:
      return const Color(0xFFEFF6FF); // Blue 50
    case OrderStage.shipped:
      return const Color(0xFFFAF5FF); // Purple 50
    case OrderStage.delivered:
      return const Color(0xFFECFDF5); // Emerald 50
    case OrderStage.completed:
      return const Color(0xFFF0FDFA); // Teal 50
  }
}

Color orderStageBorderColor(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return const Color(0xFFFED7AA); // Orange 200
    case OrderStage.accepted:
      return const Color(0xFF99F6E4); // Teal 200
    case OrderStage.processing:
      return const Color(0xFFBFDBFE); // Blue 200
    case OrderStage.shipped:
      return const Color(0xFFE9D5FF); // Purple 200
    case OrderStage.delivered:
      return const Color(0xFFA7F3D0); // Emerald 200
    case OrderStage.completed:
      return const Color(0xFF5EEAD4); // Teal 300
  }
}

IconData orderStageIcon(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return Icons.receipt_long_rounded;
    case OrderStage.accepted:
      return Icons.check_circle_outline_rounded;
    case OrderStage.processing:
      return Icons.precision_manufacturing_rounded;
    case OrderStage.shipped:
      return Icons.local_shipping_rounded;
    case OrderStage.delivered:
      return Icons.inventory_2_rounded;
    case OrderStage.completed:
      return Icons.verified_rounded;
  }
}

/// Coloured pill showing the current order stage with high-contrast, distinct palette.
class OrderStatusBadge extends StatelessWidget {
  final OrderStage stage;

  const OrderStatusBadge({super.key, required this.stage});

  @override
  Widget build(BuildContext context) {
    final color = orderStageColor(stage);
    final bgColor = orderStageBgColor(stage);
    final borderColor = orderStageBorderColor(stage);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Icon(orderStageIcon(stage), size: 12.5, color: color),
          const SizedBox(width: 4.5),
          Text(
            stage.title,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Six-segment progress bar for the order lifecycle.
class OrderProgressBar extends StatelessWidget {
  final OrderStage stage;

  const OrderProgressBar({super.key, required this.stage});

  @override
  Widget build(BuildContext context) {
    final activeColor = orderStageColor(stage);
    return Row(
      children: [
        for (final s in OrderStage.values)
          Expanded(
            child: Container(
              height: 5,
              margin: EdgeInsets.only(right: s == OrderStage.completed ? 0 : 4),
              decoration: BoxDecoration(
                color: s.index <= stage.index
                    ? activeColor
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}

