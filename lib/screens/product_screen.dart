import 'dart:async';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/search_bar.dart';
import '../widgets/category_tabs.dart';
import '../widgets/product_card.dart';
import '../widgets/pagination.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ApiService api = ApiService();

  List<Product> products = [];
  List<String> categories = [];

  int currentPage = 0;
  final int limit = 8;

  String selectedCategory = "All";

  bool isLoading = true;

  Timer? debounce;

  @override
  void initState() {
    super.initState();
    loadProducts();
    loadCategories();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
    });

    final data = await api.fetchProducts(
      limit: limit,
      skip: currentPage * limit,
    );

    setState(() {
      products = data;
      isLoading = false;
    });
  }

  Future<void> loadCategories() async {
    final data = await api.fetchCategories();

    setState(() {
      categories = ["All", ...data];
    });
  }

  void search(String value) {
    debounce?.cancel();

    debounce = Timer(
      const Duration(milliseconds: 500),
      () async {
        if (value.trim().isEmpty) {
          currentPage = 0;
          loadProducts();
          return;
        }

        final data = await api.searchProducts(value);

        setState(() {
          products = data;
        });
      },
    );
  }

  void selectCategory(String category) async {
    setState(() {
      selectedCategory = category;
      currentPage = 0;
      isLoading = true;
    });

    if (category == "All") {
      loadProducts();
      return;
    }

    final data = await api.getProductsByCategory(category);

    setState(() {
      products = data;
      isLoading = false;
    });
  }

  void nextPage() {
    currentPage++;
    loadProducts();
  }

  void previousPage() {
    if (currentPage == 0) return;

    currentPage--;
    loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Products",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),

      body: Column(
        children: [

          SearchBarWidget(
            onChanged: search,
          ),

          const SizedBox(height: 5),

          CategoryTabs(
            categories: categories,
            selected: selectedCategory,
            onSelected: selectCategory,
          ),

          const SizedBox(height: 12),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    itemCount: products.length,

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,

                      crossAxisSpacing: 14,

                      mainAxisSpacing: 16,

                      childAspectRatio: 0.58,
                    ),

                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: products[index],
                      );
                    },
                  ),
          ),

          PaginationWidget(
            currentPage: currentPage,
            onNext: nextPage,
            onPrevious: previousPage,
          ),
        ],
      ),
    );
  }
}