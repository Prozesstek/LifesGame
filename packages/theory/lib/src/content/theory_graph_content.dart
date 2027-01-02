/// Der Theoriegraph, wie er im Spiel steht (ADR-0019, ADR-0050).
///
/// **Drei Ebenen.** Oben die vier Wurzeln, seit ADR-0051 je einen Punkt
/// wert — auch welches Gebiet man betritt, ist eine Wahl. Darunter die
/// **Zwischenebenen** aus Issue #54 — „Kraft & Muskulatur", „Beziehungen",
/// „Physik" —, jede einen Punkt und eine Einführungsseite wert. Darunter
/// die Themen. Wer die Zwischenebene nicht öffnet, kommt an ihre Themen
/// nicht heran: Die Wahl eines Gebiets ist selbst eine Entscheidung
/// (ADR-0037, Grundsatz 1).
///
/// **Die meisten Überschriften sind noch leer.** Sie stehen als
/// [TheoryPlaceholder] im Bild, grau und mit „Inhalt folgt", damit man
/// sieht, wie groß der Baum wird. Wird eine befüllt, wandert sie mit
/// derselben Id nach oben in die Knoten.
///
/// **Das Handbuch steht seit ADR-0070 hier**, als fünf Knoten unter
/// *Gewohnheiten*: Seine Seiten stammen aus demselben Buch wie die vier
/// Regeln daneben. Sie kosten wie alles einen Punkt, und seit ADR-0078
/// kommen die Punkte dafür mit dem Level — zum Start gibt es einen.
///
/// Die Themen der ersten Stunde stammen aus den alten flachen Zweigen und
/// werden hier nur verdrahtet — der Inhalt steht weiterhin in
/// `*_branch.dart` und wird nicht kopiert.
library;

import '../node.dart';
import '../node_graph.dart';
import '../placeholder.dart';
import 'area_pages.dart';
import 'ausdauer_pages.dart';
import 'geist_branch.dart';
import 'gewohnheiten_pages.dart';
import 'habits_branch.dart';
import 'gesellschaft_branch.dart';
import 'koerper_branch.dart';
import 'koerper_geist_pages.dart';
import 'philosophie_pages.dart';
import 'kraft_pages.dart';
import 'psychologie_pages.dart';
import 'root_pages.dart';
import 'wissenschaft_branch.dart';
import 'wissenschaft_gesellschaft_pages.dart';

