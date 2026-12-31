import 'package:flutter/material.dart';

void main() {
  runApp(const StudentIdApp());
}

class StudentIdApp extends StatefulWidget {
  const StudentIdApp({super.key});

  @override
  State<StudentIdApp> createState() => _StudentIdAppState();
}

class _StudentIdAppState extends State<StudentIdApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Digital ID',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF3F6FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A4B9B),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6),
          brightness: Brightness.dark,
        ),
      ),
      home: StudentIdHome(
        isDarkMode: _isDarkMode,
        onToggleTheme: (val) => setState(() => _isDarkMode = val),
      ),
    );
  }
}

class StudentIdHome extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;

  const StudentIdHome({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  // Student Details
  static const String fullName = 'Bayode Samuel Victor';
  static const String initials = 'BS';
  static const String matricNo = '24/10MSC023';
  static const String department = 'Mathematics and Computing Science';
  static const String institution = 'Thomas Adewumi University';
  static const String level = '300 Level';
  static const String course = 'TAU-CSC 307 — Mobile App Development with Flutter';
  static const String bio =
      'Mathematics and Computing Science student at Thomas Adewumi University. '
      'Currently studying mobile app development with Flutter in TAU-CSC 307.';
  static const String email = 'samuelbayode@st.tau.edu.ng';
  static const String phone = 'Add your phone number';
  static const String github = 'github.com/Driamx';

  @override
  Widget build(BuildContext context) {
    final cardColor = isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final mutedText =
        isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final titleText = isDarkMode ? Colors.white : const Color(0xFF0F172A);
    final primaryBlue = const Color(0xFF1A4B9B);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: borderColor, height: 1),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'TAU',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student Digital ID',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: titleText,
                  ),
                ),
                Text(
                  'THOMAS ADEWUMI UNIVERSITY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: mutedText,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;

          final appearanceCard = _buildCard(
            cardColor: cardColor,
            borderColor: borderColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        size: 18,
                        color: isDarkMode ? const Color(0xFF60A5FA) : primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Appearance',
                          style: TextStyle(fontSize: 12, color: mutedText),
                        ),
                        Text(
                          isDarkMode ? 'Dark mode' : 'Light mode',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: titleText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.light_mode_outlined, size: 16, color: mutedText),
                    Switch(
                      value: isDarkMode,
                      onChanged: onToggleTheme,
                      activeColor: const Color(0xFF3B82F6),
                    ),
                    Icon(Icons.dark_mode_outlined, size: 16, color: mutedText),
                  ],
                ),
              ],
            ),
          );

          final identityCard = _buildCard(
            cardColor: cardColor,
            borderColor: borderColor,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Gradient Banner with Overlapping Avatar
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 115,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        gradient: LinearGradient(
                          colors: [Color(0xFF0F2F6B), Color(0xFF2563EB)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'TAU',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DIGITAL STUDENT IDENTITY',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Student Identity Card',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 24,
                      bottom: -32,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: primaryBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: cardColor, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          initials,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 44),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: titleText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? const Color(0xFF0F172A)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDarkMode
                                ? const Color(0xFF334155)
                                : const Color(0xFFBFDBFE),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.badge_outlined,
                              size: 14,
                              color: isDarkMode
                                  ? const Color(0xFF60A5FA)
                                  : primaryBlue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Matric No · $matricNo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? const Color(0xFF93C5FD)
                                    : primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Divider(color: borderColor, height: 1),
                      const SizedBox(height: 20),
                      // 2x2 Info Grid
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _infoTile(
                              icon: Icons.school_outlined,
                              label: 'Department',
                              value: department,
                              titleText: titleText,
                              mutedText: mutedText,
                              isDarkMode: isDarkMode,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _infoTile(
                              icon: Icons.account_balance_outlined,
                              label: 'Institution',
                              value: institution,
                              titleText: titleText,
                              mutedText: mutedText,
                              isDarkMode: isDarkMode,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _infoTile(
                              icon: Icons.workspace_premium_outlined,
                              label: 'Academic Level',
                              value: level,
                              titleText: titleText,
                              mutedText: mutedText,
                              isDarkMode: isDarkMode,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _infoTile(
                              icon: Icons.menu_book_outlined,
                              label: 'Course',
                              value: course,
                              titleText: titleText,
                              mutedText: mutedText,
                              isDarkMode: isDarkMode,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          final aboutCard = _buildCard(
            cardColor: cardColor,
            borderColor: borderColor,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader(
                  icon: Icons.person_outline,
                  title: 'About',
                  subtitle: 'Student biography',
                  titleText: titleText,
                  mutedText: mutedText,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 14),
                Text(
                  bio,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: mutedText,
                  ),
                ),
              ],
            ),
          );

          final contactCard = _buildCard(
            cardColor: cardColor,
            borderColor: borderColor,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader(
                  icon: Icons.contacts_outlined,
                  title: 'Contact Information',
                  subtitle: 'Email, phone and GitHub',
                  titleText: titleText,
                  mutedText: mutedText,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 16),
                _contactRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email,
                  titleText: titleText,
                  mutedText: mutedText,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 14),
                _contactRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: phone,
                  titleText: titleText,
                  mutedText: mutedText,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 14),
                _contactRow(
                  icon: Icons.code,
                  label: 'GitHub',
                  value: github,
                  titleText: titleText,
                  mutedText: mutedText,
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          );

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isWide)
                      Row(
                        children: [
                          const Spacer(),
                          SizedBox(width: 340, child: appearanceCard),
                        ],
                      )
                    else
                      appearanceCard,
                    const SizedBox(height: 20),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: identityCard),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 4,
                            child: Column(
                              children: [
                                aboutCard,
                                const SizedBox(height: 20),
                                contactCard,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      identityCard,
                      const SizedBox(height: 20),
                      aboutCard,
                      const SizedBox(height: 20),
                      contactCard,
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required Color cardColor,
    required Color borderColor,
    required EdgeInsetsGeometry padding,
    required Widget child,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.25 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color titleText,
    required Color mutedText,
    required bool isDarkMode,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF1A4B9B),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: titleText,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: mutedText),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color titleText,
    required Color mutedText,
    required bool isDarkMode,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF64748B),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: mutedText),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: titleText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contactRow({
    required IconData icon,
    required String label,
    required String value,
    required Color titleText,
    required Color mutedText,
    required bool isDarkMode,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF1A4B9B),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: mutedText)),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: titleText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}