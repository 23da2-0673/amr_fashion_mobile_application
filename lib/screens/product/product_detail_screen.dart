import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../../models/product.dart';
import '../cart/cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {

  late String selectedColor;
  late String selectedSize;

  @override
  void initState() {
    super.initState();
    selectedColor = widget.product.colors.isNotEmpty
        ? widget.product.colors.first
        : '';
    selectedSize = widget.product.sizes.isNotEmpty
        ? widget.product.sizes.first
        : '';
  }

  // =========================
  // EXTENDED COLOR PARSER
  // =========================
  Color _parseColor(String value) {

    if (value.startsWith('#')) {
      final hex = value.replaceFirst('#', '');
      final colorInt = int.parse(
        hex.length == 6 ? 'FF$hex' : hex,
        radix: 16,
      );
      return Color(colorInt);
    }

    switch (value.toLowerCase().trim()) {
      case 'black':         return const Color(0xFF1A1A1A);
      case 'white':         return const Color(0xFFF5F5F5);
      case 'blue':          return const Color(0xFF2979FF);
      case 'light blue':    return const Color(0xFF90CAF9);
      case 'navy':          return const Color(0xFF1A237E);
      case 'green':         return const Color(0xFF2E7D32);
      case 'olive':         return const Color(0xFF827717);
      case 'grey':
      case 'gray':          return const Color(0xFF9E9E9E);
      case 'red':           return const Color(0xFFD32F2F);
      case 'pink':          return const Color(0xFFF06292);
      case 'dusty pink':    return const Color(0xFFE8A0A0);
      case 'rose':          return const Color(0xFFE91E63);
      case 'yellow':        return const Color(0xFFFDD835);
      case 'orange':        return const Color(0xFFFF6D00);
      case 'purple':        return const Color(0xFF6A1B9A);
      case 'brown':         return const Color(0xFF6D4C41);
      case 'beige':         return const Color(0xFFF5F0DC);
      case 'cream':         return const Color(0xFFFFFDD0);
      case 'khaki':         return const Color(0xFFC5B358);
      case 'gold':          return const Color(0xFFFFD700);
      case 'silver':        return const Color(0xFFC0C0C0);
      case 'maroon':        return const Color(0xFF800000);
      case 'teal':          return const Color(0xFF00796B);
      case 'cyan':          return const Color(0xFF00BCD4);
      case 'indigo':        return const Color(0xFF3949AB);
      case 'coral':         return const Color(0xFFFF7043);
      case 'mint':          return const Color(0xFF98FF98);
      case 'lavender':      return const Color(0xFFE6E6FA);
      case 'clear':         return const Color(0xFFE3F2FD);
      // MULTI-WORD / PATTERN COLORS — derive from first keyword
      default:
        final lower = value.toLowerCase();
        if (lower.contains('red'))    return const Color(0xFFD32F2F);
        if (lower.contains('blue'))   return const Color(0xFF2979FF);
        if (lower.contains('green'))  return const Color(0xFF2E7D32);
        if (lower.contains('pink'))   return const Color(0xFFF06292);
        if (lower.contains('black'))  return const Color(0xFF1A1A1A);
        if (lower.contains('white'))  return const Color(0xFFF5F5F5);
        if (lower.contains('grey') || lower.contains('gray')){
          return const Color(0xFF9E9E9E);
        }
        if (lower.contains('navy'))   return const Color(0xFF1A237E);
        if (lower.contains('brown'))  return const Color(0xFF6D4C41);
        if (lower.contains('cream') || lower.contains('beige')){
          return const Color(0xFFF5F0DC);
        }
        return const Color(0xFF9E9E9E); // default grey
    }
  }

  // CHECK IF COLOR IS LIGHT (for icon contrast)
  bool _isLightColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5;
  }

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<AppProvider>();
    final isWishlisted = provider.isWishlisted(widget.product.id);

    return Scaffold(

      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [

            // TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 14),
              child: Row(
                children: [

                  // BACK BUTTON
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42,
                      height: 42,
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

                  const Spacer(),

                  // WISHLIST BUTTON
                  GestureDetector(
                    onTap: () => provider.toggleWishlist(
                      widget.product,
                      selectedSize,
                      selectedColor,
                    ),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isWishlisted
                            ? const Color(0xFFFDECEA)
                            : const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        isWishlisted
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isWishlisted
                            ? const Color(0xFFE53935)
                            : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // SCROLLABLE BODY
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // PRODUCT IMAGE
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: AspectRatio(
                          aspectRatio: 4 / 5,
                          child: Image.network(
                            widget.product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFFF2F2F2),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // TITLE + PRICE
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.product.name.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: const Color(0xFF0D0D0D),
                              ),
                            ),
                          ),
                          Text(
                            '\$${widget.product.price.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF0D0D0D),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // DESCRIPTION
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        widget.product.description,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.7,
                          color: const Color(0xFF4A4A4A),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // =========================
                    // COLOR SELECTOR
                    // =========================
                    if (widget.product.colors.isNotEmpty) ...[

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Text(
                              'Color',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0D0D0D),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // SELECTED COLOR NAME LABEL
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F2F2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                selectedColor,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4A4A4A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // COLOR CHIPS — circle + name label
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: widget.product.colors.map((colorName) {

                            final parsedColor = _parseColor(colorName);
                            final isSelected = selectedColor == colorName;
                            final isLight = _isLightColor(parsedColor);

                            return GestureDetector(
                              onTap: () =>
                                  setState(() => selectedColor = colorName),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.black
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black
                                        : const Color(0xFFDDDDDD),
                                    width: isSelected ? 2 : 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          const BoxShadow(
                                            color: Color.fromRGBO(0, 0, 0, 0.15),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          )
                                        ]
                                      : [],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [

                                    // COLOR DOT
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: parsedColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isLight
                                              ? const Color(0xFFCCCCCC)
                                              : Colors.transparent,
                                          width: 1,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Icon(
                                              Icons.check,
                                              size: 11,
                                              color: isLight
                                                  ? Colors.black
                                                  : Colors.white,
                                            )
                                          : null,
                                    ),

                                    const SizedBox(width: 8),

                                    // COLOR NAME
                                    Text(
                                      colorName,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF333333),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 26),
                    ],

                    // =========================
                    // SIZE SELECTOR
                    // =========================
                    if (widget.product.sizes.isNotEmpty) ...[

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Text(
                              'Size',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0D0D0D),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // SELECTED SIZE LABEL
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F2F2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Selected: $selectedSize',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF4A4A4A),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: widget.product.sizes.map((size) {

                            final isSelected = selectedSize == size;

                            return GestureDetector(
                              onTap: () =>
                                  setState(() => selectedSize = size),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 64,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.black
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black
                                        : const Color(0xFFDDDDDD),
                                    width: isSelected ? 2 : 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          const BoxShadow(
                                            color: Color.fromRGBO(0, 0, 0, 0.15),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          )
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  size,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF555555),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 90),
                    ],
                  ],
                ),
              ),
            ),

            // BOTTOM BUTTONS
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Color.fromRGBO(128, 128, 128, 0.15),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [

                  // WISHLIST ICON BUTTON
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: IconButton(
                      icon: Icon(
                        isWishlisted
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isWishlisted
                            ? const Color(0xFFE53935)
                            : const Color(0xFF0D0D0D),
                      ),
                      onPressed: () => provider.toggleWishlist(
                        widget.product,
                        selectedSize,
                        selectedColor,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // ADD TO CART BUTTON
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<AppProvider>().addToCart(
                                widget.product,
                                selectedSize,
                                selectedColor,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${widget.product.name} added to cart!',
                                style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w500),
                              ),
                              backgroundColor: Colors.black,
                              duration: const Duration(seconds: 1),
                              action: SnackBarAction(
                                label: 'View Cart',
                                textColor: Colors.white,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const CartScreen()),
                                ),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          'ADD TO CART',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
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
