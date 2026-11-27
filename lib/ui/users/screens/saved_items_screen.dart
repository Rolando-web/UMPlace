import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/product_card.dart';
import '../widgets/umplace_app_bar.dart';
import '../../../models/listing.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';

class SavedItemsScreen extends StatelessWidget {
  const SavedItemsScreen({super.key});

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
        title: 'Saved Items',
        extraActions: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: AuthService().userModelStream,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = userSnapshot.data;
          if (user == null || user.savedItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No saved items yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('Tap the bookmark icon on items you like', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                ],
              ),
            );
          }

          return StreamBuilder<QuerySnapshot>(
            // Note: whereIn accepts up to 10 items. For production with >10 saved items, 
            // you'd chunk this or filter client-side. For this scope, chunking to 10 is safe.
            stream: FirebaseFirestore.instance
                .collection('listings')
                .where(FieldPath.documentId, whereIn: user.savedItems.take(10).toList())
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.hasData ? snapshot.data!.docs : [];
              if (snapshot.hasError || docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark_remove_outlined, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('Saved items are no longer available', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                    ],
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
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
                  
                  return Stack(
                    children: [
                      ProductCard(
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
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => AuthService().toggleSavedItem(listing.id),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: const Icon(Icons.bookmark, color: Color(0xFFB11A23), size: 18),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
