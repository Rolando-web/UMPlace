import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/transaction.dart';
import '../../../services/auth_service.dart';
import '../../../services/paymongo_service.dart';
import '../widgets/transactions_widgets.dart';
import '../widgets/review_widgets.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = AuthService().currentUserId;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFB11A23),
          title: const Text('My Transactions',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Purchases'),
              Tab(text: 'Sales'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTransactionList(context, currentUserId, isBuyer: true),
            _buildTransactionList(context, currentUserId, isBuyer: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, String? userId,
      {required bool isBuyer}) {
    if (userId == null) {
      return const Center(child: Text('You must be logged in to view transactions.'));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where(isBuyer ? 'buyerId' : 'sellerId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error loading transactions: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text('No transactions yet', style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          );
        }

        final transactions = docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final tx = transactions[index];
            return TransactionCard(
              tx: tx,
              isBuyer: isBuyer,
              onConfirmReceipt: () => _confirmReceipt(context, tx),
              onLeaveReview: (isBuyer && tx.status == 'released')
                  ? () => _openReviewModal(context, tx)
                  : null,
            );
          },
        );
      },
    );
  }

  void _openReviewModal(BuildContext context, TransactionModel tx) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReviewModal(tx: tx),
    );
  }

  void _confirmReceipt(BuildContext context, TransactionModel tx) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Receipt?'),
        content: const Text(
          'By confirming, you agree that you have received the item and it is in the described condition. This will release the funds to the seller and cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await PaymongoService.releaseFunds(tx.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Funds released successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
                // Automatically prompt review after confirming receipt
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => ReviewModal(tx: tx),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm & Release'),
          ),
        ],
      ),
    );
  }
}
