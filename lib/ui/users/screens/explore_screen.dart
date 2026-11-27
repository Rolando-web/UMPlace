import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/category_chip.dart';
import '../widgets/product_card.dart';
import '../widgets/umplace_app_bar.dart';
import '../../../models/listing.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Books & Notes',
    'Clothing',
    'Electronics',
  ];

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UMPlaceAppBar(
        title: 'Explore',
        extraActions: [
          IconButton(icon: const Icon(Icons.tune, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: const InputDecoration(
                  hintText: 'Search all listings by title or category...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          
          // Categories
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: CategoryChip(
                    label: cat,
                    isSelected: _selectedCategory == cat,
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Results Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('listings').snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.hasData 
                        ? snapshot.data!.docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            if (data['status'] != 'active') return false;
                            
                            if (_selectedCategory != 'All' && data['category'] != _selectedCategory) {
                              return false;
                            }
                            
                            if (_searchQuery.trim().isNotEmpty) {
                              final title = (data['title'] as String?)?.toLowerCase() ?? '';
                              final category = (data['category'] as String?)?.toLowerCase() ?? '';
                              final query = _searchQuery.trim().toLowerCase();
                              
                              if (!title.contains(query) && !category.contains(query)) {
                                return false;
                              }
                            }
                            return true;
                          }).length
                        : 0;
                    return Text('$count listings found', style: TextStyle(color: Colors.grey.shade600));
                  },
                ),
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: Color(0xFFB11A23)),
                    SizedBox(width: 4),
                    Text('UM Campus', style: TextStyle(color: Color(0xFFB11A23), fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('listings')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allDocs = snapshot.hasData ? snapshot.data!.docs : [];
                final docs = allDocs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['status'] != 'active') return false;
                  
                  if (_selectedCategory != 'All' && data['category'] != _selectedCategory) {
                    return false;
                  }
                  
                  if (_searchQuery.trim().isNotEmpty) {
                    final title = (data['title'] as String?)?.toLowerCase() ?? '';
                    final category = (data['category'] as String?)?.toLowerCase() ?? '';
                    final query = _searchQuery.trim().toLowerCase();
                    
                    if (!title.contains(query) && !category.contains(query)) {
                      return false;
                    }
                  }
                  return true;
                }).toList();

                if (snapshot.hasError || docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty && _selectedCategory == 'All' 
                            ? 'No Active Listing' 
                            : 'No matching listings found', 
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 16)
                        ),
                        if (_searchQuery.isEmpty && _selectedCategory == 'All') ...[
                          const SizedBox(height: 8),
                          Text('Be the first to post!', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                        ],
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final listing = Listing.fromFirestore(docs[index]);
                    final sellerDisplay = listing.sellerName.isNotEmpty ? listing.sellerName : 'Unknown';
                    final sellerInitial = sellerDisplay.isNotEmpty ? sellerDisplay[0].toUpperCase() : '?';
                    
                    return ProductCard(
                      category: listing.category,
                      title: listing.title,
                      price: '₱${listing.price.toStringAsFixed(0)}',
                      isNegotiable: false,
                      sellerInitials: sellerInitial,
                      sellerName: sellerDisplay,
                      rating: '5.0',
                      time: _timeAgo(listing.createdAt),
                      imageFallbackColor: Colors.grey.shade300,
                      images: listing.images,
                      listingId: listing.id,
                      sellerId: listing.sellerId,
                      description: listing.description,
                      condition: listing.condition,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
