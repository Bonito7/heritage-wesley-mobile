import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_i18n.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({
    super.key,
    this.langCode = AppI18n.defaultLanguage,
    this.langListenable,
  });

  /// Code de langue à utiliser (fr par défaut).
  final String langCode;

  /// Si fourni, l'écran suit en direct les changements de langue de
  /// l'application (ex. changement effectué dans l'application web).
  final ValueListenable<String>? langListenable;

  @override
  Widget build(BuildContext context) {
    final listenable = langListenable;
    if (listenable == null) {
      return _buildScreen(context, langCode);
    }
    return ValueListenableBuilder<String>(
      valueListenable: listenable,
      builder: (context, lang, _) => _buildScreen(context, lang),
    );
  }

  Widget _buildScreen(BuildContext context, String lang) {
    String t(String key) => AppI18n.t(lang, key);
    return Directionality(
      textDirection: AppI18n.textDirectionOf(lang),
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF8F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFb45309),
          foregroundColor: Colors.white,
          title: Text(
            t('privacyTitle'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          leading: BackButton(
            color: Colors.white,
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
                            t('appTitle'),
                            style: TextStyle(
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
                      t('lastUpdated'),
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Introduction
              _buildSection(
                icon: Icons.info_outline_rounded,
                title: t('s1Title'),
                content: t('s1Content'),
              ),

              _buildSection(
                icon: Icons.person_outline_rounded,
                title: t('s2Title'),
                content: t('s2Content'),
              ),

              _buildSection(
                icon: Icons.data_usage_rounded,
                title: t('s3Title'),
                content: t('s3Content'),
              ),

              _buildSection(
                icon: Icons.wifi_rounded,
                title: t('s4Title'),
                content: t('s4Content'),
              ),

              _buildSection(
                icon: Icons.web_rounded,
                title: t('s5Title'),
                content: t('s5Content'),
              ),

              _buildSection(
                icon: Icons.security_rounded,
                title: t('s6Title'),
                content: t('s6Content'),
              ),

              _buildSection(
                icon: Icons.child_care_rounded,
                title: t('s7Title'),
                content: t('s7Content'),
              ),

              _buildSection(
                icon: Icons.update_rounded,
                title: t('s8Title'),
                content: t('s8Content'),
              ),

              _buildSection(
                icon: Icons.mail_outline_rounded,
                title: t('s9Title'),
                content: t('s9Content'),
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
                  t('footer'),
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
                child: Icon(icon, color: const Color(0xFFb45309), size: 20),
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
