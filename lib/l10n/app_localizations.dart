import 'package:flutter/material.dart';

import '../engine/stats.dart';
import '../engine/tooltips.dart';
import '../models/card_id.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Locale enum & helper
// ─────────────────────────────────────────────────────────────────────────────

enum AppLocale { en, tr }

// ─────────────────────────────────────────────────────────────────────────────
// AppLocalizations – access via AppLocalizations.of(context)
// ─────────────────────────────────────────────────────────────────────────────

class AppLocalizations {
  const AppLocalizations(this.locale);

  final AppLocale locale;
  bool get isTr => locale == AppLocale.tr;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(AppLocale.en);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // ── Tooltip & rightNow ─────────────────────────────────────────────────────

  Map<StatId, TooltipCopy> get tooltips => isTr ? kTooltipsTr : kTooltips;

  String rightNow(StatId id, PlayerStats s) =>
      isTr ? rightNowTr(id, s) : rightNowEn(id, s);

  // ── Advice labels ──────────────────────────────────────────────────────────

  String adviceLabel(Advice advice) => switch (advice) {
        Advice.go => isTr ? 'ÇEK' : 'GO',
        Advice.consider => isTr ? 'DÜŞÜN' : 'CONSIDER',
        Advice.stop => isTr ? 'DUR' : 'STOP',
        Advice.none => '—',
      };

  // ── App wide ───────────────────────────────────────────────────────────────

  String get appTitle => 'Flip7 Card Counter';
  String get languageToggleLabel => isTr ? 'EN' : 'TR';

  // ── Setup screen ───────────────────────────────────────────────────────────

  String get game => isTr ? 'Oyun' : 'Game';
  String get classic => isTr ? 'Klasik' : 'Classic';
  String get vengeance => isTr ? 'İntikam' : 'Vengeance';
  String get brutalMode => isTr ? 'Acımasız Mod' : 'Brutal Mode';
  String get brutalModeSubtitle => isTr
      ? 'Negatif puanlar, Flip 7 bonusu yerine −15 seçeneği'
      : 'Negative scores, −15 instead of Flip 7 bonus';
  String playersCount(int n) => isTr ? 'Oyuncular: $n' : 'Players: $n';
  String seatN(int n) => isTr ? 'Koltuk $n' : 'Seat $n';
  String get iAm => isTr ? 'Ben' : 'I am';
  String get startsRound => isTr ? 'Bu eli başlatıyor' : 'Starts this round';
  String get darkTable => isTr ? 'Karanlık / loş masa' : 'Dark / dim table';
  String get hapticTaps => isTr ? 'Dokunma titreşimi' : 'Haptic taps';
  String get autoAdvance => isTr ? 'Otomatik sıra ilerleme' : 'Dealer auto-advance';
  String get autoAdvanceSubtitle => isTr
      ? 'Her kart sonrası bir sonraki aktif koltuğa geç'
      : 'After each card, jump to the next active seat';
  String get startRound => isTr ? 'Eli başlat' : 'Start round';

  // ── Table screen ───────────────────────────────────────────────────────────

  String get themeTooltip => isTr ? 'Tema' : 'Theme';
  String autoAdvanceOn(bool on) =>
      on ? (isTr ? 'Otomatik ilerleme açık' : 'Auto-advance on')
         : (isTr ? 'Otomatik ilerleme kapalı' : 'Auto-advance off');
  String get newHand => isTr ? 'Yeni el' : 'New hand';
  String get newGame => isTr ? 'Yeni oyun' : 'New game';
  String get me => isTr ? 'Ben' : 'Me';
  String get active => isTr ? 'Aktif' : 'Active';
  String get roundOver => isTr ? 'EL BİTTİ' : 'ROUND OVER';
  String get youSuffix => isTr ? ' (Sen)' : ' (You)';
  String get emptyLine => isTr ? 'Boş hat' : 'Empty line';
  String forcedFlipsLeft(int n) => isTr
      ? '$n zorla çekim kaldı'
      : '$n forced flip${n == 1 ? '' : 's'} left';
  String get stayBtn => isTr ? 'Dur' : 'Stay';
  String get bustBtn => isTr ? 'Battım' : 'Bust';
  String get undoBtn => isTr ? 'Geri al' : 'Undo';
  String get statsNav => isTr ? 'İstatistik' : 'Stats';
  String get scoreNav => isTr ? 'Skor' : 'Score';
  String get logNav => isTr ? 'Kayıt' : 'Log';
  String get reshuffled => isTr ? '  yeniden karıştırıldı' : '  reshuffled';

  // ── Scoreboard ─────────────────────────────────────────────────────────────

  String get scoreboard => isTr ? 'Skor Tablosu' : 'Scoreboard';
  String firstTo200(int round) =>
      isTr ? 'El $round  ·  200\'e ilk ulaşan' : 'Round $round  ·  First to 200';
  String needN(int n) => isTr ? '$n gerekiyor' : 'need $n';
  String get bust => isTr ? '  BATTIM' : '  BUST';
  String get stay => isTr ? '  DURDUM' : '  STAY';
  String get lead => isTr ? 'önde' : 'lead';

