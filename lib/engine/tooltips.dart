import '../models/card_id.dart';
import 'stats.dart';

enum StatId {
  recommendation,
  evHit,
  stayScore,
  evEdge,
  safePct,
  bustPct,
  killers,
  safeCards,
  pNewNumber,
  pDuplicate,
  pModifier,
  pAction,
  expectedSafeFace,
  deckAverage,
  surviveCurve,
  flipNSurvive,
  unique,
  missing,
  pFlip7Next,
  pFlip7KeepHitting,
  flip7ScoreNow,
  actionThreat,
  pointsNeeded,
  leadVsLeader,
  closestOpponent,
  mostDangerous,
  highCardDensity,
  remainingDeck,
}

class TooltipCopy {
  const TooltipCopy({
    required this.title,
    required this.what,
    required this.why,
    required this.how,
    required this.example,
    this.related = const [],
  });

  final String title;
  final String what;
  final String why;
  final String how;
  final String example;
  final List<StatId> related;
}

const Map<StatId, TooltipCopy> kTooltips = {
  StatId.recommendation: TooltipCopy(
    title: 'Recommendation',
    what: 'GO, CONSIDER, or STOP for the next hit, for the player you are viewing.',
    why: 'A one-glance call so you do not have to combine Safe % and EV at the table.',
    how: 'GO if you must hit (The Zero), if EV(hit) beats Stay by a clear margin, or if Flip 7 is likely on the next card. CONSIDER if the EV edge is small. STOP if hitting is expected to lose points.',
    example: 'Stay 22, EV(hit) 19, Safe 38% → STOP. Stay 8, EV 14, Safe 80% → GO.',
    related: [StatId.evHit, StatId.safePct, StatId.evEdge],
  ),
  StatId.evHit: TooltipCopy(
    title: 'EV (hit)',
    what: 'Expected round score if this player takes exactly one more card (then you can decide again).',
    why: 'Compares the value of hitting versus banking what they already have.',
    how: 'For every remaining card type: P(card) × resulting round score. Bust scores 0. Freeze ≈ Stay. Flip 3 / Flip 4 / Just One More use simulated extra draws. Steal / Swap / Discard keep the current score (resolved at the table).',
    example: 'If 10% of remaining cards bust (score 0) and 90% raise 20 to 26, EV ≈ 0.9×26 = 23.4.',
    related: [StatId.stayScore, StatId.evEdge],
  ),
  StatId.stayScore: TooltipCopy(
    title: 'Stay score',
    what: 'This player’s round points if they stop now (no bust).',
    why: 'The amount you risk by hitting. If EV(hit) is below this, hitting is -EV.',
    how: 'Classic: sum of numbers, then ×2 if you have it, then + modifiers, then +15 on Flip 7. Vengeance: sum, then ÷2 (floor), then minus modifiers (not below 0 unless Brutal), then +15 on Flip 7. The Zero scores 0 unless Flip 7. Bust is 0.',
    example: 'Numbers 8+6+3=17, ×2 → 34, +4 → 38.',
    related: [StatId.evHit, StatId.flip7ScoreNow],
  ),
  StatId.evEdge: TooltipCopy(
    title: 'EV edge',
    what: 'EV(hit) minus Stay score. Positive means hitting is better in expectation.',
    why: 'Shows how much expected value you gain (or lose) by taking one more card.',
    how: 'EV(hit) − Stay score.',
    example: 'EV 24.0, Stay 20 → edge +4.0 (hit).',
    related: [StatId.evHit, StatId.stayScore],
  ),
  StatId.safePct: TooltipCopy(
    title: 'Safe %',
    what: 'Chance the next card does not bust this player.',
    why: 'The raw survival odds of one hit, before thinking about points.',
    how: '(remaining − killer cards) / remaining. Killers are leftover copies of numbers already in the line. Second Chance makes next-card number busts 0. Unlucky 7 never busts. Lucky 13 can allow a second 13.',
    example: '11 killers, 48 cards → Safe 77.1%.',
    related: [StatId.bustPct, StatId.killers],
  ),
  StatId.bustPct: TooltipCopy(
    title: 'Bust %',
    what: 'Chance the next card is a duplicate number that busts (unless Second Chance).',
    why: 'Mirror of Safe %. High bust % is why holding 12s is dangerous.',
    how: 'killer cards / remaining.',
    example: '11 / 48 = 22.9% bust.',
    related: [StatId.safePct, StatId.killers],
  ),
  StatId.killers: TooltipCopy(
    title: 'Killers left',
    what: 'How many remaining cards would bust this player on the next draw, by type.',
    why: 'Tells you which of your numbers is actually dangerous given the live deck.',
    how: 'Count remaining copies of each face already in the line, with Lucky 13 / Unlucky 7 / Second Chance exceptions.',
    example: 'You hold 12 and 9. Deck has eight 12s and four 9s → 12×8, 9×4.',
    related: [StatId.mostDangerous, StatId.bustPct],
  ),
  StatId.safeCards: TooltipCopy(
    title: 'Safe cards left',
    what: 'Remaining cards that would not bust on the next draw.',
    why: 'Absolute count, useful when the deck is short after a reshuffle.',
    how: 'remaining − killers.',
    example: '48 remaining, 11 killers → 37 safe.',
    related: [StatId.safePct],
  ),
  StatId.pNewNumber: TooltipCopy(
    title: 'P(new number)',
    what: 'Chance the next card is a number face you do not already have.',
    why: 'Progress toward Flip 7. At 6 numbers this is also P(Flip 7 next).',
    how: 'Remaining number cards whose face is not in your line, excluding Unlucky 7 (it resets the line).',
    example: 'You miss 0, 1, 4. Those faces have 8 copies in 50 cards → 16%.',
    related: [StatId.pFlip7Next, StatId.missing],
  ),
  StatId.pDuplicate: TooltipCopy(
    title: 'P(duplicate number)',
    what: 'Chance the next card matches a number you already hold (before Second Chance).',
    why: 'Even with Second Chance this is the chance you spend the insurance.',
    how: 'Remaining copies of held faces (Unlucky 7 excluded).',
    example: 'Same as Bust % if you do not have Second Chance.',
    related: [StatId.bustPct],
  ),
  StatId.pModifier: TooltipCopy(
    title: 'P(modifier)',
    what: 'Chance the next card is a score modifier (cannot bust).',
    why: 'Free score swing without adding Flip 7 progress.',
    how: 'Modifier copies remaining / deck remaining.',
    example: 'Classic: six modifiers in a 94-card deck → 6.4% at the start.',
    related: [StatId.pAction],
  ),
  StatId.pAction: TooltipCopy(
    title: 'P(action)',
    what: 'Chance the next card is an action card (cannot bust).',
    why: 'Actions change who hits, freeze someone, or steal/swap/discard.',
    how: 'Action copies remaining / deck remaining.',
    example: 'Classic: 9 actions / 94 ≈ 9.6% at the start.',
    related: [StatId.actionThreat],
  ),
  StatId.expectedSafeFace: TooltipCopy(
    title: 'Expected safe face',
    what: 'Average face value of a non-busting number card, if one is drawn.',
    why: 'How many points a “good” number hit is worth before modifiers.',
    how: 'Weighted average of remaining number cards that would not bust, excluding Unlucky 7.',
    example: 'Most leftover cards are 10–12 → expected safe face near 10.',
    related: [StatId.deckAverage],
  ),
  StatId.deckAverage: TooltipCopy(
    title: 'Deck average',
    what: 'Average printed value of all remaining cards (numbers + additive modifiers).',
    why: 'A rough “what is left in the shoe” number — not the same as EV(hit).',
    how: '(sum of remaining number faces + remaining +/− modifiers) / remaining count. ×2 and ÷2 add 0.',
    example: 'Full classic deck sums to 680 over 94 cards → 7.23.',
    related: [StatId.evHit],
  ),
  StatId.surviveCurve: TooltipCopy(
    title: 'Survive curve',
    what: 'Chance of not busting if this player is forced to hit 1 through 6 more times.',
    why: 'Shows how fast risk compounds — important before Flip 3 / Flip 4.',
    how: 'Monte Carlo from the live remaining deck. Second Chance saves the first duplicate. Unlucky 7 resets. Flip 7 along the way counts as survived.',
    example: 'Survive 1: 78%. Survive 3: 51%. Survive 6: 18%.',
    related: [StatId.flipNSurvive, StatId.safePct],
  ),
  StatId.flipNSurvive: TooltipCopy(
    title: 'Flip N survive',
    what: 'Chance of surviving a forced Flip Three (classic) or Flip Four (Vengeance).',
    why: 'Use this before you throw Flip 3/4 at someone — or when it is thrown at you.',
    how: 'Same as survive-k for k=3 or k=4.',
    example: 'Empty classic hand, full deck: Flip 3 survive is high (only a pair in 3 cards busts).',
    related: [StatId.surviveCurve],
  ),
  StatId.unique: TooltipCopy(
    title: 'Numbers toward Flip 7',
    what: 'How many number cards are in the line (need 7). Two Lucky 13s count as two.',
    why: 'The bonus clock. At 6, the next new number ends the round.',
    how: 'Count number cards in the line, not modifiers or actions.',
    example: '5, 8, 12, +4, Second Chance → 3/7.',
    related: [StatId.missing, StatId.pFlip7Next],
  ),
  StatId.missing: TooltipCopy(
    title: 'Missing numbers',
    what: 'Faces not in this line, and how many copies of each are still in the draw pile.',
    why: 'You can see whether Flip 7 is even still possible (all missing faces gone).',
    how: 'For each face 0–12 (or 0–13) not held, sum remaining copies including U7 / L13.',
    example: 'Missing 0 (1 left), 1 (1 left), 4 (3 left).',
    related: [StatId.pFlip7KeepHitting],
  ),
  StatId.pFlip7Next: TooltipCopy(
    title: 'P(Flip 7 next)',
    what: 'Chance the next card completes seven numbers.',
    why: 'At 6 numbers this is often a GO even if Bust % looks scary.',
    how: '0 unless the line has 6 numbers; then P(new number).',
    example: '6 numbers, 12 new-number cards, 40 remaining → 30%.',
    related: [StatId.pNewNumber, StatId.unique],
  ),
  StatId.pFlip7KeepHitting: TooltipCopy(
    title: 'P(Flip 7 if keep hitting)',
    what: 'Chance of reaching 7 numbers before busting if this player never stays.',
    why: 'Tells you whether “going for Flip 7” is a dream or a real path.',
    how: 'Monte Carlo: keep drawing until bust or Flip 7, using the live deck (reshuffle if needed).',
    example: '1 safe low card: high. Six high cards without Second Chance: very low.',
    related: [StatId.missing, StatId.surviveCurve],
  ),
  StatId.flip7ScoreNow: TooltipCopy(
    title: 'Flip 7 score if you get there now',
    what: 'Current number+modifier score plus the +15 bonus (as if you already had 7).',
    why: 'Lower bound on a Flip 7 payday from this line — extra numbers would add more.',
    how: 'Stay score without the bonus, then +15. Does not add hypothetical extra faces.',
    example: 'Line worth 28 → Flip 7 score 43.',
    related: [StatId.stayScore],
  ),
  StatId.actionThreat: TooltipCopy(
    title: 'Action threat',
    what: 'Chance the next card is each specific action.',
    why: 'Classic: Freeze banks you; Flip 3 forces hits. Vengeance: stay is not safety — Steal/Swap/Discard still hit you.',
    how: 'Copies of that action / remaining.',
    example: '3 Freeze in 94 → 3.2% at the start.',
    related: [StatId.pAction, StatId.flipNSurvive],
  ),
  StatId.pointsNeeded: TooltipCopy(
    title: 'Points needed',
    what: 'Points still required to reach 200, including this round if they stay now.',
    why: 'If you only need 4 and Stay is 12, STOP even with a juicy EV.',
    how: 'max(0, 200 − (banked + stay score)).',
    example: 'Banked 188, stay 10 → need 2 (already enough).',
    related: [StatId.leadVsLeader],
  ),
  StatId.leadVsLeader: TooltipCopy(
    title: 'Lead vs leader',
    what: 'This player’s projected total minus the current leader’s projected total.',
    why: 'Behind → you may need to hit. Ahead near 200 → protect.',
    how: '(banked + stay) − max over players of (banked + stay). 0 means you are tied for the lead.',
    example: 'You 140, leader 155 → −15.',
    related: [StatId.pointsNeeded],
  ),
  StatId.closestOpponent: TooltipCopy(
    title: 'Opponent closest to Flip 7',
    what: 'Non-busted opponent with the most number cards in their line.',
    why: 'They may end the round on you. Freeze / Flip 3 them if it is legal.',
    how: 'Max number-card count among other seats that have not busted.',
    example: 'Maya 5/7, you 3/7 → Maya is the threat.',
    related: [StatId.unique],
  ),
  StatId.mostDangerous: TooltipCopy(
    title: 'Most dangerous held number',
    what: 'The face in this line with the most remaining bust copies.',
    why: 'A 12 with eight copies left is why mid-hand STOP happens.',
    how: 'Among held faces, the one with the most remaining killer copies.',
    example: 'Hold 3, 8, 12. Remaining killers: 3×2, 8×5, 12×9 → 12 is the danger.',
    related: [StatId.killers],
  ),
  StatId.highCardDensity: TooltipCopy(
    title: 'High-card density',
    what: 'Share of the remaining deck that is 10+ (classic 10–12, Vengeance 10–13).',
    why: 'High cards score more but are also the most common duplicates.',
    how: 'Remaining 10+ number cards / remaining.',
    example: 'Start of classic: (10+11+12)/94 ≈ 35%.',
    related: [StatId.deckAverage],
  ),
  StatId.remainingDeck: TooltipCopy(
    title: 'Remaining deck',
    what: 'Cards left in the draw pile (not in front of players, not in discard).',
    why: 'When this hits 0, discard is reshuffled; cards still in front of players stay out.',
    how: 'Sum of remaining counts on the heat pad.',
    example: 'Classic start: 94. After 12 cards in play: 82.',
    related: [StatId.deckAverage],
  ),
};

