import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 400;
    final hPad = isSmall ? 14.0 : 20.0;

    return Scaffold(
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: kPrimaryGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Photo de John Moka
                      Container(
                        width: isSmall ? 100 : 120,
                        height: isSmall ? 100 : 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/john_moka.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF4A90E2), Color(0xFF9B59B6)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'JM',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isSmall ? 30 : 36,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        kDeveloperName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isSmall ? 20 : 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          kDeveloperField,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isSmall ? 11 : 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(hPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // About Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isSmall ? 16 : 20),
                    decoration: BoxDecoration(
                      color: isDark ? kCardDark : kCardLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'À propos',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Je suis $kDeveloperName, étudiant en informatique à l\'$kDeveloperUniversity. '
                          'Passionné par le développement mobile et l\'intelligence artificielle, '
                          'j\'ai conçu cette application pour offrir une solution professionnelle de gestion '
                          'des finances personnelles.\n\n'
                          'L\'UOB est reconnue pour son excellence académique et sa contribution au '
                          'développement technologique en RD Congo.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.6,
                            color: isDark ? kSubtextDark : kSubtextLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _SectionTitle(title: 'Coordonnées'),
                  const SizedBox(height: 12),
                  
                  _ContactTile(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: kDeveloperEmail,
                    onTap: () => _launchUrl('mailto:$kDeveloperEmail'),
                  ),
                  _ContactTile(
                    icon: FontAwesomeIcons.whatsapp,
                    label: 'WhatsApp',
                    value: kDeveloperWhatsApp,
                    onTap: () => _launchUrl('https://wa.me/243981430687'),
                  ),
                  
                  const SizedBox(height: 24),

                  _SectionTitle(title: 'Réseaux Sociaux'),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _SocialButton(
                        icon: FontAwesomeIcons.linkedinIn,
                        label: 'LinkedIn',
                        color: const Color(0xFF0077B5),
                        onTap: () => _launchUrl(kDeveloperLinkedIn),
                      ),
                      _SocialButton(
                        icon: FontAwesomeIcons.xTwitter,
                        label: 'X (Twitter)',
                        color: Colors.black,
                        onTap: () => _launchUrl(kDeveloperX),
                      ),
                      _SocialButton(
                        icon: FontAwesomeIcons.facebookF,
                        label: 'Facebook',
                        color: const Color(0xFF1877F2),
                        onTap: () => _launchUrl(kDeveloperFacebook),
                      ),
                      _SocialButton(
                        icon: FontAwesomeIcons.github,
                        label: 'GitHub',
                        color: const Color(0xFF24292E),
                        onTap: () => _launchUrl(kDeveloperGithub),
                      ),
                      _SocialButton(
                        icon: FontAwesomeIcons.pinterestP,
                        label: 'Pinterest',
                        color: const Color(0xFFE60023),
                        onTap: () => _launchUrl(kDeveloperPinterest),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  _SectionTitle(title: 'Informations'),
                  const SizedBox(height: 12),
                  _InfoCard(
                      label: 'Spécialité', value: kDeveloperField),
                  _InfoCard(label: 'Ville', value: 'Bukavu, RD Congo'),
                  _InfoCard(label: 'Université', value: kDeveloperUniversity),
                  
                  const SizedBox(height: 48),

                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Développé avec professionnalisme par $kDeveloperName',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? kSubtextDark : kSubtextLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '© 2026 Tous droits réservés',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            color: isDark ? kSubtextDark : kSubtextLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? kCardDark : kCardLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimaryColor, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 11, color: isDark ? kSubtextDark : kSubtextLight)),
                  Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: isDark ? kSubtextDark : kSubtextLight),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  const _InfoCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? kCardDark : kCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: isDark ? kSubtextDark : kSubtextLight)),
          Flexible(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}