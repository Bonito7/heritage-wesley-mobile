import 'package:flutter/material.dart';
import 'l10n/app_strings.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppText.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFb45309),
        foregroundColor: Colors.white,
        title: Text(
          strings.t('privacy_title'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFb45309), Color(0xFFd97706)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFb45309).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.privacy_tip_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.t('app_name'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.t('privacy_updated'),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Introduction
            _buildSection(
              icon: Icons.info_outline_rounded,
              title: strings.t('privacy_s1_title'),
              content: strings.t('privacy_s1_body'),
            ),
            _buildSection(
              icon: Icons.person_outline_rounded,
              title: strings.t('privacy_s2_title'),
              content: strings.t('privacy_s2_body'),
            ),
            _buildSection(
              icon: Icons.data_usage_rounded,
              title: strings.t('privacy_s3_title'),
              content: strings.t('privacy_s3_body'),
            ),
            _buildSection(
              icon: Icons.wifi_rounded,
              title: strings.t('privacy_s4_title'),
              content: strings.t('privacy_s4_body'),
            ),
            _buildSection(
              icon: Icons.web_rounded,
              title: strings.t('privacy_s5_title'),
              content: strings.t('privacy_s5_body'),
            ),
            _buildSection(
              icon: Icons.security_rounded,
              title: strings.t('privacy_s6_title'),
              content: strings.t('privacy_s6_body'),
            ),
            _buildSection(
              icon: Icons.child_care_rounded,
              title: strings.t('privacy_s7_title'),
              content: strings.t('privacy_s7_body'),
            ),
            _buildSection(
              icon: Icons.update_rounded,
              title: strings.t('privacy_s8_title'),
              content: strings.t('privacy_s8_body'),
            ),
            _buildSection(
              icon: Icons.mail_outline_rounded,
              title: strings.t('privacy_s9_title'),
              content: strings.t('privacy_s9_body'),
            ),

            const SizedBox(height: 16),

            // Pied de page
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5EDE4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFb45309).withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                strings.t('privacy_footer'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF78350F),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFb45309).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFb45309),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF374151),
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
