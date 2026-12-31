import 'package:flutter/material.dart';

import '../../../core/network/library_api.dart';
import '../../../core/network/whatsapp_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/api_content.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/whatsapp_verification.dart';

class WhatsAppNotificationsScreen extends StatefulWidget {
  const WhatsAppNotificationsScreen({
    super.key,
    required this.phone,
    required this.initiallyEnabled,
    this.api,
  });

  final String phone;
  final bool initiallyEnabled;
  final LibraryApi? api;

  @override
  State<WhatsAppNotificationsScreen> createState() =>
      _WhatsAppNotificationsScreenState();
}

class _WhatsAppNotificationsScreenState
    extends State<WhatsAppNotificationsScreen> {
  late bool _enabled = widget.initiallyEnabled;
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _requested = false;
  bool _busy = false;
  String? _error;

  WhatsAppApi get _api => WhatsAppApi(widget.api ?? LibraryApi.shared);

  Future<void> _requestCode() async {
    if (_busy || _enabled) return;
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.requestOrderNotifications(language);
      if (!mounted) return;
      setState(() {
        _requested = true;
        _code.clear();
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = whatsAppFailureMessage(context, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    if (_busy || !_requested || _formKey.currentState?.validate() != true) {
      return;
    }
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.confirmOrderNotifications(_code.text.trim(), language);
      if (!mounted) return;
      setState(() {
        _enabled = true;
        _requested = false;
        _code.clear();
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(
          () => _error = whatsAppFailureMessage(
            context,
            error,
            verifyingCode: true,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disable() async {
    if (_busy || !_enabled) return;
    final language = apiLanguage(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.disableOrderNotifications(language);
      if (!mounted) return;
      setState(() {
        _enabled = false;
        _requested = false;
        _code.clear();
      });
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = whatsAppFailureMessage(context, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.lightest,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.darkest,
      title: Text(
        words(context, 'إشعارات واتساب للطلبات', 'WhatsApp order updates'),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: PremiumCard(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  _enabled ? Icons.check_circle_outline : Icons.chat_outlined,
                  color: AppColors.primary,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _enabled
                        ? words(
                            context,
                            'إشعارات واتساب مفعّلة',
                            'WhatsApp order updates enabled',
                          )
                        : words(
                            context,
                            'إشعارات واتساب غير مفعّلة',
                            'WhatsApp order updates disabled',
                          ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkest,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  words(
                    context,
                    'يمكنك الموافقة على تلقي تأكيدات الطلبات وتحديثات حالتها فقط عبر واتساب على رقم حسابك. لا يشمل هذا رسائل تسويقية، ويمكنك إيقافها في أي وقت.',
                    'You may opt in to receive only order confirmations and status updates by WhatsApp at your account number. This does not include marketing messages. You can opt out at any time.',
                  ),
                  style: const TextStyle(color: AppColors.dark),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (_enabled) ...[
                  WhatsAppInlineError(_error),
                  WhatsAppActionButton(
                    key: const Key('disable-whatsapp-updates'),
                    label: words(
                      context,
                      'إيقاف إشعارات واتساب',
                      'Disable WhatsApp updates',
                    ),
                    busy: _busy,
                    onPressed: _disable,
                  ),
                ] else if (!_requested) ...[
                  WhatsAppInlineError(_error),
                  WhatsAppActionButton(
                    key: const Key('request-whatsapp-consent'),
                    label: words(
                      context,
                      'الموافقة وطلب رمز التحقق',
                      'Opt in and request a code',
                    ),
                    busy: _busy,
                    onPressed: _requestCode,
                  ),
                ] else ...[
                  Text(
                    words(
                      context,
                      'تم استلام الطلب. تحقّق من واتساب؛ يلزم إدخال الرمز لتفعيل الإشعارات.',
                      'Request accepted. Check WhatsApp; enter the code to enable updates.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  WhatsAppCodeField(
                    key: const Key('whatsapp-consent-code'),
                    controller: _code,
                    enabled: !_busy,
                  ),
                  WhatsAppInlineError(_error),
                  const SizedBox(height: 8),
                  WhatsAppActionButton(
                    key: const Key('confirm-whatsapp-consent'),
                    label: words(
                      context,
                      'التحقق والتفعيل',
                      'Verify and enable',
                    ),
                    busy: _busy,
                    onPressed: _confirm,
                  ),
                  TextButton(
                    onPressed: _busy ? null : _requestCode,
                    child: Text(
                      words(context, 'طلب رمز جديد', 'Request a new code'),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _requested = false;
                            _error = null;
                            _code.clear();
                          }),
                    child: Text(
                      words(context, 'إلغاء التحقق', 'Cancel verification'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