// ─── English alias (kept for callers that don't have locale context) ──────────
String rightNowEn(StatId id, PlayerStats s) => rightNow(id, s);

String rightNow(StatId id, PlayerStats s) {
  switch (id) {
    case StatId.recommendation:
      return 'Advice ${s.adviceLabel}. Must hit: ${s.mustHit}. EV edge ${s.evEdge.toStringAsFixed(1)}, Safe ${s.pct(s.safePct)}.';
    case StatId.evHit:
      return 'EV(hit) = ${s.evHit.toStringAsFixed(2)} vs Stay ${s.stayScore}.';
    case StatId.stayScore:
      return 'Stay score = ${s.stayScore} (round). Banked + round = ${s.cumulative}.';
    case StatId.evEdge:
      return 'EV edge = ${s.evHit.toStringAsFixed(2)} − ${s.stayScore} = ${s.evEdge.toStringAsFixed(2)}.';
    case StatId.safePct:
      return 'Safe ${s.safeCards} / ${s.remainingTotal} = ${s.pct(s.safePct)}. Second Chance: ${s.hasSecondChance}.';
    case StatId.bustPct:
      return 'Killers ${s.killerTotal} / ${s.remainingTotal} = ${s.pct(s.bustPct)}.';
    case StatId.killers:
      if (s.killers.isEmpty) return 'No killer cards in the remaining deck.';
      return s.killers.map((k) => '${k.card.label}×${k.count}').join(', ');
    case StatId.safeCards:
      return '${s.safeCards} safe cards of ${s.remainingTotal} remaining.';
    case StatId.pNewNumber:
      return 'P(new number) = ${s.pct(s.pNewNumber)}.';
    case StatId.pDuplicate:
      return 'P(duplicate) = ${s.pct(s.pDuplicate)}.';
    case StatId.pModifier:
      return 'P(modifier) = ${s.pct(s.pModifier)}.';
    case StatId.pAction:
      return 'P(action) = ${s.pct(s.pAction)}.';
    case StatId.expectedSafeFace:
      return 'Expected safe face = ${s.expectedSafeFace.toStringAsFixed(2)}.';
    case StatId.deckAverage:
      return 'Deck average = ${s.deckAverage.toStringAsFixed(2)} over ${s.remainingTotal} cards.';
    case StatId.surviveCurve:
      return [
        for (var i = 0; i < s.survive.length; i++)
          '${i + 1}: ${s.pct(s.survive[i])}',
      ].join('  ·  ');
    case StatId.flipNSurvive:
      return 'Flip ${s.flipN} survive = ${s.pct(s.flipNSurvive)}.';
    case StatId.unique:
      return '${s.unique}/7 number cards.';
    case StatId.missing:
      if (s.missing.isEmpty) return 'No missing faces.';
      return s.missing.map((m) => '${m.face} (${m.remaining} left)').join(', ');
    case StatId.pFlip7Next:
      return 'P(Flip 7 next) = ${s.pct(s.pFlip7Next)}.';
    case StatId.pFlip7KeepHitting:
      return 'P(Flip 7 if keep hitting) = ${s.pct(s.pFlip7KeepHitting)}.';
    case StatId.flip7ScoreNow:
      return 'Current line + 15 = ${s.flip7ScoreNow}.';
    case StatId.actionThreat:
      if (s.actionP.isEmpty) return 'No actions in this mode.';
      return s.actionP.entries
          .map((e) => '${e.key.label} ${s.pct(e.value)}')
          .join('  ·  ');
    case StatId.pointsNeeded:
      return 'Need ${s.pointsNeeded} more to 200 (projected ${s.cumulative}).';
    case StatId.leadVsLeader:
      final n = s.leadVsLeader;
      if (n == 0) return 'Tied for the lead (projected ${s.cumulative}).';
      if (n > 0) return 'Leading by $n.';
      return 'Behind by ${-n}.';
    case StatId.closestOpponent:
      return '${s.closestOpponentName} at ${s.closestOpponentUnique}/7.';
    case StatId.mostDangerous:
      if (s.mostDangerousFace == null) {
        return 'No numbers in the line yet.';
      }
      return 'Face ${s.mostDangerousFace} has ${s.mostDangerousRemain} killer copies left.';
    case StatId.highCardDensity:
      return 'High-card density = ${s.pct(s.highCardDensity)}.';
    case StatId.remainingDeck:
      return '${s.remainingTotal} cards in the draw pile.';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Turkish tooltip map
// ─────────────────────────────────────────────────────────────────────────────

const Map<StatId, TooltipCopy> kTooltipsTr = {
  StatId.recommendation: TooltipCopy(
    title: 'Öneri',
    what: 'Baktığınız oyuncu için sonraki çekim kararı: ÇEK, DÜŞÜN ya da DUR.',
    why: 'Masada Güvenli% ve BD\'yi ayrı ayrı hesap yapmak yerine tek bakışta karar ver.',
    how: 'ÇEK: Çekmek zorundaysa (Sıfır var), BD(çek) açıkça üstündeyse veya Flip 7 yakınsa. '
        'DÜŞÜN: BD avantajı küçükse. DUR: Çekmenin puan kaybettirmesi bekleniyor.',
    example: 'Dur 22, BD 19, Güvenli %38 → DUR. Dur 8, BD 14, Güvenli %80 → ÇEK.',
    related: [StatId.evHit, StatId.safePct, StatId.evEdge],
  ),
  StatId.evHit: TooltipCopy(
    title: 'BD (çek)',
    what: 'Bu oyuncu bir kart daha çekerse tur sonunda beklenen puan.',
    why: 'Çekmek ile kasaya almak arasındaki değer farkını gösterir.',
    how: 'Her kart türü için: P(kart) × sonuçtaki tur puanı. Battı = 0. '
        'Dondurulma ≈ Dur. Flip 3/4/Just One More simüle edilir. Çal/Takas/At anlık skoru korur.',
    example: 'Kartların %10\'u batırıyor (0 puan), %90\'ı 20\'yi 26\'ya çıkarıyor → BD ≈ 0.9×26 = 23.4.',
    related: [StatId.stayScore, StatId.evEdge],
  ),
  StatId.stayScore: TooltipCopy(
    title: 'Dur skoru',
    what: 'Oyuncu şu an dursa alacağı tur puanı.',
    why: 'Çekerek riske attığın miktar. BD(çek) bunun altındaysa çekmek kayıplı.',
    how: 'Klasik: sayıların toplamı → ×2 varsa → +modifiyeler → +15 Flip 7. '
        'İntikam: toplam → ÷2 (alta yuvarlama) → −modifiyeler (0\'ın altına inmez, Acımasız hariç) → +15 Flip 7. '
        'Sıfır, Flip 7 olmadan 0 sayar. Battı = 0.',
    example: 'Sayılar 8+6+3=17, ×2 → 34, +4 → 38.',
    related: [StatId.evHit, StatId.flip7ScoreNow],
  ),
  StatId.evEdge: TooltipCopy(
    title: 'BD avantajı',
    what: 'BD(çek) − Dur skoru. Pozitif = çekmek beklenen değer açısından daha iyi.',
    why: 'Bir kart çekerek ne kadar beklenen değer kazanıp kaybettiğini gösterir.',
    how: 'BD(çek) − Dur skoru.',
    example: 'BD 24.0, Dur 20 → avantaj +4.0 (çek).',
    related: [StatId.evHit, StatId.stayScore],
  ),
  StatId.safePct: TooltipCopy(
    title: 'Güvenli %',
    what: 'Bir sonraki kartın bu oyuncuyu batırmama olasılığı.',
    why: 'Bir çekimde ham hayatta kalma şansı; puan hesabına girmeden.',
    how: '(kalan − öldürücü kartlar) / kalan. Öldürücüler: hattaki sayıların kalan kopyaları. '
        'İkinci Şans varsa sayı batışı 0\'a düşer. Şanssız 7 asla batırmaz. Şanslı 13 ikinci 13\'e izin verir.',
    example: '11 öldürücü, 48 kart → Güvenli %77.1.',
    related: [StatId.bustPct, StatId.killers],
  ),
  StatId.bustPct: TooltipCopy(
    title: 'Batış %',
    what: 'Bir sonraki kartın kopya sayı olarak batırma ihtimali (İkinci Şans hariç).',
    why: 'Güvenli%\'nin aynası. Yüksek batış % neden 12 tutmanın tehlikeli olduğunu açıklar.',
    how: 'öldürücü kartlar / kalan.',
    example: '11 / 48 = %22.9 batış.',
    related: [StatId.safePct, StatId.killers],
  ),
  StatId.killers: TooltipCopy(
    title: 'Kalan öldürücüler',
    what: 'Kalan destede bu oyuncuyu bir sonraki çekimde batıracak kartlar (türe göre).',
    why: 'Mevcut destede hangi sayının gerçek tehlike olduğunu gösterir.',
    how: 'Hattaki her yüz için kalan kopyalar sayılır; Şanslı 13 / Şanssız 7 / İkinci Şans istisnaları geçerli.',
    example: 'Hattında 12 ve 9 var. Destede sekiz 12, dört 9 → 12×8, 9×4.',
    related: [StatId.mostDangerous, StatId.bustPct],
  ),
  StatId.safeCards: TooltipCopy(
    title: 'Kalan güvenli kartlar',
    what: 'Bir sonraki çekimde batırmayacak kalan kartlar.',
    why: 'Yeniden karıştırma sonrası deste kısaldığında mutlak sayı önemlidir.',
    how: 'kalan − öldürücüler.',
    example: '48 kalan, 11 öldürücü → 37 güvenli.',
    related: [StatId.safePct],
  ),
  StatId.pNewNumber: TooltipCopy(
    title: 'O(yeni sayı)',
    what: 'Bir sonraki kartın hatta olmayan yeni bir yüz değeri taşıma olasılığı.',
    why: 'Flip 7\'ye ilerleme. 6 sayıda bu aynı zamanda O(Flip 7 sonraki).',
    how: 'Yüzü hatta olmayan kalan sayı kartları (Şanssız 7 hariç, hat sıfırlar).',
    example: 'Hattında 0, 1, 4 eksik. Bu yüzler destede 8 kopya, 50 kartta → %16.',
    related: [StatId.pFlip7Next, StatId.missing],
  ),
  StatId.pDuplicate: TooltipCopy(
    title: 'O(kopya sayı)',
    what: 'Bir sonraki kartın zaten tuttuğun bir sayıyla eşleşme ihtimali (İkinci Şans öncesi).',
    why: 'İkinci Şans olsa bile bu, sigortayı harcama ihtimalin.',
    how: 'Tutulan yüzlerin kalan kopyaları (Şanssız 7 hariç).',
    example: 'İkinci Şansın yoksa Batış% ile aynı.',
    related: [StatId.bustPct],
  ),
  StatId.pModifier: TooltipCopy(
    title: 'O(modifiye)',
    what: 'Bir sonraki kartın puan modifiyesi olma ihtimali (batırmaz).',
    why: 'Flip 7 ilerlemesi olmadan puan kazanma şansı.',
    how: 'Kalan modifiye sayısı / kalan deste.',
    example: 'Klasik: 94 kartlık destede 6 modifiye → başlangıçta %6.4.',
    related: [StatId.pAction],
  ),
  StatId.pAction: TooltipCopy(
    title: 'O(aksiyon)',
    what: 'Bir sonraki kartın aksiyon kartı olma ihtimali (batırmaz).',
    why: 'Aksiyonlar kimlerin çekeceğini, dondurulan oyuncuyu veya çal/takas/at durumunu değiştirir.',
    how: 'Kalan aksiyon sayısı / kalan deste.',
    example: 'Klasik: 9 aksiyon / 94 ≈ %9.6 başlangıçta.',
    related: [StatId.actionThreat],
  ),
  StatId.expectedSafeFace: TooltipCopy(
    title: 'Beklenen güvenli yüz',
    what: 'Batırmayan bir sayı kartı çekilirse bu kartın ortalama yüz değeri.',
    why: 'Modifiyelerden önce "iyi" bir çekimin kaç puan ettirdiğini gösterir.',
    how: 'Batırmayacak kalan sayı kartlarının ağırlıklı ortalaması (Şanssız 7 hariç).',
    example: 'Kalan kartların çoğu 10–12 → beklenen güvenli yüz yaklaşık 10.',
    related: [StatId.deckAverage],
  ),
  StatId.deckAverage: TooltipCopy(
    title: 'Deste ortalaması',
    what: 'Kalan tüm kartların (sayılar + toplamalı modifiyeler) ortalama yazdığı değer.',
    why: '"Destede ne kaldı" için kaba gösterge — BD(çek)\'den farklıdır.',
    how: '(kalan sayı yüzleri toplamı + kalan +/− modifiyeler) / kalan. ×2 ve ÷2 sıfır ekler.',
    example: 'Tam klasik deste: 94 kartta 680 toplam → 7.23.',
    related: [StatId.evHit],
  ),
  StatId.surviveCurve: TooltipCopy(
    title: 'Hayatta kalma eğrisi',
    what: 'Bu oyuncu 1–6 kart daha çekmek zorunda kalırsa batmama olasılığı.',
    why: 'Riskin ne kadar hızlı arttığını gösterir — Flip 3/4 öncesinde önemlidir.',
    how: 'Mevcut desteden Monte Carlo. İkinci Şans ilk kopyayı kurtarır. Şanssız 7 hattı sıfırlar. '
        'Yolda Flip 7 hayatta saydırılır.',
    example: 'Hayatta kal 1: %78. Hayatta kal 3: %51. Hayatta kal 6: %18.',
    related: [StatId.flipNSurvive, StatId.safePct],
  ),
  StatId.flipNSurvive: TooltipCopy(
    title: 'Flip N hayatta kal',
    what: 'Zorla Flip Three (klasik) veya Flip Four (İntikam) karşısında hayatta kalma ihtimali.',
    why: 'Flip 3/4 atmadan önce veya sana atıldığında bu ihtimale bak.',
    how: 'k=3 veya k=4 için hayatta kalma eğrisi değeri.',
    example: 'Boş klasik el, tam deste: Flip 3 hayatta kalma yüksek (3 kartta yalnızca bir çift batırır).',
    related: [StatId.surviveCurve],
  ),
  StatId.unique: TooltipCopy(
    title: 'Flip 7\'ye kaç sayı',
    what: 'Hatta kaç sayı kartı var (7 gerekiyor). İki Şanslı 13 ikişer sayar.',
    why: 'Bonus saati. 6\'da bir sonraki yeni sayı eli anında bitirir.',
    how: 'Hattaki sayı kartları sayılır; modifiye ve aksiyonlar sayılmaz.',
    example: '5, 8, 12, +4, İkinci Şans → 3/7.',
    related: [StatId.missing, StatId.pFlip7Next],
  ),
  StatId.missing: TooltipCopy(
    title: 'Eksik sayılar',
    what: 'Hatta olmayan yüzler ve her birinden destede kaç kopya kaldığı.',
    why: 'Flip 7\'nin hâlâ mümkün olup olmadığını görürsün (tüm eksik yüzler bittiyse olmaz).',
    how: '0–12 (veya 0–13) arasında tutulmayan her yüz için U7/L13 dahil kalan kopyalar.',
    example: 'Eksik 0 (1 kaldı), 1 (1 kaldı), 4 (3 kaldı).',
    related: [StatId.pFlip7KeepHitting],
  ),
  StatId.pFlip7Next: TooltipCopy(
    title: 'O(Flip 7 sonraki kart)',
    what: 'Bir sonraki kartın yedi sayıyı tamamlama ihtimali.',
    why: '6 sayıda bu genellikle Batış% yüksek görünse bile ÇEK kararı verir.',
    how: 'Hat 6 sayı değilse 0; değilse O(yeni sayı).',
    example: '6 sayı, 12 yeni sayı kartı, 40 kalan → %30.',
    related: [StatId.pNewNumber, StatId.unique],
  ),
  StatId.pFlip7KeepHitting: TooltipCopy(
    title: 'O(hep çekersen Flip 7)',
    what: 'Bu oyuncu hiç durmazsa batmadan 7 sayıya ulaşma ihtimali.',
    why: '"Flip 7\'ye gitme" yolunun hayal mi yoksa gerçek bir yol mu olduğunu gösterir.',
    how: 'Monte Carlo: bat ya da Flip 7 olana kadar çek; mevcut deste (gerekirse yeniden karıştır).',
    example: '1 güvenli düşük kart: yüksek. İkinci Şanssız altı yüksek kart: çok düşük.',
    related: [StatId.missing, StatId.surviveCurve],
  ),
  StatId.flip7ScoreNow: TooltipCopy(
    title: 'Şimdi Flip 7 olursa skor',
    what: 'Mevcut sayı + modifiye skoru artı +15 bonusu (sanki zaten 7 sayın var).',
    why: 'Bu hattan bir Flip 7 ödemesinin alt sınırı — ekstra sayılar daha fazla ekler.',
    how: 'Bonus olmadan Dur skoru, sonra +15. Varsayımsal ekstra yüzler eklenmez.',
    example: 'Hat 28 değerinde → Flip 7 skoru 43.',
    related: [StatId.stayScore],
  ),
  StatId.actionThreat: TooltipCopy(
    title: 'Aksiyon tehdidi',
    what: 'Bir sonraki kartın her bir aksiyon olma ihtimali.',
    why: 'Klasik: Dondur seni kasaya alır; Flip 3 zorla çektirir. '
        'İntikam: Durmuş olmak güvenlik değil — Çal/Takas/At seni hâlâ etkiler.',
    how: 'O aksiyonun kopya sayısı / kalan.',
    example: '94\'te 3 Dondur → başlangıçta %3.2.',
    related: [StatId.pAction, StatId.flipNSurvive],
  ),
  StatId.pointsNeeded: TooltipCopy(
    title: 'Gereken puan',
    what: 'Şu an dursalar bu tur dahil 200\'e ulaşmak için gereken puan.',
    why: 'Sadece 4 puan kaldıysa ve Dur 12 ise, cazip BD olsa bile DUR.',
    how: 'max(0, 200 − (kasada + dur skoru)).',
    example: 'Kasada 188, dur 10 → 2 gerekiyor (zaten yeterli).',
    related: [StatId.leadVsLeader],
  ),
  StatId.leadVsLeader: TooltipCopy(
    title: 'Lider farkı',
    what: 'Bu oyuncunun tahmini toplam skoru eksi mevcut liderin tahmini skoru.',
    why: 'Gerideysen çekmen gerekebilir. 200\'e yakın öndeydeysen koru.',
    how: '(kasada + dur) − tüm oyuncular arasındaki maks(kasada + dur). 0 = liderle eşit.',
    example: 'Sen 140, lider 155 → −15.',
    related: [StatId.pointsNeeded],
  ),
  StatId.closestOpponent: TooltipCopy(
    title: 'Flip 7\'ye en yakın rakip',
    what: 'Batmamış rakipler arasında hattında en çok sayı olanı.',
    why: 'O eli sana bitirebilir. Mümkünse Dondur / Flip 3 at.',
    how: 'Batmamış diğer koltuklardaki maksimum sayı kartı.',
    example: 'Maya 5/7, sen 3/7 → Maya tehdittir.',
    related: [StatId.unique],
  ),
  StatId.mostDangerous: TooltipCopy(
    title: 'En tehlikeli tutulan sayı',
    what: 'Hattaki sayılar arasında en fazla öldürücü kopyası kalan yüz.',
    why: 'Sekiz kopyası kalan bir 12, el ortasında DUR kararının nedenidir.',
    how: 'Tutulan yüzler arasında en fazla kalan öldürücüye sahip olan.',
    example: 'Hatta 3, 8, 12. Öldürücüler: 3×2, 8×5, 12×9 → 12 tehlikeli.',
    related: [StatId.killers],
  ),
  StatId.highCardDensity: TooltipCopy(
    title: 'Yüksek kart yoğunluğu',
    what: 'Kalan destenin 10+ değerindeki payı (klasik 10–12, İntikam 10–13).',
    why: 'Yüksek kartlar daha fazla puan kazandırır ama aynı zamanda en yaygın kopyalardır.',
    how: 'Kalan 10+ sayı kartları / kalan toplam.',
    example: 'Klasik başlangıç: (10+11+12)/94 ≈ %35.',
    related: [StatId.deckAverage],
  ),
  StatId.remainingDeck: TooltipCopy(
    title: 'Kalan deste',
    what: 'Çekme destesindeki kartlar (oyuncuların önünde olmayan, atık yığınında olmayan).',
    why: 'Bu 0\'a düşünce atık yeniden karıştırılır; oyuncuların önündeki kartlar dışarıda kalır.',
    how: 'Isı paletindeki kalan sayıların toplamı.',
    example: 'Klasik başlangıç: 94. 12 kart oyunda: 82.',
    related: [StatId.deckAverage],
  ),
};
