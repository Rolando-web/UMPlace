import 'package:flutter/material.dart';
import '../widgets/umplace_app_bar.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: UMPlaceAppBar(
        title: 'Help & Support',
        extraActions: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Text('UMPlace Support Center', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Find answers to common questions about UMPlace.', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          const SizedBox(height: 32),
          
          _buildFaqItem(
            'How does the Escrow Payment Work?',
            'UMPlace uses PayMongo for secure transactions. When a buyer pays, the money is held safely in escrow. Once the buyer confirms they received the item, the funds are released to the seller\'s linked e-wallet minus the 5% platform fee. This ensures complete safety for both parties.',
          ),
          
          _buildFaqItem(
            'What is the Trust Score System?',
            'Every user starts with a Trust Score of 80. Verifying your student ID adds +20 points. Your score determines how many active listings you can have. Good ratings increase your score, while 1-star ratings decrease your score. If your score falls below 60, your account will be restricted.',
          ),
          
          _buildFaqItem(
            'How do I verify my Student ID?',
            'Go to your Profile and click "Verify Student ID". You will need to upload a clear photo of your latest UM Student ID. An admin will review it and once approved, you will get a verified badge and a +20 Trust Score boost.',
          ),
          
          _buildFaqItem(
            'What happens if I report a listing?',
            'If you find a suspicious listing, you can report it using the Report button on the product details page. Our admin team will review the listing and either reject it or submit it to the discipline office for further action.',
          ),
          
          const SizedBox(height: 48),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Icon(Icons.mail_outline, size: 48, color: Color(0xFFB11A23)),
                const SizedBox(height: 16),
                const Text('Still need help?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Contact the UMPlace administration team directly for further assistance.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact feature coming soon')));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB11A23),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Contact Us', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(answer, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
        ],
      ),
    );
  }
}
