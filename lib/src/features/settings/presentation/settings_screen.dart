import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../rooms/data/room_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String _supportEmail = 'breehnsasaki627@gmail.com';

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final title = isArabic ? 'الإعدادات' : 'Settings';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: isArabic ? 'سياسة الخصوصية' : 'Privacy Policy',
            subtitle: isArabic ? 'كيف يتعامل NESTORA مع بياناتك' : 'How NESTORA handles your data',
            onTap: () => _openLegal(context, isArabic, privacy: true),
          ),
          _SettingsTile(
            icon: Icons.description_outlined,
            title: isArabic ? 'الشروط والأحكام' : 'Terms & Conditions',
            subtitle: isArabic ? 'شروط استخدام التطبيق' : 'Terms for using the app',
            onTap: () => _openLegal(context, isArabic, privacy: false),
          ),
          _SettingsTile(
            icon: Icons.support_agent_outlined,
            title: isArabic ? 'الدعم الفني' : 'Contact Support',
            subtitle: _supportEmail,
            onTap: () async {
              await Clipboard.setData(const ClipboardData(text: _supportEmail));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(isArabic ? 'تم نسخ البريد الإلكتروني' : 'Support email copied'),
                ));
              }
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
              title: Text(isArabic ? 'حذف جميع البيانات' : 'Delete All Data',
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)),
              subtitle: Text(isArabic
                  ? 'حذف الغرف والتصميمات المحفوظة على هذا الجهاز نهائيًا'
                  : 'Permanently delete rooms and designs stored on this device'),
              onTap: () => _confirmDelete(context, isArabic),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(children: [
              const Icon(Icons.weekend_outlined, size: 34),
              const SizedBox(height: 8),
              const Text('NESTORA', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.8)),
              const SizedBox(height: 4),
              Text(isArabic ? 'الإصدار 1.0.0' : 'Version 1.0.0',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text('Design Your Space', style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, bool isArabic) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(isArabic ? 'تأكيد حذف البيانات' : 'Delete all data?'),
        content: Text(isArabic
            ? 'سيتم حذف كل الغرف وقطع الأثاث والتصميمات المحفوظة على هذا الجهاز. لا يمكن التراجع عن هذه العملية.'
            : 'All rooms, furniture and saved layouts on this device will be permanently deleted. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(isArabic ? 'إلغاء' : 'Cancel')),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isArabic ? 'حذف الكل' : 'Delete all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await RoomRepository().clearAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isArabic ? 'تم حذف جميع البيانات المحلية' : 'All local app data has been deleted'),
    ));
    Navigator.of(context).pop(true);
  }

  void _openLegal(BuildContext context, bool isArabic, {required bool privacy}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _LegalScreen(isArabic: isArabic, privacy: privacy),
    ));
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right_rounded), onTap: onTap,
    ),
  );
}

class _LegalScreen extends StatelessWidget {
  const _LegalScreen({required this.isArabic, required this.privacy});
  final bool isArabic;
  final bool privacy;

