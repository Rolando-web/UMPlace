import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/report_listing_widgets.dart';

class ReportListingScreen extends StatefulWidget {
  final String listingId;
  final String title;
  final String sellerName;
  final String price;
  final String? imageUrl;

  const ReportListingScreen({
    super.key,
    required this.listingId,
    required this.title,
    required this.sellerName,
    required this.price,
    this.imageUrl,
  });

  @override
  State<ReportListingScreen> createState() => _ReportListingScreenState();
}

class _ReportListingScreenState extends State<ReportListingScreen> {
  String? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _reasons = [
    {'icon': Icons.search, 'title': 'Selling Lost & Found Items', 'color': Colors.grey.shade700},
    {'icon': Icons.local_police_outlined, 'title': 'Suspected Stolen Item', 'color': Colors.red},
    {'icon': Icons.warning_amber_rounded, 'title': 'Fraudulent Listing', 'color': Colors.amber},
    {'icon': Icons.block, 'title': 'Inappropriate Content', 'color': Colors.red.shade700},
    {'icon': Icons.email_outlined, 'title': 'Spam or Duplicate', 'color': Colors.blue.shade300},
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _determineSeverity(String reason) {
    if (reason == 'Suspected Stolen Item' || reason == 'Inappropriate Content') {
      return 'CRITICAL';
    }
    if (reason == 'Fraudulent Listing') {
      return 'HIGH';
    }
    if (reason == 'Selling Lost & Found Items') {
      return 'MEDIUM';
    }
    return 'LOW'; // Spam or duplicate
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final reporterId = user?.uid ?? 'anonymous';
      String reporterName = 'Anonymous';
      if (user != null) {
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          reporterName = user.displayName!;
        } else if (user.email != null) {
          reporterName = user.email!.split('@')[0];
        }
      }

      final reportData = {
        'listingId': widget.listingId,
        'title': widget.title,
        'sellerName': widget.sellerName,
        'reporterId': reporterId,
        'reporterName': reporterName,
        'category': _selectedReason,
        'description': _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : 'Reported for: $_selectedReason',
        'status': 'pending',
        'severity': _determineSeverity(_selectedReason!),
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('reports').add(reportData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report submitted successfully. Thank you for keeping UMPlace safe!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit report: $e'),
            backgroundColor: const Color(0xFFB11A23),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Report Listing', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Warning Block
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: Colors.red.shade900, fontSize: 13),
                            children: const [
                              TextSpan(text: 'Important: ', style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(text: 'False reports may result in account suspension. Only report genuine concerns.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Listing Preview
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reporting Listing:', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: widget.imageUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      widget.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
                                    ),
                                  )
                                : const Icon(Icons.image, color: Colors.grey),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('Seller: ${widget.sellerName}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(widget.price, style: const TextStyle(color: Color(0xFFB11A23), fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                const Text('Why are you reporting this listing?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                
                ..._reasons.map((reason) {
                  return ReasonOption(
                    reason: reason,
                    isSelected: _selectedReason == reason['title'],
                    onTap: () {
                      setState(() {
                        _selectedReason = reason['title'];
                      });
                    },
                  );
                }),

                const SizedBox(height: 24),
                const Text('Additional Details (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Please provide any additional details that might help our admin team review this report...',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFB11A23)),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedReason != null && !_isSubmitting ? _submitReport : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB11A23),
                      disabledBackgroundColor: Colors.red.shade200,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Submit Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Your identity will be kept confidential', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
