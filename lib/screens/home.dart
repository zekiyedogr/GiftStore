import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import '../widgets/product_card.dart';

import 'product_detail.dart';
import '../app_colors.dart';
import 'cart.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ProductService productService = ProductService();
  final TextEditingController searchController =TextEditingController();

  late Future<List<Product>> productsFuture;
  String selectedCategory = 'all';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    productsFuture = productService.fetchProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Discover',
          style: TextStyle(color: AppColors.primary, fontSize: 23, fontWeight: FontWeight.bold ),
        ),        
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedBuilder(
              animation: CartService.instance,
              builder: (context, child) {
                final count = CartService.instance.itemCount;

                return IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CartScreen()),
                    );
                  },
                  icon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    backgroundColor: AppColors.accent,
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],

      ),

      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          if (snapshot.hasError)
            return Center(child: Text('Hata: ${snapshot.error}'));

          final products = snapshot.data ?? [];

          final categories = [
            'all',
            ...products.map((p) => p.category).toSet(),
          ];

          final filteredProducts = products.where((product) {
            final matchesSearch = product.title.toLowerCase().contains(searchQuery.toLowerCase());
            final matchesCategory = selectedCategory == 'all' || product.category == selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: const Text(
                    'Find your perfect device.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric( horizontal: 16, vertical: 8 ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search products',
                      hintStyle: const TextStyle(color: AppColors.secondaryText,fontSize: 13,),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.secondaryText,
                        size: 20
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selectedCategory == category;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4 ),
                        child: ChoiceChip(
                          label: Text(category == 'all' ? 'All' : category),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          selectedColor: AppColors.accent,
                          backgroundColor: AppColors.surface,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w500
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Image.asset('assets/images/banner.png', width: double.infinity, fit: BoxFit.contain),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(
                    'Products (${filteredProducts.length})',
                    style: const TextStyle(fontSize: 18, color: AppColors.primary,fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              
              if (filteredProducts.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('No products found.'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(
                            product: product,                            
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  settings: RouteSettings(arguments: product),
                                  builder: (context) => const ProductDetail(),
                                ),
                              );
                            },
                          );
                      },
                      childCount: filteredProducts.length,
                    ),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
