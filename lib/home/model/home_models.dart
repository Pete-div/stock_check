import 'package:flutter/cupertino.dart';

import '../theme/app_theme.dart';
import '../utils/dates.dart';

// SAMPLE DATA for the UI prototype only. In the live app every item comes
// from editor-verified NGX filings and links to its source document.

enum FilingType { results, dividend, agm, bonus, rights }

extension FilingTypeX on FilingType {
  String get label => switch (this) {
    FilingType.results => 'Results',
    FilingType.dividend => 'Dividend',
    FilingType.agm => 'AGM',
    FilingType.bonus => 'Bonus',
    FilingType.rights => 'Rights',
  };

  Color get color => switch (this) {
    FilingType.results => AppColors.results,
    FilingType.dividend => AppColors.dividend,
    FilingType.agm => AppColors.meeting,
    FilingType.bonus => AppColors.bonus,
    FilingType.rights => AppColors.rights,
  };
}

class Filing {
  const Filing({
    required this.ticker,
    required this.company,
    required this.type,
    required this.headline,
    required this.time,
  });

  final String ticker;
  final String company;
  final FilingType type;
  final String headline;
  final String time;
}

enum Grade { green, amber, red }

extension GradeX on Grade {
  Color get color => switch (this) {
    Grade.green => AppColors.good,
    Grade.amber => AppColors.warn,
    Grade.red => AppColors.bad,
  };
}

class FollowedCompany {
  const FollowedCompany({
    required this.ticker,
    required this.name,
    required this.sector,
    required this.grades,
    required this.nextEvent,
    required this.nextDate,
  });

  final String ticker;
  final String name;
  final String sector;

  /// Momentum, Quality, Dividends, Red flags.
  final List<Grade> grades;
  final String nextEvent;
  final DateTime nextDate;
}

enum EventKind { qualification, agm, results, macro }

class WeekEvent {
  const WeekEvent({
    required this.date,
    required this.title,
    required this.detail,
    required this.kind,
  });

  final DateTime date;
  final String title;
  final String detail;
  final EventKind kind;

  Color get color => switch (kind) {
    EventKind.qualification => AppColors.dividend,
    EventKind.agm => AppColors.meeting,
    EventKind.results => AppColors.results,
    EventKind.macro => AppColors.macro,
  };

  IconData get icon => switch (kind) {
    EventKind.qualification => CupertinoIcons.money_dollar_circle_fill,
    EventKind.agm => CupertinoIcons.person_3_fill,
    EventKind.results => CupertinoIcons.doc_text_fill,
    EventKind.macro => CupertinoIcons.building_2_fill,
  };
}

class SampleData {
  static DateTime get _today => dateOnly(DateTime.now());
  static DateTime _inBusinessDays(int n) => addBusinessDays(_today, n);

  static const filings = [
    Filing(
      ticker: 'WEMABANK',
      company: 'Wema Bank',
      type: FilingType.results,
      headline:
          'Nine-month profit after tax up 72.6%. EPS was diluted by the rights issue.',
      time: '2h',
    ),
    Filing(
      ticker: 'ZENITHBANK',
      company: 'Zenith Bank',
      type: FilingType.dividend,
      headline: 'Interim dividend of ₦1.25 per share declared.',
      time: '4h',
    ),
    Filing(
      ticker: 'NASCON',
      company: 'NASCON Allied',
      type: FilingType.agm,
      headline:
          'AGM notice: shareholders vote on the final dividend and two board appointments.',
      time: '5h',
    ),
    Filing(
      ticker: 'OKOMUOIL',
      company: 'Okomu Oil Palm',
      type: FilingType.bonus,
      headline: 'Board proposes a bonus issue of 1 new share for every 5 held.',
      time: '6h',
    ),
  ];

  static List<FollowedCompany> get followed => [
    FollowedCompany(
      ticker: 'WEMABANK',
      name: 'Wema Bank',
      sector: 'Banking',
      grades: const [Grade.green, Grade.green, Grade.amber, Grade.amber],
      nextEvent: 'Report card updated',
      nextDate: _today,
    ),
    FollowedCompany(
      ticker: 'NASCON',
      name: 'NASCON Allied',
      sector: 'Consumer goods',
      grades: const [Grade.amber, Grade.green, Grade.green, Grade.green],
      nextEvent: 'AGM',
      nextDate: _inBusinessDays(4),
    ),
    FollowedCompany(
      ticker: 'MTNN',
      name: 'MTN Nigeria',
      sector: 'Telecoms',
      grades: const [Grade.green, Grade.amber, Grade.red, Grade.amber],
      nextEvent: 'Results expected',
      nextDate: _inBusinessDays(6),
    ),
  ];

  static List<WeekEvent> get thisWeek {
    final qualification = _inBusinessDays(5);
    return [
      WeekEvent(
        date: _inBusinessDays(2),
        title: 'Inflation figures (NBS CPI)',
        detail: 'Monthly consumer price index release',
        kind: EventKind.macro,
      ),
      WeekEvent(
        date: _inBusinessDays(3),
        title: 'CBN MPC meeting',
        detail: 'Interest-rate decision and communiqué',
        kind: EventKind.macro,
      ),
      WeekEvent(
        date: _inBusinessDays(4),
        title: 'NASCON AGM',
        detail: 'Final dividend vote · virtual and in person',
        kind: EventKind.agm,
      ),
      WeekEvent(
        date: qualification,
        title: 'Zenith Bank qualification date',
        detail: 'Last day to buy: ${shortDate(lastDayToBuy(qualification))}',
        kind: EventKind.qualification,
      ),
      WeekEvent(
        date: _inBusinessDays(6),
        title: 'MTN Nigeria results',
        detail: 'Board meeting expected',
        kind: EventKind.results,
      ),
    ];
  }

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
