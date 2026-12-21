import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/library_api.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/list_cards_skeleton.dart';
import '../../auth/ui/welcome_screen.dart';
import '../../basket/data/library_cart.dart';
import '../logic/locale_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;
  Future<void> _logout() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (LibraryApi.shared.signedIn) {
        await LibraryApi.shared.logout(apiLanguage(context));
      }
    } on ApiFailure catch (e) {
      if (e.status != 401) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.message)));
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
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WelcomePageScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(words(context, 'حسابي', 'My account'))),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        ApiContent<Map<String, dynamic>>(
          load: LibraryApi.shared.me,
          loading: const ListCardsSkeleton(itemCount: 1),
          builder: (context, user, retry) => ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user['name']?.toString() ?? ''),
            subtitle: Text(user['phone']?.toString() ?? ''),
          ),
        ),
        ListTile(
          title: Text(words(context, 'English', 'العربية')),
          leading: const Icon(Icons.language),
          onTap: () => context.read<LocaleCubit>().toggleLanguage(),
        ),
        OutlinedButton(
          onPressed: _busy ? null : _logout,
          child: Text(words(context, 'تسجيل الخروج', 'Sign out')),
        ),
      ],
    ),
  );
}
