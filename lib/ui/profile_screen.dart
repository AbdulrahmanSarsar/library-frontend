import 'package:flutter/material.dart';
import 'package:library_app/ui/borrow_archive_screen.dart';
import 'package:library_app/ui/favorites_screen.dart';
import 'package:library_app/ui/edit_profile_screen.dart';
import 'package:library_app/ui/statistics_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Sara Al-Ahmad';
  String phoneNumber = '0944 127 788';
  String selectedLanguage = 'English';
  String defaultAddress = 'Damascus - Mazzeh';

  @override
  Widget build(BuildContext context) {
    const primaryRose = Color(0xFFE62E7A);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);
    const avatarBg = Color(0xFFFAECD8);
    const avatarText = Color(0xFFC47A2C);
    const logoutRed = Color(0xFFD32F2F);

    return Scaffold(
      backgroundColor: softPinkBg,
      appBar: AppBar(
        backgroundColor: softPinkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 20,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 105),
        child: Column(
          children: [
            _buildProfileHeaderCard(
              primaryRose: primaryRose,
              borderPink: borderPink,
              textDark: textDark,
              textMuted: textMuted,
              avatarBg: avatarBg,
              avatarText: avatarText,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    count: '3',
                    label: 'Active Borrows',
                    icon: Icons.menu_book_rounded,
                    primaryRose: primaryRose,
                    borderPink: borderPink,
                    textDark: textDark,
                    textMuted: textMuted,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    count: '7',
                    label: 'Orders',
                    icon: Icons.description_rounded,
                    primaryRose: primaryRose,
                    borderPink: borderPink,
                    textDark: textDark,
                    textMuted: textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildMenuCard(
              primaryRose: primaryRose,
              borderPink: borderPink,
              textDark: textDark,
              textMuted: textMuted,
            ),
            const SizedBox(height: 16),
            _buildLogoutButton(
              logoutRed: logoutRed,
              borderPink: borderPink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard({
    required Color primaryRose,
    required Color borderPink,
    required Color textDark,
    required Color textMuted,
    required Color avatarBg,
    required Color avatarText,
  }) {
    final String initial = userName.trim().isNotEmpty
        ? userName.trim().characters.first.toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: TextStyle(
                color: avatarText,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  phoneNumber,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              final result =
                  await Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(
                    initialName: userName,
                    phoneNumber: phoneNumber,
                    initialAddress: defaultAddress,
                  ),
                ),
              );
              if (result != null && mounted) {
                setState(() {
                  userName = result['name'] ?? userName;
                  defaultAddress = result['address'] ?? defaultAddress;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated successfully')),
                );
              }
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F6),
                shape: BoxShape.circle,
                border: Border.all(color: borderPink),
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 18,
                color: primaryRose,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String count,
    required String label,
    required IconData icon,
    required Color primaryRose,
    required Color borderPink,
    required Color textDark,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryRose.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryRose, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required Color primaryRose,
    required Color borderPink,
    required Color textDark,
    required Color textMuted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderPink),
        boxShadow: [
          BoxShadow(
            color: textDark.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuTile(
            title: 'Favorites',
            subtitle: '4 books',
            icon: Icons.favorite_rounded,
            iconColor: primaryRose,
            iconBg: primaryRose.withValues(alpha: 0.12),
            textDark: textDark,
            textMuted: textMuted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: borderPink),
          _buildMenuTile(
            title: 'Borrow Archive',
            subtitle: '12 borrowed books',
            icon: Icons.inventory_2_rounded,
            iconColor: textDark,
            iconBg: primaryRose.withValues(alpha: 0.10),
            textDark: textDark,
            textMuted: textMuted,
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => const BorrowArchiveScreen(),
                ),
              );
            },
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: borderPink),
          _buildMenuTile(
            title: 'My Statistics',
            subtitle: 'Last 6 months',
            icon: Icons.bar_chart_rounded,
            iconColor: primaryRose,
            iconBg: primaryRose.withValues(alpha: 0.12),
            textDark: textDark,
            textMuted: textMuted,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: borderPink),
          _buildMenuTile(
            title: 'Language',
            subtitle: selectedLanguage,
            icon: Icons.language_rounded,
            iconColor: primaryRose,
            iconBg: primaryRose.withValues(alpha: 0.12),
            textDark: textDark,
            textMuted: textMuted,
            onTap: () => _showLanguagePicker(primaryRose, textDark),
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: borderPink),
          _buildMenuTile(
            title: 'Default Address',
            subtitle: defaultAddress,
            icon: Icons.location_on_rounded,
            iconColor: primaryRose,
            iconBg: primaryRose.withValues(alpha: 0.12),
            textDark: textDark,
            textMuted: textMuted,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit Default Address')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color textDark,
    required Color textMuted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: textMuted.withValues(alpha: 0.7),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton({
    required Color logoutRed,
    required Color borderPink,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged out')),
          );
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: logoutRed.withValues(alpha: 0.06),
          foregroundColor: logoutRed,
          side: BorderSide(color: borderPink),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text(
          'Log Out',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.5,
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(Color primaryRose, Color textDark) {
    String tempSelected = selectedLanguage;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3D1DF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Language',
                      style: TextStyle(
                        color: textDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildLanguageOptionCard(
                      badgeText: 'ع',
                      title: 'العربية',
                      subtitle: 'Right-to-left interface · RTL',
                      isSelected: tempSelected == 'العربية',
                      primaryRose: primaryRose,
                      textDark: textDark,
                      onTap: () =>
                          setModalState(() => tempSelected = 'العربية'),
                    ),
                    const SizedBox(height: 10),
                    _buildLanguageOptionCard(
                      badgeText: 'En',
                      title: 'English',
                      subtitle: 'Left-to-right interface · LTR',
                      isSelected: tempSelected == 'English',
                      primaryRose: primaryRose,
                      textDark: textDark,
                      onTap: () =>
                          setModalState(() => tempSelected = 'English'),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'Screen direction updates immediately, and notifications follow the same language.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF757575),
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryRose, const Color(0xFFF45C96)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          setState(() => selectedLanguage = tempSelected);
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLanguageOptionCard({
    required String badgeText,
    required String title,
    required String subtitle,
    required bool isSelected,
    required Color primaryRose,
    required Color textDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFDF2F6) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? primaryRose.withValues(alpha: 0.4)
                : const Color(0xFFF3D1DF),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryRose
                    : primaryRose.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: isSelected ? Colors.white : textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF757575),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_rounded, color: primaryRose, size: 22),
          ],
        ),
      ),
    );
  }
}