  // ── Log sheet ──────────────────────────────────────────────────────────────

  String get logHeader =>
      isTr ? 'El kaydı — bir satıra dokun ve o noktaya geri al'
           : 'Round log — tap a line to undo back to it';

  // ── Stats sheet section headers ────────────────────────────────────────────

  String get advice => isTr ? 'Öneri' : 'Advice';
  String get nextCard => isTr ? 'Sonraki kart' : 'Next card';
  String get surviveCurveHeader => isTr ? 'Hayatta kalma eğrisi' : 'Survive curve';
  String get flip7Path => isTr ? 'Flip 7 yolu' : 'Flip 7 path';
  String get actionThreatHeader => isTr ? 'Aksiyon tehdidi' : 'Action threat';
  String get scoreTable => isTr ? 'Skor / masa' : 'Score / table';
  String get heldCardDanger => isTr ? 'Elde kart tehlikesi' : 'Held-card danger';
  String get remainingTable => isTr ? 'Kalan kart tablosu' : 'Remaining table';

  String statsFor(String name, bool viewMe) => isTr
      ? 'İstatistikler: $name${viewMe ? ' (Sen)' : ' (aktif koltuk)'}'
      : 'Stats for $name${viewMe ? ' (You)' : ' (active seat)'}';
  String get noneLabel => isTr ? 'Yok' : 'None';
  String get allFacesInLine => isTr ? 'Tüm yüzler hatta' : 'All faces in line';
  String get noActionsInMode =>
      isTr ? 'Bu modda aksiyon kart yok' : 'No actions in this mode';
  String get tied => isTr ? 'Eşit' : 'Tied';
  String get survivePLabel =>
      isTr ? 'P(k çekim daha hayatta kal)' : 'P(survive k more hits)';
  String get actionSplitLabel =>
      isTr ? 'Sonraki kart aksiyon dağılımı' : 'Next-card action split';
  String get cardCol => isTr ? 'Kart' : 'Card';
  String get leftCol => isTr ? 'Kalan' : 'Left';
  String get startCol => isTr ? 'Başlangıç' : 'Start';
  String mostDangerousLeft(int n) =>
      isTr ? '$n öldürücü kaldı' : '$n left';

  // ── Action dialogs ─────────────────────────────────────────────────────────

  String get freezeWhom => isTr ? 'Kimi donduruyorsun?' : 'Freeze whom?';
  String get flipThreeWhom => isTr ? 'Flip Three — kime?' : 'Flip Three — whom?';
  String get flipFourWhom => isTr ? 'Flip Four — kime?' : 'Flip Four — whom?';
  String get justOneMoreWhom => isTr ? 'Just One More — kime?' : 'Just One More — whom?';
  String get giveExtraSc =>
      isTr ? 'Ekstra İkinci Şansı ver' : 'Give extra Second Chance';
  String get discardIt => isTr ? 'At' : 'Discard it';
  String get stealFrom => isTr ? 'Kimden çalıyorsun?' : 'Steal from';
  String stealWhichCard(String name) =>
      isTr ? 'Hangi kartı çalıyorsun? ($name)' : 'Steal which card ($name)?';
  String get firstCardToSwap =>
      isTr ? 'Takas: birinci kart' : 'First card to swap';
  String get secondCardToSwap =>
      isTr ? 'Takas: ikinci kart' : 'Second card to swap';
  String get discardWhichCard =>
      isTr ? 'Hangi kartı atacaksın?' : 'Discard which card?';
  String get giveModifierToWhom =>
      isTr ? 'Modifiyeri kime vereceksin?' : 'Give modifier to whom?';
  String keepSelf(String name) =>
      isTr ? 'Kendine al ($name)' : 'Keep ($name)';
  String get brutalFlip7 => isTr ? 'Acımasız Flip 7' : 'Brutal Flip 7';
  String get takePlus15 => isTr ? '+15 Al' : 'Take +15';
  String get subtractFrom =>
      isTr ? 'Birisinden 15 puan düş' : 'Subtract 15 from someone';
  String get minus15ToWhom => isTr ? 'Kimden 15 düşülsün?' : '−15 to whom?';

  // ── Heat pad ───────────────────────────────────────────────────────────────

  String get numbers => isTr ? 'Sayılar' : 'Numbers';
  String get modifiers => isTr ? 'Modifiyeler' : 'Modifiers';
  String get actions => isTr ? 'Aksiyonlar' : 'Actions';

  // ── Info button / tooltip sheet ────────────────────────────────────────────

  String get whatIsThis => isTr ? 'Bu ne?' : 'What is this?';
  String get whatLabel => isTr ? 'Ne' : 'What';
  String get whyLabel => isTr ? 'Neden önemli' : 'Why it matters';
  String get howLabel => isTr ? 'Nasıl hesaplanır' : 'How it\'s calculated';
  String get rightNowLabel => isTr ? 'Şu an' : 'Right now';
  String get exampleLabel => isTr ? 'Örnek' : 'Example';
  String get relatedLabel => isTr ? 'İlgili' : 'Related';
}

