import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../../models/product.dart';
import '../../services/firestore_service.dart';

import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';
import '../wishlist_screen.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final _searchCtrl = TextEditingController();

  final FirestoreService firestoreService =
      FirestoreService();

  final List<Map<String, dynamic>> _categories = [

    {
      'label': 'MEN',
      'key': 'men',
      'image': 'assets/images/image1.webp'
    },

    {
      'label': 'WOMEN',
      'key': 'women',
      'image': 'assets/images/image6.jpg'
    },

    {
      'label': 'KIDS',
      'key': 'kids',
      'image': 'assets/images/image11.jpg'
    },

    {
      'label': 'BEAUTY',
      'key': 'beauty',
      'image': 'assets/images/image14.jpg'
    },
  ];

  @override
  void dispose() {

    _searchCtrl.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final cart =
        context.watch<AppProvider>();

    return Scaffold(

      backgroundColor: Colors.white,

      body: SafeArea(

        child: StreamBuilder<List<Product>>(

          stream:
              firestoreService.getProducts(),

          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {

              return const Center(
                child:
                    CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {

              return Center(
                child:
                    Text('Error: ${snapshot.error}'),
              );
            }

            final allProducts =
                snapshot.data ?? [];

            // =========================
            // SEARCH FILTER
            // =========================

            final query =
                _searchCtrl.text
                    .trim()
                    .toLowerCase();

            final products =
                query.isEmpty

                    ? allProducts

                    : allProducts.where((product) {

                        final name =
                            product.name
                                .toString()
                                .toLowerCase()
                                .trim();

                        final category =
                            product.category
                                .toString()
                                .toLowerCase()
                                .trim();

                        return name.contains(query) ||
                            category.contains(query);

                      }).toList();

            // =========================
            // CATEGORY FILTERS
            // =========================

            final menProducts =
                products.where((p) {

              return p.category
                      .toLowerCase()
                      .trim() ==
                  'men';

            }).toList();

            final womenProducts =
                products.where((p) {

              return p.category
                      .toLowerCase()
                      .trim() ==
                  'women';

            }).toList();

            final kidsProducts =
                products.where((p) {

              return p.category
                      .toLowerCase()
                      .trim() ==
                  'kids';

            }).toList();

            final beautyProducts =
                products.where((p) {

              return p.category
                      .toLowerCase()
                      .trim() ==
                  'beauty';

            }).toList();

            return CustomScrollView(

              slivers: [

                // =========================
                // APP BAR
                // =========================

                SliverToBoxAdapter(

                  child: Padding(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),

                    child: Row(

                      children: [

                        Text(

                          'AMR Fashion',

                          style:
                              GoogleFonts.playfairDisplay(

                            fontSize: 26,

                            fontWeight:
                                FontWeight.bold,

                            color:
                                const Color(0xFF0D0D0D),
                          ),
                        ),

                        const Spacer(),

                        IconButton(

                          icon: const Icon(
                            Icons.favorite_border,
                          ),

                          onPressed: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>
                                    const WishlistScreen(),
                              ),
                            );
                          },
                        ),

                        Stack(

                          children: [

                            IconButton(

                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                              ),

                              onPressed: () {

                                Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        const CartScreen(),
                                  ),
                                );
                              },
                            ),

                            if (cart.cartCount > 0)

                              Positioned(

                                right: 6,
                                top: 6,

                                child: Container(

                                  padding:
                                      const EdgeInsets.all(3),

                                  decoration:
                                      const BoxDecoration(

                                    color:
                                        Color(0xFFE53935),

                                    shape:
                                        BoxShape.circle,
                                  ),

                                  child: Text(

                                    '${cart.cartCount}',

                                    style:
                                        GoogleFonts.inter(

                                      fontSize: 9,

                                      color:
                                          Colors.white,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        IconButton(

                          icon: const Icon(
                            Icons.person_outline,
                          ),

                          onPressed: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>
                                    const ProfileScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // =========================
                // SEARCH BAR
                // =========================

                SliverToBoxAdapter(

                  child: Padding(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    child: TextField(

                      controller: _searchCtrl,

                      onChanged: (_) {

                        setState(() {});
                      },

                      decoration: InputDecoration(

                        filled: true,

                        fillColor:
                            const Color(0xFFF2F2F2),

                        prefixIcon: const Icon(

                          Icons.search,

                          color:
                              Color(0xFF888888),

                          size: 20,
                        ),

                        suffixIcon:
                            _searchCtrl.text.isNotEmpty

                                ? IconButton(

                                    icon: const Icon(
                                      Icons.clear,
                                      size: 18,
                                    ),

                                    onPressed: () {

                                      _searchCtrl.clear();

                                      setState(() {});
                                    },
                                  )

                                : null,

                        hintText:
                            'Search products',

                        hintStyle:
                            GoogleFonts.inter(

                          color:
                              const Color(0xFF888888),

                          fontSize: 13,
                        ),

                        border: OutlineInputBorder(

                          borderRadius:
                              BorderRadius.circular(30),

                          borderSide:
                              BorderSide.none,
                        ),

                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 16),
                ),

                // =========================
                // CATEGORIES
                // =========================

                SliverToBoxAdapter(

                  child: Padding(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    child: GridView.count(

                      crossAxisCount: 2,

                      shrinkWrap: true,

                      physics:
                          const NeverScrollableScrollPhysics(),

                      crossAxisSpacing: 10,

                      mainAxisSpacing: 10,

                      childAspectRatio: 1.1,

                      children:
                          _categories.map((cat) {

                        return GestureDetector(

                          onTap: () {

                            Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (_) =>
                                    CategoryScreen(

                                  category:
                                      cat['key'],

                                  label:
                                      cat['label'],
                                ),
                              ),
                            );
                          },

                          child: ClipRRect(

                            borderRadius:
                                BorderRadius.circular(8),

                            child: Stack(

                              fit: StackFit.expand,

                              children: [

                                Image.asset(
                                  cat['image'],
                                  fit: BoxFit.cover,
                                ),

                                Container(

                                  decoration:
                                      BoxDecoration(

                                    gradient:
                                        LinearGradient(

                                      begin:
                                          Alignment.topCenter,

                                      end:
                                          Alignment.bottomCenter,

                                      colors: [

                                        Colors.transparent,

                                        const Color.fromRGBO(
                                          0,
                                          0,
                                          0,
                                          0.6,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Positioned(

                                  bottom: 12,
                                  left: 12,

                                  child: Text(

                                    cat['label'],

                                    style:
                                        GoogleFonts.inter(

                                      fontSize: 14,

                                      fontWeight:
                                          FontWeight.bold,

                                      color:
                                          Colors.white,

                                      letterSpacing:
                                          1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 24),
                ),

                // =========================
                // TITLE
                // =========================

                SliverToBoxAdapter(

                  child: Center(

                    child: Text(

                      'New Arrivals',

                      style:
                          GoogleFonts.playfairDisplay(

                        fontSize: 22,

                        fontWeight:
                            FontWeight.bold,

                        color:
                            const Color(0xFF0D0D0D),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 16),
                ),

                // =========================
                // SEARCH RESULTS
                // =========================

                if (_searchCtrl.text.isNotEmpty) ...[

                  if (products.isEmpty)

                    SliverToBoxAdapter(

                      child: Padding(

                        padding:
                            const EdgeInsets.all(40),

                        child: Center(

                          child: Text(

                            'No products found',

                            style:
                                GoogleFonts.inter(

                              fontSize: 14,

                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    )

                  else

                    _buildSection(
                      'Search Results',
                      products,
                    ),

                ] else ...[

                  if (menProducts.isNotEmpty)

                    _buildSection(
                      "Men's Collection",
                      menProducts,
                    ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 20),
                  ),

                  if (womenProducts.isNotEmpty)

                    _buildSection(
                      "Women's Collection",
                      womenProducts,
                    ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 20),
                  ),

                  if (kidsProducts.isNotEmpty)

                    _buildSection(
                      "Kids' Collection",
                      kidsProducts,
                    ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 20),
                  ),

                  if (beautyProducts.isNotEmpty)

                    _buildSection(
                      'Beauty',
                      beautyProducts,
                    ),
                ],

                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSection(
    String title,
    List<Product> products,
  ) {

    return SliverToBoxAdapter(

      child: Padding(

        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
        ),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Container(

              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),

              decoration: BoxDecoration(

                color:
                    const Color(0xFF0D0D0D),

                borderRadius:
                    BorderRadius.circular(20),
              ),

              child: Text(

                title,

                style: GoogleFonts.inter(

                  fontSize: 12,

                  color: Colors.white,

                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),

            GridView.builder(

              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              itemCount: products.length,

              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(

                crossAxisCount: 2,

                crossAxisSpacing: 12,

                mainAxisSpacing: 12,

                childAspectRatio: 0.75,
              ),

              itemBuilder: (context, index) {

                return _ProductCard(
                  product: products[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =========================
// PRODUCT CARD
// =========================

class _ProductCard extends StatelessWidget {

  final Product product;

  const _ProductCard({
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: () {

        Navigator.pushNamed(

          context,
          '/product',

          arguments: product,
        );
      },

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Expanded(

            child: ClipRRect(

              borderRadius:
                  BorderRadius.circular(8),

              child: Image.network(

                product.imageUrl,

                fit: BoxFit.cover,

                width: double.infinity,

                errorBuilder: (_, _, _) {

                  return Container(
                    color: Colors.grey.shade300,
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(

            product.name,

            maxLines: 1,

            overflow:
                TextOverflow.ellipsis,

            style: GoogleFonts.inter(

              fontSize: 12,

              fontWeight:
                  FontWeight.w600,

              color:
                  const Color(0xFF0D0D0D),
            ),
          ),

          Text(

            '\$${product.price.toStringAsFixed(2)}',

            style: GoogleFonts.inter(

              fontSize: 12,

              color:
                  const Color(0xFF4A4A4A),
            ),
          ),
        ],
      ),
    );
  }
}