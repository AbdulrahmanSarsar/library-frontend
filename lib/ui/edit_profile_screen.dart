import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  final String initialName;
  final String phoneNumber;
  final String initialAddress;

  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.phoneNumber,
    required this.initialAddress,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  bool _showPhoneHint = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _addressController = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(Color primaryRose, Color borderPink,
      {Widget? suffix}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderPink),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryRose, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryRose = Color(0xFFE62E7A);
    const primaryRoseLight = Color(0xFFF45C96);
    const softPinkBg = Color(0xFFFDF2F6);
    const borderPink = Color(0xFFF3D1DF);
    const textDark = Color(0xFF2E1A2E);
    const textMuted = Color(0xFF757575);

    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim().characters.first.toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: softPinkBg,
      appBar: AppBar(
        backgroundColor: softPinkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 18, color: textDark),
              ),
            ),
          ),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
              color: textDark, fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 82,
                              height: 82,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAECD8),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  color: Color(0xFFC47A2C),
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              bottom: 0,
                              start: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: primaryRose,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 14),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                              foregroundColor: primaryRose),
                          child: const Text('Change Photo',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Full Name',
                      style: TextStyle(
                          color: textDark, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    onChanged: (_) => setState(() {}),
                    decoration: _fieldDecoration(primaryRose, borderPink),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Mobile Number',
                          style: TextStyle(
                              color: textDark, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () =>
                            setState(() => _showPhoneHint = !_showPhoneHint),
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: primaryRose.withValues(alpha: 0.12),
                          child: const Text('?',
                              style: TextStyle(
                                  color: primaryRose,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                      if (_showPhoneHint) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF262226),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Login ID, cannot be changed',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white, fontSize: 10.5),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderPink),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(widget.phoneNumber,
                                style: const TextStyle(
                                    color: textMuted,
                                    fontWeight: FontWeight.w600))),
                        Icon(Icons.lock_rounded,
                            size: 18, color: textMuted.withValues(alpha: 0.7)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Default Address',
                      style: TextStyle(
                          color: textDark, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _addressController,
                    decoration: _fieldDecoration(
                      primaryRose,
                      borderPink,
                      suffix: Icon(Icons.location_on_rounded,
                          color: textMuted.withValues(alpha: 0.7), size: 20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Change Password')),
                    ),
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: borderPink),
                    ),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: primaryRose.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.lock_rounded,
                          color: primaryRose, size: 19),
                    ),
                    title: const Text('Change Password',
                        style: TextStyle(
                            color: textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: textMuted.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [primaryRose, primaryRoseLight]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  final name = _nameController.text.trim();
                  if (name.isEmpty) return;
                  Navigator.pop(context, {
                    'name': name,
                    'address': _addressController.text.trim().isNotEmpty
                        ? _addressController.text.trim()
                        : widget.initialAddress,
                  });
                },
                child: const Text('Save Changes',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