// ─────────────────────────────────────────────────────────────────────────────
// Delegate
// ─────────────────────────────────────────────────────────────────────────────

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'tr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(
      locale.languageCode == 'tr' ? AppLocale.tr : AppLocale.en,
    );
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Turkish rightNow strings
// ─────────────────────────────────────────────────────────────────────────────

String rightNowTr(StatId id, PlayerStats s) {
  switch (id) {
    case StatId.recommendation:
      final advice = switch (s.advice) {
        Advice.go => 'ÇEK',
        Advice.consider => 'DÜŞÜN',
        Advice.stop => 'DUR',
        Advice.none => '—',
      };
      return 'Öneri: $advice. Çekmeli: ${s.mustHit ? 'evet' : 'hayır'}. '
          'BD avantajı ${s.evEdge.toStringAsFixed(1)}, Güvenli ${s.pct(s.safePct)}.';
    case StatId.evHit:
      return 'BD(çek) = ${s.evHit.toStringAsFixed(2)}, Dur = ${s.stayScore}.';
    case StatId.stayScore:
      return 'Dur skoru = ${s.stayScore} (tur). Kasada + tur = ${s.cumulative}.';
    case StatId.evEdge:
      return 'BD avantajı = ${s.evHit.toStringAsFixed(2)} − ${s.stayScore} = '
          '${s.evEdge.toStringAsFixed(2)}.';
    case StatId.safePct:
      return 'Güvenli ${s.safeCards} / ${s.remainingTotal} = '
          '${s.pct(s.safePct)}. İkinci Şans: ${s.hasSecondChance ? 'var' : 'yok'}.';
    case StatId.bustPct:
      return 'Öldürücüler ${s.killerTotal} / ${s.remainingTotal} = '
          '${s.pct(s.bustPct)}.';
    case StatId.killers:
      if (s.killers.isEmpty) return 'Kalan destede öldürücü kart yok.';
      return s.killers.map((k) => '${k.card.label}×${k.count}').join(', ');
    case StatId.safeCards:
      return '${s.safeCards} güvenli kart / ${s.remainingTotal} kalan.';
    case StatId.pNewNumber:
      return 'O(yeni sayı) = ${s.pct(s.pNewNumber)}.';
    case StatId.pDuplicate:
      return 'O(kopya) = ${s.pct(s.pDuplicate)}.';
    case StatId.pModifier:
      return 'O(modifiye) = ${s.pct(s.pModifier)}.';
    case StatId.pAction:
      return 'O(aksiyon) = ${s.pct(s.pAction)}.';
    case StatId.expectedSafeFace:
      return 'Beklenen güvenli yüz = ${s.expectedSafeFace.toStringAsFixed(2)}.';
    case StatId.deckAverage:
      return 'Deste ortalaması = ${s.deckAverage.toStringAsFixed(2)}, '
          '${s.remainingTotal} kart üzerinden.';
    case StatId.surviveCurve:
      return [
        for (var i = 0; i < s.survive.length; i++)
          '${i + 1}: ${s.pct(s.survive[i])}',
      ].join('  ·  ');
    case StatId.flipNSurvive:
      return 'Flip ${s.flipN} hayatta kal = ${s.pct(s.flipNSurvive)}.';
    case StatId.unique:
      return '${s.unique}/7 sayı kartı.';
    case StatId.missing:
      if (s.missing.isEmpty) return 'Eksik yüz yok.';
      return s.missing.map((m) => '${m.face} (${m.remaining} kaldı)').join(', ');
    case StatId.pFlip7Next:
      return 'O(Flip 7 sonraki) = ${s.pct(s.pFlip7Next)}.';
    case StatId.pFlip7KeepHitting:
      return 'O(hep çekersen Flip 7) = ${s.pct(s.pFlip7KeepHitting)}.';
    case StatId.flip7ScoreNow:
      return 'Mevcut hat + 15 = ${s.flip7ScoreNow}.';
    case StatId.actionThreat:
      if (s.actionP.isEmpty) return 'Bu modda aksiyon kart yok.';
      return s.actionP.entries
          .map((e) => '${e.key.label} ${s.pct(e.value)}')
          .join('  ·  ');
    case StatId.pointsNeeded:
      return '200\'e ${s.pointsNeeded} puan lazım (tahmini ${s.cumulative}).';
    case StatId.leadVsLeader:
      final n = s.leadVsLeader;
      if (n == 0) return 'Liderle eşit (tahmini ${s.cumulative}).';
      if (n > 0) return '$n puan önde.';
      return '${-n} puan geride.';
    case StatId.closestOpponent:
      return '${s.closestOpponentName}: ${s.closestOpponentUnique}/7.';
    case StatId.mostDangerous:
      if (s.mostDangerousFace == null) return 'Hatta henüz sayı yok.';
      return '${s.mostDangerousFace} yüzünün ${s.mostDangerousRemain} '
          'öldürücü kopyası kaldı.';
    case StatId.highCardDensity:
      return 'Yüksek kart yoğunluğu = ${s.pct(s.highCardDensity)}.';
    case StatId.remainingDeck:
      return 'Çekme destesinde ${s.remainingTotal} kart.';
  }
}
