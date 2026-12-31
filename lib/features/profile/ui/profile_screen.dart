import 'package:library_app/core/widgets/library_privacy_links.dart';
import 'package:library_app/core/notifications/android_push.dart';
import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../orders/data/orders_api.dart';
import '../data/reader_library.dart';
import 'borrow_archive_screen.dart';
import 'statistics_screen.dart';
import 'email_settings_screen.dart';
import 'favorites_screen.dart';
import '../data/favorites_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../../basket/data/library_cart.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_app/core/l10n/app_localizations.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/widgets/premium_button.dart';
import 'package:library_app/core/widgets/premium_card.dart';
import 'package:library_app/features/auth/ui/welcome_screen.dart';
import 'package:library_app/features/profile/logic/locale_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.api});

  final LibraryApi? api;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;
  LibraryApi get _api => widget.api ?? LibraryApi.shared;

  void _unavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          words(
            context,
            'هالميزة لسه مو مربوطة.',
            'This feature is not connected yet.',
          ),
        ),
      ),
    );
  }

  Future<({Map<String, dynamic> user, int? orderCount, int? activeCopies})>
  _load(String language) async {
    final api = _api;
    final user = await api.me(language);
    int? orderCount;
    int? activeCopies;
    try {
      final library = await ReaderLibrary.load(OrdersApi(api), language);
      orderCount = library.orders.length;
      activeCopies = library.activeCopies;
    } on Exception {
      // Profile remains usable if order data temporarily fails.
    }
    return (user: user, orderCount: orderCount, activeCopies: activeCopies);
  }

  Future<void> _deleteAccount() async {
    if (_busy) return;
    final language = apiLanguage(context);
    final password = await showDialog<String>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await _api.deleteAccount(password, language);
      LibraryCart.shared.clear();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WelcomePageScreen()),
        (_) => false,
      );
    } on ApiFailure catch (error) {
      if (!mounted) return;
      if (error.status == 409) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(
              words(
                ctx,
                'يلزم مراجعة سجل حسابك قبل الحذف. افتح صفحة طلب الحذف للتواصل مع المكتبة.',
                'Your account records require review before deletion. Use the public deletion page to contact the library.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => openLibraryPrivacy(ctx, deletion: true),
                child: Text(
                  words(ctx, 'صفحة حذف الحساب', 'Account deletion page'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.status == 422
                  ? words(
                      context,
                      'ما تأكدت كلمة المرور.',
                      'Could not verify the password.',
                    )
                  : error.message,
            ),
          ),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              words(
                context,
                'ما تأكدت من نتيجة الحذف. راجع صفحة طلب الحذف قبل المحاولة مجدداً.',
                'Deletion could not be confirmed. Check the public deletion page before retrying.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_api.signedIn) {
        final language = apiLanguage(context);
        await AndroidPush.shared?.registration.stop();
        await _api.logout(language);
      }
    } on ApiFailure catch (error) {
      if (error.status != 401) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        }
        return;
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              words(context, 'تعذّر تسجيل الخروج', 'Could not sign out'),
            ),
          ),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    LibraryCart.shared.clear();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomePageScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final currentLocale = context.watch<LocaleCubit>().state;
    final selectedLanguage = currentLocale.languageCode == 'ar'
        ? 'العربية'
        : 'English';

    return Scaffold(
      backgroundColor: AppColors.lightest,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          t.profile,
          style: const TextStyle(
            color: AppColors.darkest,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body:
          ApiContent<
            ({Map<String, dynamic> user, int? orderCount, int? activeCopies})
          >(
            load: _load,
            loading: const ProfileSkeleton(),
            builder: (context, result, reload) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 105),
              child: Column(
                children: [
                  _buildProfileHeaderCard(result.user),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          count: result.activeCopies?.toString() ?? '—',
                          label: t.activeBorrows,
                          icon: Icons.menu_book_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          count: result.orderCount?.toString() ?? '—',
                          label: t.orders,
                          icon: Icons.description_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildMenuCard(
                    reload,
                    selectedLanguage,
                    t,
                    (result.user['address']
                                as Map<String, dynamic>?)?['address_text']
                            ?.toString() ??
                        '—',
                    result.user,
                  ),
                  const SizedBox(height: 16),
                  _buildLogoutButton(t),
                  TextButton(
                    onPressed: () => openLibraryPrivacy(context),
                    child: Text(
                      words(context, 'سياسة الخصوصية', 'Privacy policy'),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _deleteAccount,
                    child: Text(
                      words(
                        context,
                        'حذف حساب القارئ',
                        'Delete reader account',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildProfileHeaderCard(Map<String, dynamic> user) {
    final userName = user['name']?.toString() ?? '—';
    final phoneNumber = user['phone']?.toString() ?? '—';
    final String initial = userName.trim().isNotEmpty
        ? userName.trim().characters.first.toUpperCase()
        : '?';

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.light,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.darkest,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkest,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  phoneNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _unavailable,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.lightest,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.primary,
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
  }) {
    return PremiumCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      radius: 22,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    color: AppColors.darkest,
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
                  style: const TextStyle(color: Colors.black54, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    VoidCallback reload,
    String selectedLanguage,
    AppLocalizations t,
    String defaultAddress,
    Map<String, dynamic> user,
  ) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            _buildMenuTile(
              title: t.favorites,
              subtitle: words(
                context,
                'الكتب المحفوظة في حسابك',
                'Books saved to your account',
              ),
              icon: Icons.favorite_rounded,
              onTap: () => Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(api: FavoritesApi(_api)),
                ),
              ),
            ),
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppColors.lightest,
            ),
            _buildMenuTile(
              title: t.borrowArchive,
              subtitle: words(
                context,
                'الاستعارات الحالية والمرجعة',
                'Active and returned loans',
              ),
              icon: Icons.inventory_2_rounded,
              onTap: () async {
                await Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BorrowArchiveScreen(),
                  ),
                );
                if (mounted) reload();
              },
            ),
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppColors.lightest,
            ),
            _buildMenuTile(
              title: t.myStatistics,
              subtitle: words(
                context,
                'إحصائيات استعاراتك وطلباتك',
                'Your loans and orders',
              ),
              icon: Icons.bar_chart_rounded,
              onTap: () async {
                await Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StatisticsScreen(),
                  ),
                );
                if (mounted) reload();
              },
            ),
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppColors.lightest,
            ),
            _buildMenuTile(
              title: t.language,
              subtitle: selectedLanguage,
              icon: Icons.language_rounded,
              onTap: () => _showLanguagePicker(selectedLanguage, t),
            ),
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppColors.lightest,
            ),
            _buildMenuTile(
              title: t.defaultAddress,
              subtitle: defaultAddress,
              icon: Icons.location_on_rounded,
              onTap: _unavailable,
            ),
            if (user['email_verified'] is bool) ...[
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: AppColors.lightest,
              ),
              _buildMenuTile(
                title: words(context, 'البريد الإلكتروني', 'Email address'),
                subtitle: user['email'] == null
                    ? words(
                        context,
                        'أضف بريداً واستكمل التوثيق',
                        'Add and verify an email',
                      )
                    : '${user['email']} • ${user['email_verified'] == true ? words(context, 'موثّق', 'Verified') : words(context, 'غير موثّق', 'Unverified')}',
                icon: Icons.mail_outline,
                onTap: () async {
                  await Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EmailSettingsScreen(
                        email: user['email'] as String?,
                        verified: user['email_verified'] == true,
                        api: widget.api,
                      ),
                    ),
                  );
                  if (mounted) reload();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.lightest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.black38,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(AppLocalizations t) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _logout,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.error.withValues(alpha: 0.08),
          foregroundColor: AppColors.error,
          side: BorderSide(color: AppColors.error.withValues(alpha: 0.25)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(
          t.logOut,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }

  void _showLanguagePicker(String currentLanguage, AppLocalizations t) {
    String tempSelected = currentLanguage;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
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
                          color: AppColors.light,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t.language,
                      style: const TextStyle(
                        color: AppColors.darkest,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildLanguageOptionCard(
                      badgeText: 'ع',
                      title: 'العربية',
                      subtitle: 'Right-to-left interface · RTL',
                      isSelected: tempSelected == 'العربية',
                      onTap: () =>
                          setModalState(() => tempSelected = 'العربية'),
                    ),
                    const SizedBox(height: 10),
                    _buildLanguageOptionCard(
                      badgeText: 'En',
                      title: 'English',
                      subtitle: 'Left-to-right interface · LTR',
                      isSelected: tempSelected == 'English',
                      onTap: () =>
                          setModalState(() => tempSelected = 'English'),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        words(
                          context,
                          'بيتحدّث اتجاه العرض فوراً.',
                          'Screen direction updates immediately.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    PremiumButton(
                      text: t.done,
                      onTap: () {
                        if (tempSelected != currentLanguage) {
                          context.read<LocaleCubit>().toggleLanguage();
                        }
                        Navigator.pop(ctx);
                      },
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
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lightest : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.light,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.lightest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.darkest,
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
                    style: const TextStyle(
                      color: AppColors.darkest,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                color: AppColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      words(context, 'حذف الحساب نهائياً؟', 'Permanently delete this account?'),
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          words(
            context,
            'هالإجراء ما فيك ترجعه. أكّد بكلمة مرورك.',
            'This cannot be undone. Confirm with your password.',
          ),
        ),
        TextField(
          controller: _password,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          maxLength: 72,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: words(context, 'كلمة المرور', 'Password'),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      TextButton(
        onPressed: _password.text.isEmpty
            ? null
            : () => Navigator.pop(context, _password.text),
        child: Text(words(context, 'حذف نهائي', 'Delete permanently')),
      ),
    ],
  );
}
