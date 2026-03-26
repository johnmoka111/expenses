import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _floatController;
  late AnimationController _fadeController;
  late Animation<double> _floatAnimation;
  late Animation<double> _fadeAnimation;

  static const List<_OnboardData> _pages = [
    _OnboardData(
      svgAsset: 'assets/svg/onboard1.svg',
      title: 'Gérez vos finances\nfacilement',
      subtitle:
          'Suivez toutes vos dépenses en temps réel. Gardez le contrôle de votre argent avec le Franc Congolais et le Dollar américain.',
      gradientColors: [Color(0xFF6C63FF), Color(0xFF9A62FF)],
      accentColor: Color(0xFF9A62FF),
    ),
    _OnboardData(
      svgAsset: 'assets/svg/onboard2.svg',
      title: 'Analysez vos\ndépenses en détail',
      subtitle:
          'Des graphiques clairs et intuitifs pour comprendre où va votre argent. Comparaisons mensuelles et répartitions par catégorie.',
      gradientColors: [Color(0xFFFF6584), Color(0xFFFFB347)],
      accentColor: Color(0xFFFFB347),
    ),
    _OnboardData(
      svgAsset: 'assets/svg/onboard3.svg',
      title: 'Atteignez vos\nobjectifs d\'épargne',
      subtitle:
          'Définissez des objectifs d\'épargne personnalisés et suivez votre progression. Chaque petit pas vous rapproche de vos rêves !',
      gradientColors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
      accentColor: Color(0xFF43E97B),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _floatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _fadeController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) {
            return FadeTransition(opacity: anim, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _fadeController.reset();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
      _fadeController.forward();
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final data = _pages[_currentPage];
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0E17),
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  data.gradientColors[0].withValues(alpha: 0.15),
                  const Color(0xFF0F0E17),
                  const Color(0xFF0F0E17),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Floating background circles
          Positioned(
            top: -60,
            right: -60,
            child: AnimatedBuilder(
              animation: _floatAnimation,
              builder: (_, __) => Transform.translate(
                offset: Offset(0, _floatAnimation.value * 0.5),
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: data.gradientColors[0].withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -80,
            child: AnimatedBuilder(
              animation: _floatAnimation,
              builder: (_, __) => Transform.translate(
                offset: Offset(0, -_floatAnimation.value * 0.3),
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: data.gradientColors[1].withValues(alpha: 0.07),
                  ),
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Page indicator
                      Row(
                        children: List.generate(_pages.length, (i) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            margin: const EdgeInsets.only(right: 6),
                            width: i == _currentPage ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? data.accentColor
                                  : Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      // Skip button
                      TextButton(
                        onPressed: _completeOnboarding,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.08),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Text(
                          'Passer',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page view for illustrations
                Expanded(
                  flex: 5,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) {
                      setState(() => _currentPage = i);
                      _fadeController.reset();
                      _fadeController.forward();
                    },
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      final pageData = _pages[index];
                      return AnimatedBuilder(
                        animation: _floatAnimation,
                        builder: (_, __) => Transform.translate(
                          offset: Offset(0, _floatAnimation.value),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              size.width * 0.08,
                              size.height * 0.03,
                              size.width * 0.08,
                              0,
                            ),
                            child: SvgPicture.asset(
                              pageData.svgAsset,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Text content with fade animation
                Expanded(
                  flex: 4,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.07),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),

                          // Title
                          Text(
                            data.title,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: _responsiveFontSize(context, 26, 30, 34),
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Subtitle
                          Text(
                            data.subtitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white60,
                              fontSize: _responsiveFontSize(context, 13, 15, 16),
                              height: 1.6,
                            ),
                          ),

                          const Spacer(),

                          // Feature chips
                          _buildFeatureChips(data, context),

                          const SizedBox(height: 24),

                          // Next / Get Started button
                          _buildNextButton(isLast, data, size),

                          SizedBox(height: size.height * 0.04),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureChips(_OnboardData data, BuildContext context) {
    final chips = _chipsForPage(_currentPage);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: chips
          .map((chip) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: data.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: data.accentColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  chip,
                  style: GoogleFonts.poppins(
                    color: data.accentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ))
          .toList(),
    );
  }

  List<String> _chipsForPage(int page) {
    const all = [
      ['Budget mensuel', 'CDF & USD', 'Hors-ligne'],
      ['Évolution', 'Catégories', 'Export CSV'],
      ['Objectifs', 'Épargne', 'Rappels'],
    ];
    return all[page];
  }

  Widget _buildNextButton(
      bool isLast, _OnboardData data, Size size) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _nextPage,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: data.gradientColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: data.gradientColors[0].withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Container(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isLast ? 'Commencer' : 'Suivant',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!isLast) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _responsiveFontSize(
      BuildContext context, double small, double medium, double large) {
    final w = MediaQuery.of(context).size.width;
    if (w < 360) return small;
    if (w < 480) return medium;
    return large;
  }
}

class _OnboardData {
  final String svgAsset;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color accentColor;

  const _OnboardData({
    required this.svgAsset,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.accentColor,
  });
}
