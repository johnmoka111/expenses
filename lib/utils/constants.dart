import 'package:flutter/material.dart';

// ─── App Info ───────────────────────────────────────────────────────────────
const String kAppName = 'ExpenseTracker';
const String kAppVersion = '1.0.0';
const String kDeveloperName = 'John Moka';
const String kDeveloperUniversity = 'Université Officielle de Bukavu (UOB)';
const String kDeveloperField = 'Étudiant en Informatique';
const String kDeveloperEmail = 'johnmoka2024@gmail.com';
const String kDeveloperWhatsApp = '+243981430687';
const String kDeveloperFacebook = 'https://www.facebook.com/profile.php?id=61575994382181';
const String kDeveloperLinkedIn = 'https://www.linkedin.com/in/global-tech-and-art-company-5bb707362?utm_source=share&utm_campaign=share_via&utm_content=profile&utm_medium=android_app';
const String kDeveloperX = 'https://x.com/JohnMoka2024?t=oDT0_49mKbh5pEwx_Gi7Jg&s=09';
const String kDeveloperGithub = 'https://github.com/JohnMoka23';
const String kDeveloperPinterest = 'https://pin.it/2a9EyaLEN';

// ─── Color Palette ───────────────────────────────────────────────────────────
const Color kPrimaryColor = Color(0xFF6C63FF);
const Color kSecondaryColor = Color(0xFF43E97B);
const Color kAccentColor = Color(0xFFFF6584);
const Color kBackgroundDark = Color(0xFF0F0E17);
const Color kSurfaceDark = Color(0xFF1A1A2E);
const Color kCardDark = Color(0xFF16213E);
const Color kBackgroundLight = Color(0xFFF5F5F5);
const Color kSurfaceLight = Color(0xFFFFFFFF);
const Color kCardLight = Color(0xFFF0F0F5);
const Color kTextDark = Color(0xFFFFFFFF);
const Color kTextLight = Color(0xFF0F0E17);
const Color kSubtextDark = Color(0xFFAAAAAA);
const Color kSubtextLight = Color(0xFF666666);

// ─── Gradient Presets ────────────────────────────────────────────────────────
const LinearGradient kPrimaryGradient = LinearGradient(
  colors: [Color(0xFF6C63FF), Color(0xFF9A62FF)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient kGreenGradient = LinearGradient(
  colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient kRedGradient = LinearGradient(
  colors: [Color(0xFFFF6584), Color(0xFFFF8A65)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient kOrangeGradient = LinearGradient(
  colors: [Color(0xFFFFB347), Color(0xFFFFCC02)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ─── Currencies (CDF & USD uniquement) ───────────────────────────────────────
const List<Map<String, String>> kCurrencies = [
  {'code': 'CDF', 'symbol': 'FC', 'name': 'Franc Congolais'},
  {'code': 'USD', 'symbol': '\$', 'name': 'Dollar américain'},
];

// ─── Payment Methods ─────────────────────────────────────────────────────────
const List<Map<String, dynamic>> kPaymentMethods = [
  {'key': 'cash', 'label': 'Espèces', 'icon': Icons.money},
  {'key': 'card', 'label': 'Carte bancaire', 'icon': Icons.credit_card},
  {'key': 'mobile', 'label': 'Mobile Money', 'icon': Icons.phone_android},
  {'key': 'transfer', 'label': 'Virement', 'icon': Icons.sync_alt},
  {'key': 'check', 'label': 'Chèque', 'icon': Icons.receipt_long},
];

// ─── Default Categories ──────────────────────────────────────────────────────
const List<Map<String, dynamic>> kDefaultCategories = [
  {
    'id': 'food',
    'name': 'Alimentation',
    'icon': Icons.restaurant,
    'color': 0xFFFF6584,
    'budget': 0.0,
  },
  {
    'id': 'transport',
    'name': 'Transport',
    'icon': Icons.directions_car,
    'color': 0xFF43E97B,
    'budget': 0.0,
  },
  {
    'id': 'housing',
    'name': 'Logement',
    'icon': Icons.home,
    'color': 0xFF6C63FF,
    'budget': 0.0,
  },
  {
    'id': 'health',
    'name': 'Santé',
    'icon': Icons.medical_services,
    'color': 0xFFFF8A65,
    'budget': 0.0,
  },
  {
    'id': 'entertainment',
    'name': 'Loisirs',
    'icon': Icons.movie,
    'color': 0xFFFFB347,
    'budget': 0.0,
  },
  {
    'id': 'education',
    'name': 'Éducation',
    'icon': Icons.school,
    'color': 0xFF38F9D7,
    'budget': 0.0,
  },
  {
    'id': 'shopping',
    'name': 'Shopping',
    'icon': Icons.shopping_bag,
    'color': 0xFFAB47BC,
    'budget': 0.0,
  },
  {
    'id': 'utilities',
    'name': 'Factures',
    'icon': Icons.bolt,
    'color': 0xFF29B6F6,
    'budget': 0.0,
  },
  {
    'id': 'savings',
    'name': 'Épargne',
    'icon': Icons.savings,
    'color': 0xFF66BB6A,
    'budget': 0.0,
  },
  {
    'id': 'other',
    'name': 'Autre',
    'icon': Icons.more_horiz,
    'color': 0xFF78909C,
    'budget': 0.0,
  },
];

// ─── Months ──────────────────────────────────────────────────────────────────
const List<String> kMonths = [
  'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
];

// ─── Sort Options ────────────────────────────────────────────────────────────
const List<Map<String, String>> kSortOptions = [
  {'key': 'date_desc', 'label': 'Date (récent)'},
  {'key': 'date_asc', 'label': 'Date (ancien)'},
  {'key': 'amount_desc', 'label': 'Montant (décroissant)'},
  {'key': 'amount_asc', 'label': 'Montant (croissant)'},
  {'key': 'category', 'label': 'Catégorie'},
];
