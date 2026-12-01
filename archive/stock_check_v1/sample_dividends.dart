import '../utils/dates.dart';

enum DividendKind { interim, finalDividend, special }

extension DividendKindX on DividendKind {
  String get label => switch (this) {
    DividendKind.interim => 'Interim',
    DividendKind.finalDividend => 'Final',
    DividendKind.special => 'Special',
  };
}

/// Where a declared dividend is in its life, relative to today.
enum DividendStatus { open, awaitingPayment, paid }

extension DividendStatusX on DividendStatus {
  String get label => switch (this) {
    DividendStatus.open => 'Open',
    DividendStatus.awaitingPayment => 'Awaiting payment',
    DividendStatus.paid => 'Paid',
  };
}

class Dividend {
  const Dividend({
    required this.ticker,
    required this.company,
    required this.kind,
    required this.amountPerShare,
    required this.qualificationDate,
    required this.paymentDate,
    this.registrar,
  });

  final String ticker;
  final String company;
  final DividendKind kind;
  final double amountPerShare;
  final DateTime qualificationDate;
  final DateTime paymentDate;
  final String? registrar;

  /// T+1: buy on or before this day to be on the register.
  DateTime get lastDayToBuy => addBusinessDays(qualificationDate, -1);

  /// The register closes the business day after qualification.
  DateTime get closureOfRegister => addBusinessDays(qualificationDate, 1);

  String get amountLabel => '₦${amountPerShare.toStringAsFixed(2)}';

  DividendStatus statusOn(DateTime today) {
    final d = dateOnly(today);
    if (!d.isAfter(lastDayToBuy)) return DividendStatus.open;
    if (d.isBefore(dateOnly(paymentDate))) {
      return DividendStatus.awaitingPayment;
    }
    return DividendStatus.paid;
  }

  /// Short countdown for the status pill, e.g. "2 days left to buy".
  String countdownOn(DateTime today) {
    switch (statusOn(today)) {
      case DividendStatus.open:
        final n = daysBetween(today, lastDayToBuy);
        if (n == 0) return 'Last day to buy';
        return n == 1 ? '1 day left to buy' : '$n days left to buy';
      case DividendStatus.awaitingPayment:
        final n = daysBetween(today, paymentDate);
        return n == 1 ? 'Pays tomorrow' : 'Pays in $n days';
      case DividendStatus.paid:
        return 'Paid ${shortDate(paymentDate)}';
    }
  }
}

// SAMPLE DATA for the prototype. The live list comes from editor-verified
// NGX corporate-action announcements and registrar notices.
class SampleDividends {
  static List<Dividend> all() {
    final today = dateOnly(DateTime.now());
    DateTime bd(int n) => addBusinessDays(today, n);

    return [
      Dividend(
        ticker: 'GTCO',
        company: 'GTCO',
        kind: DividendKind.interim,
        amountPerShare: 1.00,
        qualificationDate: bd(2),
        paymentDate: bd(10),
      ),
      Dividend(
        ticker: 'ZENITHBANK',
        company: 'Zenith Bank',
        kind: DividendKind.interim,
        amountPerShare: 1.25,
        qualificationDate: bd(5),
        paymentDate: bd(14),
        registrar: 'Veritas Registrars',
      ),
      Dividend(
        ticker: 'UBA',
        company: 'UBA',
        kind: DividendKind.interim,
        amountPerShare: 2.00,
        qualificationDate: bd(9),
        paymentDate: bd(18),
        registrar: 'Africa Prudential',
      ),
      Dividend(
        ticker: 'STANBIC',
        company: 'Stanbic IBTC',
        kind: DividendKind.interim,
        amountPerShare: 1.50,
        qualificationDate: bd(-3),
        paymentDate: bd(6),
      ),
      Dividend(
        ticker: 'OKOMUOIL',
        company: 'Okomu Oil Palm',
        kind: DividendKind.interim,
        amountPerShare: 3.00,
        qualificationDate: bd(-6),
        paymentDate: bd(2),
      ),
      Dividend(
        ticker: 'NASCON',
        company: 'NASCON Allied',
        kind: DividendKind.finalDividend,
        amountPerShare: 1.50,
        qualificationDate: bd(-20),
        paymentDate: bd(-8),
      ),
      Dividend(
        ticker: 'DANGCEM',
        company: 'Dangote Cement',
        kind: DividendKind.finalDividend,
        amountPerShare: 30.00,
        qualificationDate: bd(-30),
        paymentDate: bd(-15),
      ),
    ];
  }

  /// Open dividends, soonest deadline first.
  static List<Dividend> open() {
    final today = DateTime.now();
    return all().where((d) => d.statusOn(today) == DividendStatus.open).toList()
      ..sort((a, b) => a.lastDayToBuy.compareTo(b.lastDayToBuy));
  }
}
