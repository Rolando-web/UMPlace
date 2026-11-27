import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'help_support_screen.dart';
import 'my_listings_screen.dart';
import 'edit_profile_screen.dart';
import 'saved_items_screen.dart';
import 'transactions_screen.dart';
import 'reviews_screen.dart';
import '../widgets/settings_widgets.dart';
import '../../../services/auth_service.dart';
import '../../../models/user_model.dart';
import '../../screens/auth_gate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';
    final uid = user?.uid ?? '';
    
    String name = 'User';
    String initial = 'U';
    
    if (email.isNotEmpty) {
      final parts = email.split('@');
      if (parts.isNotEmpty) {
        name = parts[0].replaceAll(RegExp(r'\.[0-9]+$'), '');
        if (name.isNotEmpty) {
          initial = name[0].toUpperCase();
        }
      }
    }

    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      name = user.displayName!;
      initial = name[0].toUpperCase();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB11A23), // UM Maroon
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: StreamBuilder<UserModel?>(
        stream: AuthService().userModelStream,
        builder: (context, userSnapshot) {
          final userData = userSnapshot.data;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFFB11A23),
                      backgroundImage: userData?.profileImageUrl != null ? NetworkImage(userData!.profileImageUrl!) : (user?.photoURL != null ? NetworkImage(user!.photoURL!) : null),
                      child: (userData?.profileImageUrl == null && user?.photoURL == null)
                        ? Text(initial, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))
                        : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(userData?.displayName ?? name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 2),
                          Text(email, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.shield, color: Colors.amber, size: 14),
                              const SizedBox(width: 4),
                              Text('${userData?.trustScore ?? 80}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              Text(' Trust Score', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Stats Row - Real data from Firestore
              Row(
                children: [
                  // Sold count
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('transactions').where('sellerId', isEqualTo: uid).where('status', isEqualTo: 'released').snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                        return SettingsStatBox(value: '$count', label: 'Sold', bgColor: Colors.blue.shade50, textColor: Colors.blue.shade700);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bought count
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('transactions').where('buyerId', isEqualTo: uid).where('status', isEqualTo: 'released').snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                        return SettingsStatBox(value: '$count', label: 'Bought', bgColor: Colors.green.shade50, textColor: Colors.green.shade700);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Reviews count
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('reviews').where('sellerId', isEqualTo: uid).snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                        return SettingsStatBox(value: '$count', label: 'Reviews', bgColor: Colors.yellow.shade50, textColor: Colors.orange.shade700);
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              SettingsMenuTile(
                icon: Icons.edit_outlined, 
                label: 'Edit Profile', 
                iconBgColor: Colors.red.shade50, 
                iconColor: const Color(0xFFB11A23),
                onTap: () async {
                  final fetchedUser = await AuthService().getUserData();
                  if (fetchedUser != null && context.mounted) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(user: fetchedUser)));
                  }
                }
              ),
              const SizedBox(height: 12),
              SettingsMenuTile(
                icon: Icons.inventory_2_outlined, 
                label: 'My Listings', 
                iconBgColor: Colors.blue.shade50, 
                iconColor: Colors.blue.shade700,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MyListingsScreen()));
                },
              ),
              const SizedBox(height: 12),
              SettingsMenuTile(
                icon: Icons.history_outlined, 
                label: 'Transactions', 
                iconBgColor: Colors.orange.shade50, 
                iconColor: Colors.orange.shade700,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TransactionsScreen()));
                },
              ),
              const SizedBox(height: 12),
              SettingsMenuTile(
                icon: Icons.bookmark_border, 
                label: 'Saved Items', 
                iconBgColor: Colors.green.shade50, 
                iconColor: Colors.green.shade700,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedItemsScreen()));
                }
              ),
              const SizedBox(height: 12),
              SettingsMenuTile(
                icon: Icons.star_border, 
                label: 'Reviews', 
                iconBgColor: Colors.yellow.shade50, 
                iconColor: Colors.orange.shade700,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewsScreen()));
                },
              ),
              
              const SizedBox(height: 24),
              
              // Account Section
              const Text('Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              SettingsAccountTile(icon: Icons.notifications_none, label: 'Notifications', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notifications settings coming soon')));
              }),
              const SizedBox(height: 8),
              SettingsAccountTile(icon: Icons.lock_outline, label: 'Privacy & Security', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Privacy & Security settings coming soon')));
              }),
              const SizedBox(height: 8),
              SettingsAccountTile(icon: Icons.shield_outlined, label: 'Trust & Safety', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trust & Safety guidelines coming soon')));
              }),
              const SizedBox(height: 8),
              SettingsAccountTile(icon: Icons.help_outline, label: 'Help & Support', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen()));
              }),
              
              const SizedBox(height: 24),
              
              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await AuthService().signOut();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const AuthGate()),
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout, color: Color(0xFFB11A23)),
                  label: const Text('Logout', style: TextStyle(color: Color(0xFFB11A23))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}