/// Zwei Themen hängen an **zwei** Stellen — der Beleg dafür, dass die
/// Struktur ein Graph ist und kein Baum:
///
/// * *Stress* gehört zu Schlaf & Regeneration und zu Geist.
/// * *Vergleich* gehört zu Medien & Information und zu Geist.
///
/// Zum Öffnen genügt eine der beiden Stellen (ADR-0019). Alte Stände
/// übernimmt `TheoryGraph.withSoleParents`; diese beiden schenken dabei
/// nichts, weil unklar ist, über welchen Eltern sie geöffnet wurden.
final TheoryGraph theoryGraph = TheoryGraph(
  <TheoryNode>[
    // ----------------------------------------------------------------
    // Wurzeln — ein Punkt (ADR-0051)
    // ----------------------------------------------------------------
    const TheoryNode(id: 'koerper', lesson: koerperRootPage, iconId: 'body'),
    const TheoryNode(id: 'geist', lesson: geistRootPage, iconId: 'mind'),
    const TheoryNode(
      id: 'wissenschaft',
      lesson: wissenschaftRootPage,
      iconId: 'science',
    ),
    const TheoryNode(
      id: 'gesellschaft',
      lesson: gesellschaftRootPage,
      iconId: 'society',
    ),

    // ----------------------------------------------------------------
    // Körper
    // ----------------------------------------------------------------
    const TheoryNode(
      id: 'kraft-muskulatur',
      lesson: kraftPage,
      iconId: 'strength',
      parentIds: <String>['koerper'],
    ),
    TheoryNode(
      id: 'koerper-bewegung',
      kurz: 'Kleinste Dosis',
      lesson: koerperBranch.lessons[1],
      iconId: 'run',
      // Funkenstoß kam bis ADR-0079 von hier; jetzt bringt ihn die
      // erste bestandene Seite, welche es auch ist.
      parentIds: const <String>['kraft-muskulatur'],
    ),
    const TheoryNode(
      id: 'kraft-hypertrophie',
      kurz: 'Muskelwachstum',
      lesson: hypertrophiePage,
      iconId: 'muscle',
      parentIds: <String>['kraft-muskulatur'],
      unlocksAbility: 'kriegsschrei',
    ),
    const TheoryNode(
      id: 'kraft-intensitaet',
      kurz: 'Nah ans Versagen',
      lesson: intensitaetPage,
      iconId: 'gauge',
      parentIds: <String>['kraft-muskulatur'],
      unlocksAbility: 'steinschlag',
    ),
    const TheoryNode(
      id: 'kraft-trainingsplanung',
      lesson: trainingsplanungPage,
      iconId: 'plan',
      parentIds: <String>['kraft-muskulatur'],
    ),
    const TheoryNode(
      id: 'kraft-technik',
      lesson: technikPage,
      iconId: 'technique',
      parentIds: <String>['kraft-muskulatur'],
      unlocksAbility: 'rammbock',
    ),
    const TheoryNode(
      id: 'kraft-muskelkater',
      kurz: 'Muskelkater',
      lesson: muskelkaterPage,
      iconId: 'recovery',
      parentIds: <String>['kraft-muskulatur'],
    ),
    const TheoryNode(
      id: 'ausdauer-fitness',
      lesson: ausdauerPage,
      iconId: 'endurance',
      parentIds: <String>['koerper'],
    ),
    const TheoryNode(
      id: 'ausdauer-herz',
      kurz: 'Das Herz',
      lesson: herzPage,
      iconId: 'heartbeat',
      parentIds: <String>['ausdauer-fitness'],
    ),
    const TheoryNode(
      id: 'ausdauer-vo2max',
      kurz: 'VO₂max',
      lesson: vo2maxPage,
      iconId: 'lungs',
      parentIds: <String>['ausdauer-fitness'],
    ),
    const TheoryNode(
      id: 'ausdauer-grundlage',
      lesson: grundlagePage,
      iconId: 'jog',
      parentIds: <String>['ausdauer-fitness'],
      unlocksAbility: 'rueckenwind',
    ),
    const TheoryNode(
      id: 'ausdauer-intervalle',
      lesson: intervallPage,
      iconId: 'intervals',
      parentIds: <String>['ausdauer-fitness'],
      unlocksAbility: 'glutspur',
    ),
    const TheoryNode(
      id: 'ausdauer-energie',
      kurz: 'Energie',
      lesson: energiePage,
      iconId: 'battery',
      parentIds: <String>['ausdauer-fitness'],
    ),
    const TheoryNode(
      id: 'ernaehrung',
      lesson: ernaehrungPage,
      iconId: 'nutrition',
      parentIds: <String>['koerper'],
    ),
    TheoryNode(
      id: 'koerper-ernaehrung',
      kurz: 'Essen & Umgebung',
      lesson: koerperBranch.lessons[2],
      iconId: 'food',
      parentIds: const <String>['ernaehrung'],
      unlocksAbility: 'wurzelgriff',
    ),
    const TheoryNode(
      id: 'schlaf-regeneration',
      lesson: schlafRegenerationPage,
      iconId: 'moon',
      parentIds: <String>['koerper'],
      unlocksAbility: 'ruhepuls',
    ),
    TheoryNode(
      id: 'koerper-schlaf',
      kurz: 'Schlaf',
      lesson: koerperBranch.lessons[0],
      iconId: 'sleep',
      parentIds: const <String>['schlaf-regeneration'],
      unlocksAbility: 'aurastrom',
    ),
    const TheoryNode(
      id: 'koerper-erholung',
      kurz: 'Erholung',
      lesson: erholungPage,
      iconId: 'pause',
      parentIds: <String>['schlaf-regeneration'],
      unlocksAbility: 'wassergrube',
    ),
    const TheoryNode(
      id: 'koerper-stress',
      kurz: 'Stress',
      lesson: stressPage,
      iconId: 'storm',
      parentIds: <String>['schlaf-regeneration', 'geist'],
    ),

    // ----------------------------------------------------------------
    // Geist
    // ----------------------------------------------------------------
    const TheoryNode(
      id: 'geist-psychologie',
      lesson: psychologiePage,
      iconId: 'psyche',
      parentIds: <String>['geist'],
    ),
    TheoryNode(
      id: 'geist-aufmerksamkeit',
      kurz: 'Aufmerksamkeit',
      lesson: geistBranch.lessons[0],
      iconId: 'focus',
      parentIds: const <String>['geist-psychologie'],
      unlocksAbility: 'zeitdehnung',
    ),
    const TheoryNode(
      id: 'geist-wiederholung',
      kurz: 'Wiederholen',
      lesson: wiederholungPage,
      iconId: 'repeat',
      parentIds: <String>['geist-psychologie'],
      unlocksAbility: 'klingenwirbel',
    ),
    const TheoryNode(
      id: 'psychologie-konformitaet',
      kurz: 'Macht der Mehrheit',
      lesson: aschPage,
      iconId: 'crowd',
      parentIds: <String>['geist-psychologie'],
      unlocksAbility: 'fanghaken',
    ),
    const TheoryNode(
      id: 'psychologie-gehorsam',
      lesson: milgramPage,
      iconId: 'authority',
      parentIds: <String>['geist-psychologie'],
    ),
    const TheoryNode(
      id: 'psychologie-bystander',
      lesson: bystanderPage,
      iconId: 'bystander',
      parentIds: <String>['geist-psychologie'],
      unlocksAbility: 'schattenschritt',
    ),
    const TheoryNode(
      id: 'psychologie-gedaechtnis',
      kurz: 'Erinnerung',
      lesson: gedaechtnisPage,
      iconId: 'memory',
      parentIds: <String>['geist-psychologie'],
      unlocksAbility: 'rueckspulen',
    ),
    const TheoryNode(
      id: 'psychologie-emotionen',
      kurz: 'Gefühle',
      lesson: emotionenPage,
      iconId: 'emotion',
      parentIds: <String>['geist-psychologie'],
      unlocksAbility: 'kampfrausch',
    ),
    const TheoryNode(
      id: 'selbstentwicklung',
      lesson: selbstentwicklungPage,
      iconId: 'growth',
      parentIds: <String>['geist'],
    ),
    TheoryNode(
      id: 'geist-gedanken',
      kurz: 'Gedanken',
      lesson: geistBranch.lessons[1],
      iconId: 'thought',
      parentIds: const <String>['selbstentwicklung'],
      unlocksAbility: 'frostnebel',
    ),
    TheoryNode(
      id: 'geist-unbehagen',
      kurz: 'Unbehagen',
      lesson: geistBranch.lessons[2],
      iconId: 'endure',
      parentIds: const <String>['selbstentwicklung'],
    ),
    const TheoryNode(
      id: 'geist-motivation',
      kurz: 'Motivation',
      lesson: motivationPage,
      iconId: 'spark',
      parentIds: <String>['selbstentwicklung'],
    ),
    // Gewohnheiten -- wächst aus dem, was gerade gelesen wird: Überkapitel,
    // darunter die vier Regeln, darunter je Regel eine Seite.
    //
    // **Dazwischen die fünf Seiten des früheren Handbuchs** (ADR-0070),
    // mit ihren alten Lektions-Ids: Wer sie bestanden hat, behält sie.
    // „Zwei Minuten reichen" ist Regel 3, „Mach es einfach", und hängt
    // deshalb bei den Regeln. Die Reihenfolge hier ist die, in der
    // „Weiterlesen" vorschlägt.
    const TheoryNode(
      id: 'gewohnheiten',
      lesson: gewohnheitenPage,
      iconId: 'habit',
      parentIds: <String>['selbstentwicklung'],
    ),
    TheoryNode(
      id: 'gewohnheiten-systeme',
      kurz: 'Systeme',
      lesson: habitsBranch.lessons[0],
      iconId: 'plan',
      parentIds: const <String>['gewohnheiten'],
    ),
    TheoryNode(
      id: 'gewohnheiten-schleife',
      kurz: 'Die Schleife',
      lesson: habitsBranch.lessons[1],
      iconId: 'repeat',
      parentIds: const <String>['gewohnheiten'],
    ),
    const TheoryNode(
      id: 'gewohnheiten-vier-regeln',
      lesson: vierRegelnPage,
      iconId: 'rules',
      parentIds: <String>['gewohnheiten'],
    ),
    const TheoryNode(
      id: 'gewohnheiten-offensichtlich',
      kurz: 'Offensichtlich',
      lesson: offensichtlichPage,
      iconId: 'eye',
      parentIds: <String>['gewohnheiten-vier-regeln'],
      unlocksAbility: 'schnappfalle',
    ),
    const TheoryNode(
      id: 'gewohnheiten-attraktiv',
      kurz: 'Attraktiv',
      lesson: attraktivPage,
      iconId: 'spark',
      parentIds: <String>['gewohnheiten-vier-regeln'],
    ),
    TheoryNode(
      id: 'gewohnheiten-zwei-minuten',
      kurz: 'Zwei Minuten',
      lesson: habitsBranch.lessons[2],
      iconId: 'intervals',
      parentIds: const <String>['gewohnheiten-vier-regeln'],
      unlocksAbility: 'zinseszins',
    ),
    TheoryNode(
      id: 'gewohnheiten-nie-zweimal',
      kurz: 'Nie zweimal',
      lesson: habitsBranch.lessons[3],
      iconId: 'link',
      parentIds: const <String>['gewohnheiten'],
    ),
    TheoryNode(
      id: 'gewohnheiten-identitaet',
      lesson: habitsBranch.lessons[4],
      iconId: 'psyche',
      parentIds: const <String>['gewohnheiten'],
    ),
    const TheoryNode(
      id: 'philosophie',
      lesson: philosophiePage,
      iconId: 'philosophy',
      parentIds: <String>['geist'],
    ),
    const TheoryNode(
      id: 'philosophie-stoizismus',
      kurz: 'Stoizismus',
      lesson: stoizismusPage,
      iconId: 'stoic',
      parentIds: <String>['philosophie'],
      unlocksAbility: 'rankenpeitsche',
    ),
    const TheoryNode(
      id: 'philosophie-ethik',
      kurz: 'Ethik',
      lesson: ethikPage,
      iconId: 'ethics',
      parentIds: <String>['philosophie'],
    ),
    const TheoryNode(
      id: 'philosophie-fehlschluesse',
      kurz: 'Fehlschlüsse',
      lesson: fehlschluessePage,
      iconId: 'fallacy',
      parentIds: <String>['philosophie'],
    ),
    const TheoryNode(
      id: 'philosophie-sokrates',
      kurz: 'Sokrates',
      lesson: sokratesPage,
      iconId: 'dialogue',
      parentIds: <String>['philosophie'],
    ),
    const TheoryNode(
      id: 'philosophie-existenzialismus',
      kurz: 'Freiheit & Sinn',
      lesson: existenzialismusPage,
      iconId: 'boulder',
      parentIds: <String>['philosophie'],
      unlocksAbility: 'wiederkehr',
    ),

    // ----------------------------------------------------------------
    // Wissenschaft
    // ----------------------------------------------------------------
    const TheoryNode(
      id: 'wissenschaftliches-denken',
      kurz: 'Wissenschaftlich denken',
      lesson: denkenPage,
      iconId: 'method',
      parentIds: <String>['wissenschaft'],
    ),
    TheoryNode(
      id: 'wissenschaft-quelle',
      kurz: 'Quellen',
      lesson: wissenschaftBranch.lessons[0],
      iconId: 'question',
      parentIds: const <String>['wissenschaftliches-denken'],
      unlocksAbility: 'prisma_barriere',
    ),
    TheoryNode(
      id: 'wissenschaft-ursache',
      kurz: 'Ursache',
      lesson: wissenschaftBranch.lessons[1],
      iconId: 'link',
      parentIds: const <String>['wissenschaftliches-denken'],
      unlocksAbility: 'vulkanbruch',
    ),
    TheoryNode(
      id: 'wissenschaft-selbsttest',
      kurz: 'Selbsttest',
      lesson: wissenschaftBranch.lessons[2],
      iconId: 'flask',
      parentIds: const <String>['wissenschaftliches-denken'],
      unlocksAbility: 'spiegelbild',
    ),
    const TheoryNode(
      id: 'wissenschaft-stichprobe',
      kurz: 'Stichprobe',
      lesson: stichprobePage,
      iconId: 'dice',
      parentIds: <String>['wissenschaftliches-denken'],
    ),
    const TheoryNode(
      id: 'wissenschaft-studie',
      kurz: 'Studien',
      lesson: studieLesenPage,
      iconId: 'news',
      parentIds: <String>['wissenschaftliches-denken'],
      unlocksAbility: 'parade',
    ),

    // ----------------------------------------------------------------
    // Gesellschaft
    // ----------------------------------------------------------------
    const TheoryNode(
      id: 'beziehungen',
      lesson: beziehungenPage,
      iconId: 'bond',
      parentIds: <String>['gesellschaft'],
    ),
    TheoryNode(
      id: 'gesellschaft-umfeld',
      kurz: 'Umfeld',
      lesson: gesellschaftBranch.lessons[0],
      iconId: 'people',
      parentIds: const <String>['beziehungen'],
      unlocksAbility: 'giftmoor',
    ),
    TheoryNode(
      id: 'gesellschaft-zugehoerigkeit',
      kurz: 'Zugehörigkeit',
      lesson: gesellschaftBranch.lessons[1],
      iconId: 'heart',
      parentIds: const <String>['beziehungen'],
    ),
    TheoryNode(
      id: 'gesellschaft-grenzen',
      kurz: 'Nein sagen',
      lesson: gesellschaftBranch.lessons[2],
      iconId: 'hand',
      parentIds: const <String>['beziehungen'],
      unlocksAbility: 'steinhaut',
    ),
    const TheoryNode(
      id: 'gesellschaft-hilfe',
      kurz: 'Um Hilfe bitten',
      lesson: hilfeBittenPage,
      iconId: 'ask',
      parentIds: <String>['beziehungen'],
      unlocksAbility: 'bluetentau',
    ),
    const TheoryNode(
      id: 'medien-information',
      lesson: medienPage,
      iconId: 'media',
      parentIds: <String>['gesellschaft'],
      unlocksAbility: 'kettenblitz',
    ),
    const TheoryNode(
      id: 'gesellschaft-vergleich',
      kurz: 'Vergleichen',
      lesson: vergleichPage,
      iconId: 'scale',
      parentIds: <String>['medien-information', 'geist'],
    ),
  ],
  placeholders: theoryPlaceholders,
);

