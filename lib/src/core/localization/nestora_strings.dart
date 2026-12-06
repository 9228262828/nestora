import 'package:flutter/widgets.dart';

/// Arabic and English labels. This helper does not change text direction.
class NestoraStrings {
  const NestoraStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode.toLowerCase() == 'ar';

  String get appName => 'NESTORA';
  String get tagline => isArabic ? 'صمّم مساحتك' : 'Design your space';
  String get projects => isArabic ? 'مشاريعي' : 'My projects';
  String get createRoom => isArabic ? 'إنشاء غرفة' : 'Create a room';
  String get roomName => isArabic ? 'اسم الغرفة' : 'Room name';
  String get width => isArabic ? 'العرض' : 'Width';
  String get length => isArabic ? 'الطول' : 'Length';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get noProjects => isArabic ? 'لا توجد تصميمات حتى الآن' : 'No designs yet';
  String get startFirst => isArabic ? 'ابدأ بإنشاء تصميمك الأول' : 'Start your first design';
  String get meters => isArabic ? 'متر' : 'm';
  String get edit => isArabic ? 'تعديل' : 'Edit';

  static NestoraStrings of(BuildContext context) =>
      NestoraStrings(Localizations.localeOf(context));
}