  @override
  Widget build(BuildContext context) {
    final title = privacy
        ? (isArabic ? 'سياسة الخصوصية' : 'Privacy Policy')
        : (isArabic ? 'الشروط والأحكام' : 'Terms & Conditions');
    final sections = privacy ? _privacySections : _termsSections;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(isArabic ? 'آخر تحديث: 6 ديسمبر 2026' : 'Last updated: December 6, 2026',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          for (final section in sections) ...[
            Text(isArabic ? section.$1 : section.$3,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(isArabic ? section.$2 : section.$4),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }

  static const _privacySections = <(String, String, String, String)>[
    ('1. البيانات التي نتعامل معها', 'تم تصميم NESTORA ليعمل دون اتصال بالإنترنت. لا يتطلب التطبيق إنشاء حساب، ولا يجمع عمدًا بيانات شخصية أو يرسل تصميمات الغرف إلى خوادمنا.', '1. Information We Handle', 'NESTORA is designed to work offline. The App does not require an account and is not designed to collect personal information or send room designs to our servers.'),
    ('2. التخزين على جهازك', 'قد تُحفظ أسماء الغرف وأبعادها وترتيبات الأثاث محليًا على جهازك حتى تتمكن من الرجوع إليها. لا يتم إرسال هذه البيانات إلينا عمدًا.', '2. On-device Storage', 'Room names, dimensions and furniture layouts may be stored locally on your device so you can return to them. This information is not intentionally sent to us.'),
    ('3. الخدمات الخارجية', 'الإصدار الحالي غير مصمم لاستخدام شبكات إعلانية أو خدمات تحليل أو تسجيل دخول خارجي. إذا تغير ذلك فسيتم تحديث هذه السياسة.', '3. Third-party Services', 'The current version is not designed to use advertising networks, analytics services or third-party sign-in. This policy will be updated if that changes.'),
    ('4. حذف البيانات', 'يمكنك حذف تصميماتك من داخل التطبيق إذا كانت خاصية الحذف متاحة، أو حذف جميع بيانات التطبيق من صفحة الإعدادات. كما أن مسح بيانات التطبيق أو إلغاء تثبيته قد يؤدي إلى حذف البيانات المحلية.', '4. Data Deletion', 'You can delete designs within the App where available, or use Delete All Data in Settings. Clearing app storage or uninstalling the App may also remove locally stored data.'),
    ('5. خصوصية الأطفال', 'لا يطلب التطبيق معلومات شخصية من المستخدمين ولا يستهدف جمع بيانات الأطفال.', '5. Children’s Privacy', 'The App does not request personal information and is not designed to collect children’s data.'),
    ('6. الأمان والتحديثات', 'تُخزن البيانات محليًا على جهازك. قد نحدّث هذه السياسة عند تغير خصائص التطبيق أو ممارسات التعامل مع البيانات.', '6. Security and Updates', 'Data is stored locally on your device. We may update this policy when app features or data practices change.'),
    ('7. التواصل', 'للاستفسارات المتعلقة بالخصوصية: breehnsasaki627@gmail.com', '7. Contact', 'For privacy questions: breehnsasaki627@gmail.com'),
  ];

  static const _termsSections = <(String, String, String, String)>[
    ('1. قبول الشروط', 'باستخدام NESTORA فإنك توافق على هذه الشروط. إذا لم توافق عليها، يُرجى التوقف عن استخدام التطبيق.', '1. Acceptance', 'By using NESTORA, you agree to these Terms. If you do not agree, please stop using the App.'),
    ('2. استخدام التطبيق', 'يوفر التطبيق أدوات مساعدة لتخطيط الغرف وترتيب الأثاث. توافق على استخدامه بطريقة قانونية وعدم تعطيل عمله.', '2. App Use', 'The App provides tools for room planning and furniture layout. You agree to use it lawfully and not interfere with its operation.'),
    ('3. دقة المقاسات', 'المقاسات والتصميمات أدوات تخطيط تقريبية. يجب عليك التحقق من القياسات الفعلية ومتطلبات السلامة قبل الشراء أو تنفيذ أي تغييرات مادية.', '3. Measurements', 'Dimensions and layouts are planning aids. Verify actual measurements and safety requirements before purchases or physical changes.'),
    ('4. التوفر', 'قد نقوم بتحديث التطبيق أو تعديل خصائصه أو إيقاف بعضها. لا نضمن خلو التطبيق من الأخطاء بشكل دائم.', '4. Availability', 'We may update the App, change its features or discontinue parts of it. We do not guarantee uninterrupted or error-free operation.'),
    ('5. إخلاء المسؤولية', 'التطبيق مقدم كما هو، ولا يُعد بديلًا عن الاستعانة بمهندس أو مختص تصميم داخلي عند الحاجة.', '5. Disclaimer', 'The App is provided as is and does not replace professional architectural, engineering or interior-design advice.'),
    ('6. التواصل', 'للاستفسارات: breehnsasaki627@gmail.com', '6. Contact', 'For questions: breehnsasaki627@gmail.com'),
  ];
}