/// Die Überschriften aus Issue #54, zu denen es noch keine Seite gibt.
///
/// Reihenfolge wie im Issue. Wer eine befüllt, nimmt sie hier heraus und
/// trägt sie mit **derselben Id** oben als Knoten ein.
const List<TheoryPlaceholder> theoryPlaceholders = <TheoryPlaceholder>[
  // Körper
  TheoryPlaceholder(
    id: 'koerperkontrolle',
    title: 'Körperkontrolle',
    iconId: 'posture',
    parentIds: <String>['koerper'],
  ),
  TheoryPlaceholder(
    id: 'biologie-des-koerpers',
    title: 'Biologie des Körpers',
    iconId: 'anatomy',
    parentIds: <String>['koerper'],
  ),

  // Geist
  TheoryPlaceholder(
    id: 'geschichte',
    title: 'Geschichte',
    iconId: 'history',
    parentIds: <String>['geist'],
  ),
  TheoryPlaceholder(
    id: 'kreativitaet',
    title: 'Kreativität',
    iconId: 'creativity',
    parentIds: <String>['geist'],
  ),

  // Gesellschaft
  TheoryPlaceholder(
    id: 'kommunikation',
    title: 'Kommunikation',
    iconId: 'speech',
    parentIds: <String>['gesellschaft'],
  ),
  TheoryPlaceholder(
    id: 'arbeit-karriere',
    title: 'Arbeit & Karriere',
    iconId: 'work',
    parentIds: <String>['gesellschaft'],
  ),
  TheoryPlaceholder(
    id: 'wirtschaft-finanzen',
    title: 'Wirtschaft & Finanzen',
    iconId: 'money',
    parentIds: <String>['gesellschaft'],
  ),
  TheoryPlaceholder(
    id: 'recht-staat',
    title: 'Recht & Staat',
    iconId: 'law',
    parentIds: <String>['gesellschaft'],
  ),
  TheoryPlaceholder(
    id: 'gesellschaft-kultur',
    title: 'Gesellschaft & Kultur',
    iconId: 'culture',
    parentIds: <String>['gesellschaft'],
  ),

  // Wissenschaft
  TheoryPlaceholder(
    id: 'physik',
    title: 'Physik',
    iconId: 'physics',
    parentIds: <String>['wissenschaft'],
  ),
  TheoryPlaceholder(
    id: 'chemie',
    title: 'Chemie',
    iconId: 'chemistry',
    parentIds: <String>['wissenschaft'],
  ),
  TheoryPlaceholder(
    id: 'biologie',
    title: 'Biologie',
    iconId: 'biology',
    parentIds: <String>['wissenschaft'],
  ),
  TheoryPlaceholder(
    id: 'mathematik',
    title: 'Mathematik',
    iconId: 'math',
    parentIds: <String>['wissenschaft'],
  ),
  TheoryPlaceholder(
    id: 'technologie-informatik',
    title: 'Technologie & Informatik',
    iconId: 'computer',
    parentIds: <String>['wissenschaft'],
  ),
  TheoryPlaceholder(
    id: 'erde-universum',
    title: 'Erde & Universum',
    iconId: 'planet',
    parentIds: <String>['wissenschaft'],
  ),
];

