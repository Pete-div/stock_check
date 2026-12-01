import 'package:stock_check/_lib.dart';

/// UI mappings for the kinds the home API sends, plus static learn content.

enum FilingType { results, dividend, agm, bonus, rights, other }

extension FilingTypeX on FilingType {
  static FilingType parse(String? raw) {
    final k = (raw ?? '').toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (k.contains('result')) return FilingType.results;
    if (k.contains('dividend')) return FilingType.dividend;
    if (k.contains('agm') || k.contains('egm') || k.contains('meeting')) {
      return FilingType.agm;
    }
    if (k.contains('bonus')) return FilingType.bonus;
    if (k.contains('rights')) return FilingType.rights;
    return FilingType.other;
  }

  Color get color => switch (this) {
    FilingType.results => AppColors.results,
    FilingType.dividend => AppColors.dividend,
    FilingType.agm => AppColors.meeting,
    FilingType.bonus => AppColors.bonus,
    FilingType.rights => AppColors.rights,
    FilingType.other => AppColors.macro,
  };
}

enum Grade { green, amber, red }

extension GradeX on Grade {
  static Grade? parse(Object? raw) {
    final k = jsonText(raw).toLowerCase();
    if (k.startsWith('g')) return Grade.green;
    if (k.startsWith('a') || k.startsWith('y')) return Grade.amber;
    if (k.startsWith('r')) return Grade.red;
    return null;
  }

  Color get color => switch (this) {
    Grade.green => AppColors.good,
    Grade.amber => AppColors.warn,
    Grade.red => AppColors.bad,
  };
}

enum EventKind {
  qualification,
  payment,
  agm,
  results,
  bonus,
  rights,
  macro,
  other,
}

extension EventKindX on EventKind {
  static EventKind parse(String? raw) {
    final k = (raw ?? '').toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return switch (k) {
      'qualification' || 'qualificationdate' => EventKind.qualification,
      'payment' || 'paymentdate' || 'dividendpayment' => EventKind.payment,
      'agm' || 'egm' || 'meeting' => EventKind.agm,
      'results' || 'result' || 'boardmeeting' => EventKind.results,
      'bonus' => EventKind.bonus,
      'rights' || 'rightsissue' => EventKind.rights,
      'macro' || 'mpc' || 'cpi' || 'inflation' => EventKind.macro,
      _ => EventKind.other,
    };
  }

  Color get color => switch (this) {
    EventKind.qualification => AppColors.dividend,
    EventKind.payment => AppColors.good,
    EventKind.agm => AppColors.meeting,
    EventKind.results => AppColors.results,
    EventKind.bonus => AppColors.bonus,
    EventKind.rights => AppColors.rights,
    EventKind.macro || EventKind.other => AppColors.macro,
  };

  IconData get icon => switch (this) {
    EventKind.qualification => CupertinoIcons.checkmark_seal_fill,
    EventKind.payment => CupertinoIcons.money_dollar_circle_fill,
    EventKind.agm => CupertinoIcons.person_3_fill,
    EventKind.results => CupertinoIcons.doc_text_fill,
    EventKind.bonus => CupertinoIcons.gift_fill,
    EventKind.rights => CupertinoIcons.square_stack_3d_up_fill,
    EventKind.macro => CupertinoIcons.building_2_fill,
    EventKind.other => CupertinoIcons.calendar,
  };
}

/// Learn content shown on Today until the Learn API exists.
class LearnContent {
  static const termOfTheDay = (
    term: 'Closure of register',
    meaning:
        'The days a company stops recording share transfers so it can fix the list of shareholders who will receive a dividend or bonus.',
  );

  static const nextLesson = (
    number: 3,
    total: 7,
    title: 'Reading profit: revenue, PAT and EPS',
    minutes: 5,
  );
}