/// **Der Weg der Grundlagen** (ADR-0070): die fünf Seiten des früheren
/// Handbuchs und alles, was auf dem Weg zu ihnen liegt — in der
/// Reihenfolge, in der man sie öffnen kann.
///
/// Er ist das, was der Baum vorschlägt, solange noch nichts gelesen ist
/// (`TheoryProgress.nextOnPath`). Bis ADR-0078 war er auch der Grund für
/// die Zahl der Startpunkte; jetzt bezahlt der eine Startpunkt seinen
/// ersten Schritt, und jeder weitere kommt mit einem Aufstieg.
///
/// „Mach es offensichtlich" und „Mach es attraktiv" gehören nicht dazu:
/// Sie liegen daneben, nicht auf dem Weg.
const List<String> theoryBasicsPath = <String>[
  'geist',
  'selbstentwicklung',
  'gewohnheiten',
  'gewohnheiten-systeme',
  'gewohnheiten-schleife',
  'gewohnheiten-vier-regeln',
  'gewohnheiten-zwei-minuten',
  'gewohnheiten-nie-zweimal',
  'gewohnheiten-identitaet',
];

/// Die Ids der vier Wurzeln, in Anzeigereihenfolge.
const List<String> theoryRootIds = <String>[
  'koerper',
  'geist',
  'wissenschaft',
  'gesellschaft',
];
