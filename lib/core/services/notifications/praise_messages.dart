/// Inspirational praise & worship reminder copy (EN + FR).
///
/// Mixes encouragement with mood-based hymn recommendations. Hymn numbers
/// match the spirit of the suggested song in the AG hymnbook.
library;

part 'praise_messages_extra.dart';

class PraiseMessage {
  const PraiseMessage({
    required this.titleEn,
    required this.bodyEn,
    required this.titleFr,
    required this.bodyFr,
  });

  final String titleEn;
  final String bodyEn;
  final String titleFr;
  final String bodyFr;

  String titleFor(bool french) => french ? titleFr : titleEn;
  String bodyFor(bool french) => french ? bodyFr : bodyEn;
}

final _enHymnRef = RegExp(r'hymn\s+(\d+[a-z]?)', caseSensitive: false);

/// Hymn number mentioned in the English body, if any (`1`, `77a`).
String? hymnNumberInPraiseMessage(PraiseMessage message) {
  return _enHymnRef.firstMatch(message.bodyEn)?.group(1);
}

/// Daily reminders: encouragement + mood-matched hymn suggestions.
const List<PraiseMessage> kPraiseMessages = [
  // ── Existing general praise reminders ───────────────────────────────────
  PraiseMessage(
    titleEn: 'Start with praise',
    bodyEn:
        'Praise opens the day with peace. Lift your voice to God and let joy lead the way.',
    titleFr: 'Commencez par la louange',
    bodyFr:
        'La louange ouvre la journée dans la paix. Élevez votre voix vers Dieu et laissez la joie guider vos pas.',
  ),
  PraiseMessage(
    titleEn: 'Worship renews the heart',
    bodyEn:
        'Adoration softens worry and strengthens faith. Take a moment to worship Him today.',
    titleFr: 'L’adoration renouvelle le cœur',
    bodyFr:
        'L’adoration apaise les inquiétudes et fortifie la foi. Prenez un moment pour L’adorer aujourd’hui.',
  ),
  PraiseMessage(
    titleEn: 'God inhabits praise',
    bodyEn:
        'Where praise rises, God’s presence is near. Invite Him in with a song of thanksgiving.',
    titleFr: 'Dieu habite la louange',
    bodyFr:
        'Là où monte la louange, la présence de Dieu est proche. Invitez-Le par un chant de gratitude.',
  ),
  PraiseMessage(
    titleEn: 'Praise breaks heaviness',
    bodyEn:
        'When burdens feel heavy, praise lifts the spirit. Thank God—He is still faithful.',
    titleFr: 'La louange soulage le fardeau',
    bodyFr:
        'Quand le poids est lourd, la louange relève l’âme. Remerciez Dieu — Il reste fidèle.',
  ),
  PraiseMessage(
    titleEn: 'A grateful heart sings',
    bodyEn:
        'Gratitude turns ordinary moments into worship. Count His blessings and praise His name.',
    titleFr: 'Un cœur reconnaissant chante',
    bodyFr:
        'La gratitude transforme l’ordinaire en adoration. Comptez Ses bienfaits et louez Son nom.',
  ),
  PraiseMessage(
    titleEn: 'Evening thanksgiving',
    bodyEn:
        'Close the day in worship. Thank God for His mercy that carried you through.',
    titleFr: 'Action de grâce du soir',
    bodyFr:
        'Terminez la journée dans l’adoration. Remerciez Dieu pour Sa miséricorde qui vous a soutenu.',
  ),
  PraiseMessage(
    titleEn: 'Praise brings clarity',
    bodyEn:
        'Worship realigns the mind with God’s truth. Pause, praise, and find fresh perspective.',
    titleFr: 'La louange apporte la clarté',
    bodyFr:
        'L’adoration réoriente l’esprit vers la vérité de Dieu. Pausez, louez, et retrouvez une vision nouvelle.',
  ),
  PraiseMessage(
    titleEn: 'Joy is found in Him',
    bodyEn:
        'The joy of the Lord is your strength. Praise unlocks joy that circumstances cannot steal.',
    titleFr: 'La joie se trouve en Lui',
    bodyFr:
        'La joie du Seigneur est votre force. La louange libère une joie que les circonstances ne peuvent voler.',
  ),
  PraiseMessage(
    titleEn: 'Worship is a weapon',
    bodyEn:
        'Praise pushes back fear and doubt. Stand firm and exalt the name of Jesus.',
    titleFr: 'L’adoration est une arme',
    bodyFr:
        'La louange repousse la peur et le doute. Tenez ferme et exaltez le nom de Jésus.',
  ),
  PraiseMessage(
    titleEn: 'Draw near with praise',
    bodyEn:
        'Enter His gates with thanksgiving. A few honest words of praise open heaven’s door.',
    titleFr: 'Approchez-vous par la louange',
    bodyFr:
        'Entrez dans Ses portes avec des actions de grâce. Quelques paroles sincères ouvrent la porte du ciel.',
  ),
  PraiseMessage(
    titleEn: 'He is worthy',
    bodyEn:
        'Not for what we feel, but for who He is—God deserves our praise every morning and night.',
    titleFr: 'Il est digne',
    bodyFr:
        'Non pour ce que nous ressentons, mais pour qui Il est — Dieu mérite notre louange matin et soir.',
  ),
  PraiseMessage(
    titleEn: 'Praise heals the soul',
    bodyEn:
        'Worship soothes anxious thoughts. Sing to the Lord and let His peace settle over you.',
    titleFr: 'La louange guérit l’âme',
    bodyFr:
        'L’adoration apaise les pensées anxieuses. Chantez au Seigneur et laissez Sa paix vous envelopper.',
  ),
  PraiseMessage(
    titleEn: 'Faith grows in worship',
    bodyEn:
        'As you praise, faith rises. Remember His past faithfulness and trust Him again today.',
    titleFr: 'La foi grandit dans l’adoration',
    bodyFr:
        'En louant, la foi grandit. Souvenez-vous de Sa fidélité passée et faites-Lui encore confiance aujourd’hui.',
  ),
  PraiseMessage(
    titleEn: 'Make room for God',
    bodyEn:
        'A short moment of praise can change the atmosphere of your home and heart.',
    titleFr: 'Faites de la place à Dieu',
    bodyFr:
        'Un court moment de louange peut transformer l’atmosphère de votre maison et de votre cœur.',
  ),
  PraiseMessage(
    titleEn: 'Morning mercy',
    bodyEn:
        'His mercies are new every morning. Greet the day with thanksgiving and song.',
    titleFr: 'Miséricorde du matin',
    bodyFr:
        'Ses compassions se renouvellent chaque matin. Accueillez le jour avec gratitude et chant.',
  ),
  PraiseMessage(
    titleEn: 'Praise unites us',
    bodyEn:
        'When God’s people praise, hearts are knit together. Join the song of the redeemed.',
    titleFr: 'La louange nous unit',
    bodyFr:
        'Quand le peuple de Dieu loue, les cœurs se rassemblent. Joignez-vous au chant des rachetés.',
  ),
  PraiseMessage(
    titleEn: 'From worry to worship',
    bodyEn:
        'Trade anxious thoughts for a hymn of trust. God is greater than what you face.',
    titleFr: 'De l’inquiétude à l’adoration',
    bodyFr:
        'Échangez vos soucis contre un cantique de confiance. Dieu est plus grand que ce que vous traversez.',
  ),
  PraiseMessage(
    titleEn: 'Bless the Lord always',
    bodyEn:
        'In every season, bless His name. Praise is a choice that invites His presence.',
    titleFr: 'Bénissez le Seigneur toujours',
    bodyFr:
        'En toute saison, bénissez Son nom. La louange est un choix qui invite Sa présence.',
  ),
  PraiseMessage(
    titleEn: 'Worship before sleep',
    bodyEn:
        'End the day with praise and rest in His care. He watches over you through the night.',
    titleFr: 'Adorez avant de dormir',
    bodyFr:
        'Terminez la journée par la louange et reposez-vous en Sa garde. Il veille sur vous cette nuit.',
  ),
  PraiseMessage(
    titleEn: 'Open your hymnal',
    bodyEn:
        'A familiar hymn can awaken fresh love for God. Open the app and lift His name high.',
    titleFr: 'Ouvrez votre recueil',
    bodyFr:
        'Un cantique familier peut ranimer l’amour pour Dieu. Ouvrez l’application et élevez Son nom.',
  ),
  PraiseMessage(
    titleEn: 'Praise invites breakthrough',
    bodyEn:
        'Walls fall when God’s people worship. Keep praising—He is working even now.',
    titleFr: 'La louange ouvre des brèches',
    bodyFr:
        'Les murs tombent quand le peuple de Dieu adore. Continuez de louer — Il agit même maintenant.',
  ),
  PraiseMessage(
    titleEn: 'Give Him glory',
    bodyEn:
        'Everything good comes from Him. Pause and give glory to the Giver of every gift.',
    titleFr: 'Rendez-Lui gloire',
    bodyFr:
        'Tout bien vient de Lui. Pausez et rendez gloire au Donateur de tout don parfait.',
  ),
  PraiseMessage(
    titleEn: 'Let heaven hear you',
    bodyEn:
        'Your praise is not small. Heaven listens when a thankful heart sings to God.',
    titleFr: 'Que le ciel vous entende',
    bodyFr:
        'Votre louange n’est pas petite. Le ciel écoute quand un cœur reconnaissant chante à Dieu.',
  ),
  PraiseMessage(
    titleEn: 'Stay near through song',
    bodyEn:
        'Worship keeps your heart close to God through busy days. Sing, even softly.',
    titleFr: 'Restez près par le chant',
    bodyFr:
        'L’adoration garde votre cœur près de Dieu au milieu des journées chargées. Chantez, même doucement.',
  ),

  // ── Joy / rejoicing ─────────────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Feeling joyful?',
    bodyEn:
        'Is your heart full of joy? Sing hymn 1 — “To God Be the Glory” — and let gratitude overflow.',
    titleFr: 'Le cœur en joie ?',
    bodyFr:
        'Es-tu dans la joie ? Chante le cantique 1 — « À Dieu soit la gloire » — et laisse la reconnaissance déborder.',
  ),
  PraiseMessage(
    titleEn: 'A happy day in Christ',
    bodyEn:
        'Celebrate salvation with hymn 65 — “O Happy Day”. Joy is deepest when Jesus has made you free.',
    titleFr: 'Un jour heureux en Christ',
    bodyFr:
        'Célèbre le salut avec le cantique 65 — « Ô jour heureux ». La joie est plus profonde quand Jésus t’a affranchi.',
  ),
  PraiseMessage(
    titleEn: 'Sing out your joy',
    bodyEn:
        'Don’t keep the joy silent. Open hymn 68 — “Sing, Oh Sing” — and let praise ring out.',
    titleFr: 'Chante ta joie',
    bodyFr:
        'Ne garde pas ta joie en silence. Ouvre le cantique 68 — « Chantons, chantons » — et que la louange retentisse.',
  ),
  PraiseMessage(
    titleEn: 'Glad worship',
    bodyEn:
        'Worship with a bright spirit: hymn 100 — “With Gladness We Worship” — fits a cheerful heart.',
    titleFr: 'Adoration joyeuse',
    bodyFr:
        'Adore avec un esprit lumineux : le cantique 100 — « Avec allégresse » — convient à un cœur joyeux.',
  ),
  PraiseMessage(
    titleEn: 'Count the blessings',
    bodyEn:
        'Joy grows when you remember His gifts. Sing hymn 94 — “Count Your Blessings”.',
    titleFr: 'Compte les bienfaits',
    bodyFr:
        'La joie grandit quand tu te souviens de Ses dons. Chante le cantique 94 — « Compte les bienfaits ».',
  ),
  PraiseMessage(
    titleEn: 'Redeemed and glad',
    bodyEn:
        'Feeling redeemed and light? Hymn 67 — “Redeemed, Redeemed” — celebrates that wonderful destiny.',
    titleFr: 'Racheté et joyeux',
    bodyFr:
        'Tu te sens racheté et léger ? Le cantique 67 — « Quel sort merveilleux » — célèbre cette belle destinée.',
  ),

  // ── Sadness / sorrow / weariness ────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Weary and heavy?',
    bodyEn:
        'Are you tired and sad? Sing hymn 8 — “Tell It to Jesus”. He listens to every burden.',
    titleFr: 'Lassé et triste ?',
    bodyFr:
        'Es-tu lassé, rempli de tristesse ? Chante le cantique 8 — « Es-tu lassé… » — Il écoute chaque fardeau.',
  ),
  PraiseMessage(
    titleEn: 'A friend for your tears',
    bodyEn:
        'Bring your sorrow to hymn 40 — “What a Friend We Have in Jesus”. You are not alone.',
    titleFr: 'Un ami pour tes larmes',
    bodyFr:
        'Porte ta peine au cantique 40 — « Quel ami fidèle et tendre ». Tu n’es pas seul.',
  ),
  PraiseMessage(
    titleEn: 'Peace like a river',
    bodyEn:
        'When grief feels deep, hymn 36 — “When Peace Like a River” — points you to rest in His will.',
    titleFr: 'Un repos céleste',
    bodyFr:
        'Quand le chagrin est profond, le cantique 36 — « Quel repos céleste » — t’oriente vers Son repos.',
  ),
  PraiseMessage(
    titleEn: 'Stay near the Cross',
    bodyEn:
        'Hurting today? Hymn 96 — “Jesus, Keep Me Near the Cross” — draws the wounded heart to love.',
    titleFr: 'Reste près de la croix',
    bodyFr:
        'Tu souffres aujourd’hui ? Le cantique 96 — « Au pied de la sainte croix » — ramène le cœur blessé à l’amour.',
  ),
  PraiseMessage(
    titleEn: 'Softly He calls',
    bodyEn:
        'If your heart is aching, listen through hymn 77a — “Softly and Tenderly”. Jesus still invites you.',
    titleFr: 'Il appelle doucement',
    bodyFr:
        'Si ton cœur fait mal, écoute le cantique 77a — « Doucement, tendrement ». Jésus t’invite encore.',
  ),

  // ── Anxiety / worry ─────────────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Anxious thoughts?',
    bodyEn:
        'Worried about tomorrow? Sing hymn 62 — “Great Is Thy Faithfulness”. His mercies are new again.',
    titleFr: 'Des pensées inquiètes ?',
    bodyFr:
        'Inquiet pour demain ? Chante le cantique 62 — « Dieu, ta fidélité ». Ses compassions se renouvellent.',
  ),
  PraiseMessage(
    titleEn: 'Cast your cares',
    bodyEn:
        'Anxiety loses power when you pray. Hymn 40 — “What a Friend” — reminds you to take it to the Lord.',
    titleFr: 'Décharge tes soucis',
    bodyFr:
        'L’anxiété perd de sa force quand tu pries. Le cantique 40 — « Quel ami fidèle » — t’invite à tout porter à Jésus.',
  ),
  PraiseMessage(
    titleEn: 'Simply trusting',
    bodyEn:
        'Rest your mind with hymn 58 — “Simply Trusting”. Faith is quieter than fear.',
    titleFr: 'Simplement confiant',
    bodyFr:
        'Apaise ton esprit avec le cantique 58 — « À Jésus je m’abandonne ». La foi est plus calme que la peur.',
  ),
  PraiseMessage(
    titleEn: 'Trust and obey',
    bodyEn:
        'Overthinking? Hymn 61 — “Trust and Obey” — brings peace when surrender replaces control.',
    titleFr: 'Croire et obéir',
    bodyFr:
        'Trop de ruminations ? Le cantique 61 — « Croire, obéir » — donne la paix quand l’abandon remplace le contrôle.',
  ),
  PraiseMessage(
    titleEn: 'My only support',
    bodyEn:
        'When support feels thin, hymn 95 — “There’s Not a Friend” — points to Jesus as your sure help.',
    titleFr: 'Mon seul appui',
    bodyFr:
        'Quand les appuis manquent, le cantique 95 — « Mon seul appui » — te ramène à Jésus, ton secours sûr.',
  ),

  // ── Fear / courage ──────────────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Afraid today?',
    bodyEn:
        'Fear not — hymn 39 says it plainly: “Fear Not, I Am with Thee”. His love goes with you.',
    titleFr: 'La peur aujourd’hui ?',
    bodyFr:
        'Ne crains rien — le cantique 39 le dit clairement : « Ne crains rien, je t’aime ». Son amour t’accompagne.',
  ),
  PraiseMessage(
    titleEn: 'Stand up in faith',
    bodyEn:
        'Need courage? Sing hymn 32 — “Stand Up, Stand Up for Jesus”. He strengthens holy soldiers.',
    titleFr: 'Debout dans la foi',
    bodyFr:
        'Besoin de courage ? Chante le cantique 32 — « Debout, sainte cohorte ». Il fortifie Ses soldats.',
  ),
  PraiseMessage(
    titleEn: 'Hold the fort',
    bodyEn:
        'Under pressure? Hymn 29 — “Hold the Fort” — calls you to stand until victory comes.',
    titleFr: 'Le signal de la victoire',
    bodyFr:
        'Sous pression ? Le cantique 29 — « Le signal de la victoire » — t’appelle à tenir jusqu’au triomphe.',
  ),
  PraiseMessage(
    titleEn: 'Onward, Christian',
    bodyEn:
        'Facing a battle of the heart? Hymn 56 — “Onward, Christian Soldiers” — stirs holy courage.',
    titleFr: 'En avant, chrétien',
    bodyFr:
        'Un combat intérieur ? Le cantique 56 — « La lutte suprême » — ranime un courage saint.',
  ),
  PraiseMessage(
    titleEn: 'The Lord’s our Rock',
    bodyEn:
        'When everything shakes, sing hymn 64 — “The Lord’s Our Rock”. He does not move.',
    titleFr: 'Divin Rocher',
    bodyFr:
        'Quand tout tremble, chante le cantique 64 — « Divin Rocher ». Lui ne bouge pas.',
  ),
  PraiseMessage(
    titleEn: 'Who can conquer?',
    bodyEn:
        'Discouraged in the fight? Hymn 30 — “Who Can Conquer” — lifts your eyes to the Overcomer.',
    titleFr: 'Qui me relève ?',
    bodyFr:
        'Découragé dans le combat ? Le cantique 30 — « Qui me relève » — élève tes yeux vers le Vainqueur.',
  ),

  // ── Peace / rest ────────────────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Longing for peace?',
    bodyEn:
        'Craving quiet? Hymn 102 — “Peace, Perfect Peace” — rests the soul in Christ’s calm.',
    titleFr: 'Assoiffé de paix ?',
    bodyFr:
        'Tu as soif de calme ? Le cantique 102 — « Paix ! Douce paix » — repose l’âme en Christ.',
  ),
  PraiseMessage(
    titleEn: 'Abide with me',
    bodyEn:
        'At dusk or in loneliness, hymn 35 — “Abide with Me” — asks Him to stay close.',
    titleFr: 'Reste avec nous',
    bodyFr:
        'Au soir ou dans la solitude, le cantique 35 — « Reste avec nous » — Lui demande de rester proche.',
  ),
  PraiseMessage(
    titleEn: 'Like a river glorious',
    bodyEn:
        'Need deep calm? Hymn 38 — “Like a River Glorious” — speaks of perfect peace that stills the storm.',
    titleFr: 'Comme un fleuve immense',
    bodyFr:
        'Besoin d’un calme profond ? Le cantique 38 — « Comme un fleuve immense » — parle d’une paix qui apaise la tempête.',
  ),
  PraiseMessage(
    titleEn: 'My refuge',
    bodyEn:
        'Hide in Him with hymn 110 — “My God in Whom I Trust”. He is a safe shelter.',
    titleFr: 'Il est mon refuge',
    bodyFr:
        'Abrite-toi en Lui avec le cantique 110 — « Il est mon refuge ». Il est un abri sûr.',
  ),

  // ── Seeking / hunger for God ────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Hungry for God?',
    bodyEn:
        'Thirsty for His presence? Sing hymn 45 — “I Need Thee Every Hour”. He draws near the seeking heart.',
    titleFr: 'Soif de Dieu ?',
    bodyFr:
        'Assoiffé de Sa présence ? Chante le cantique 45 — « J’ai soif de ta présence ». Il s’approche du cœur qui Le cherche.',
  ),
  PraiseMessage(
    titleEn: 'Nearer, my God',
    bodyEn:
        'Want to draw closer? Hymn 43 — “Nearer, My God, to Thee” — is a prayer of holy longing.',
    titleFr: 'Plus près de Toi',
    bodyFr:
        'Tu veux t’approcher ? Le cantique 43 — « Mon Dieu, plus près de Toi » — est une prière de sainte soif.',
  ),
  PraiseMessage(
    titleEn: 'Still nearer',
    bodyEn:
        'Keep pressing in: hymn 54 — “Nearer, Still Nearer” — asks Jesus to pull you deeper into love.',
    titleFr: 'Seigneur, attire-moi',
    bodyFr:
        'Continue d’avancer : le cantique 54 — « Seigneur, attire » — demande à Jésus de t’attirer plus près.',
  ),
  PraiseMessage(
    titleEn: 'His holy presence',
    bodyEn:
        'Seek His face with hymn 15 — “Lord Jesus, Your Holy Presence”. Worship makes room for Him.',
    titleFr: 'Ta sainte présence',
    bodyFr:
        'Cherche Sa face avec le cantique 15 — « Jésus, ta sainte présence ». L’adoration Lui fait de la place.',
  ),
  PraiseMessage(
    titleEn: 'Whom have I in heaven?',
    bodyEn:
        'Is God your first desire? Hymn 37 — “Whom Have I, Lord” — realigns the heart with Him alone.',
    titleFr: 'Quel autre au ciel ?',
    bodyFr:
        'Dieu est-il ton premier désir ? Le cantique 37 — « Quel autre au ciel ai-je que Toi » — recentre le cœur sur Lui seul.',
  ),

  // ── Surrender / consecration ────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Ready to surrender?',
    bodyEn:
        'Offer Him everything with hymn 16 — “Take My Life and Let It Be”. Consecration is joyful.',
    titleFr: 'Prêt à t’abandonner ?',
    bodyFr:
        'Offre-Lui tout avec le cantique 16 — « Prends ma vie ». La consécration est une joie.',
  ),
  PraiseMessage(
    titleEn: 'All to Jesus',
    bodyEn:
        'Holding something back? Hymn 21 — “All to Jesus I Surrender” — invites full trust.',
    titleFr: 'Entre Tes mains',
    bodyFr:
        'Tu retiens quelque chose ? Le cantique 21 — « Entre Tes mains » — invite à une confiance totale.',
  ),
  PraiseMessage(
    titleEn: 'Have Thine own way',
    bodyEn:
        'Let Him shape you: hymn 80 — “Have Thine Own Way, Lord” — is clay in the Potter’s hands.',
    titleFr: 'Jésus, doux Maître',
    bodyFr:
        'Laisse-Le te façonner : le cantique 80 — « Jésus, doux Maître » — c’est l’argile entre les mains du Potier.',
  ),
  PraiseMessage(
    titleEn: 'My life for His service',
    bodyEn:
        'Want to serve gladly? Hymn 20 — “My Spirit, Soul and Body” — gives all to His joyful service.',
    titleFr: 'Mon joyeux service',
    bodyFr:
        'Envie de servir avec joie ? Le cantique 20 — « C’est mon joyeux service » — Lui remet tout.',
  ),

  // ── Coming to Jesus / repentance ────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Come just as you are',
    bodyEn:
        'Feeling unworthy? Hymn 11 — “Just As I Am” — welcomes you without pretence.',
    titleFr: 'Tel que je suis',
    bodyFr:
        'Tu te sens indigne ? Le cantique 11 — « Tel que je suis » — t’accueille sans masque.',
  ),
  PraiseMessage(
    titleEn: 'Come to Jesus',
    bodyEn:
        'He still calls. Sing hymn 5 — “Come to Jesus” — and answer with an open heart.',
    titleFr: 'Viens à Jésus',
    bodyFr:
        'Il appelle encore. Chante le cantique 5 — « Viens à Jésus » — et réponds d’un cœur ouvert.',
  ),
  PraiseMessage(
    titleEn: 'Nothing but the blood',
    bodyEn:
        'Need cleansing hope? Hymn 9 — “Nothing but the Blood of Jesus” — points to the only fountain.',
    titleFr: 'Rien que le sang',
    bodyFr:
        'Besoin d’une espérance qui purifie ? Le cantique 9 — « Rien que le sang de Jésus » — montre la seule source.',
  ),
  PraiseMessage(
    titleEn: 'Power to break chains',
    bodyEn:
        'Want freedom from sin’s grip? Hymn 13 — “There Is Power” — declares victory in the blood.',
    titleFr: 'Veux-tu briser…',
    bodyFr:
        'Tu veux briser des chaînes ? Le cantique 13 — « Veux-tu briser » — proclame la victoire par le sang.',
  ),
  PraiseMessage(
    titleEn: 'Room for Jesus?',
    bodyEn:
        'Is there room in your heart? Hymn 76 — “Have You Any Room” — asks the most important question.',
    titleFr: 'Entends-tu ? Jésus t’appelle',
    bodyFr:
        'Y a-t-il de la place dans ton cœur ? Le cantique 76 — « Entends-tu ? Jésus t’appelle » — pose la question essentielle.',
  ),

  // ── Love / devotion ─────────────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'In love with Jesus?',
    bodyEn:
        'Tell Him with hymn 57 — “My Jesus, I Love Thee”. Simple love is precious worship.',
    titleFr: 'Amoureux de Jésus ?',
    bodyFr:
        'Dis-Lui avec le cantique 57 — « Mon Jésus, je t’aime ». Un amour simple est une adoration précieuse.',
  ),
  PraiseMessage(
    titleEn: 'A sweet name',
    bodyEn:
        'Treasure His name with hymn 69 — “There Is a Name I Love”. Jesus is sweeter than all.',
    titleFr: 'Un nom si doux',
    bodyFr:
        'Chéris Son nom avec le cantique 69 — « Un nom si doux ». Jésus est plus doux que tout.',
  ),
  PraiseMessage(
    titleEn: 'Precious Jesus',
    bodyEn:
        'Adore Him with hymn 17 — “Precious Jesus”. Love that says His name softly still reaches heaven.',
    titleFr: 'Précieux Jésus',
    bodyFr:
        'Adore-Le avec le cantique 17 — « Précieux Jésus, je t’aime ». L’amour murmuré atteint encore le ciel.',
  ),
  PraiseMessage(
    titleEn: 'King of my life',
    bodyEn:
        'Crown Him again: hymn 63 — “King of My Life” — places Jesus on the throne of the heart.',
    titleFr: 'Roi de ma vie',
    bodyFr:
        'Couronne-Le encore : le cantique 63 — « Roi de ma vie » — place Jésus sur le trône du cœur.',
  ),

  // ── Faithfulness / assurance ─────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Need assurance?',
    bodyEn:
        'Rest in hymn 12 — “Blessed Assurance”. Belonging to Jesus is a song of confident hope.',
    titleFr: 'Besoin d’assurance ?',
    bodyFr:
        'Repose-toi sur le cantique 12 — « Roc séculaire ». Appartenir à Jésus est un chant d’espérance confiante.',
  ),
  PraiseMessage(
    titleEn: 'I know Whom I believe',
    bodyEn:
        'Doubt whispering? Hymn 41a — “I Know Not Why” — answers with trust in the One who keeps you.',
    titleFr: 'Je ne sais pourquoi',
    bodyFr:
        'Le doute murmure ? Le cantique 41a — « Je ne sais pourquoi » — répond par la confiance en Celui qui te garde.',
  ),
  PraiseMessage(
    titleEn: 'Great faithfulness',
    bodyEn:
        'When plans fail, hymn 62 still stands: “Great Is Thy Faithfulness”. He never changes.',
    titleFr: 'Grande fidélité',
    bodyFr:
        'Quand les plans échouent, le cantique 62 demeure : « Dieu, ta fidélité ». Lui ne change jamais.',
  ),
  PraiseMessage(
    titleEn: 'Before the throne',
    bodyEn:
        'Feel accused or small? Hymn 111 — “Before the Throne of God” — shows your Advocate living for you.',
    titleFr: 'Au ciel devant le trône',
    bodyFr:
        'Tu te sens accusé ou petit ? Le cantique 111 — « Au ciel devant le trône » — montre ton Avocat vivant pour toi.',
  ),

  // ── Hope / heaven / future ──────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Homesick for heaven?',
    bodyEn:
        'Lift your eyes with hymn 49 — “When We All Get to Heaven”. Joy waits beyond this road.',
    titleFr: 'Nostalgie du ciel ?',
    bodyFr:
        'Lève les yeux avec le cantique 49 — « Bientôt Jésus ». Une joie t’attend au bout du chemin.',
  ),
  PraiseMessage(
    titleEn: 'No night there',
    bodyEn:
        'Tired of darkness? Hymn 46 — “No Night There” — paints the city where light never fades.',
    titleFr: 'Connais-tu cette cité',
    bodyFr:
        'Fatigué des ténèbres ? Le cantique 46 — « Connais-tu cette cité » — peint la ville où la lumière ne s’éteint pas.',
  ),
  PraiseMessage(
    titleEn: 'When the trumpet sounds',
    bodyEn:
        'Hope in His return with hymn 87 — “When the Trumpet”. The King is coming.',
    titleFr: 'Quand la trompette',
    bodyFr:
        'Espère Son retour avec le cantique 87 — « Quand la trompette ». Le Roi vient.',
  ),
  PraiseMessage(
    titleEn: 'He will make a way',
    bodyEn:
        'Stuck with no exit? Hymn 108 — “I Know the Lord Will Make a Way” — keeps faith moving forward.',
    titleFr: 'Je sais qu’un jour',
    bodyFr:
        'Bloqué sans issue ? Le cantique 108 — « Je sais qu’un jour » — garde la foi en marche.',
  ),
  PraiseMessage(
    titleEn: 'A bright land',
    bodyEn:
        'Dream of home with hymn 86a — “There’s a Land”. Glory waits for the pilgrims of God.',
    titleFr: 'Beau pays de lumière',
    bodyFr:
        'Rêve du foyer avec le cantique 86a — « Beau pays de lumière ». La gloire attend les pèlerins de Dieu.',
  ),

  // ── Comfort / Holy Spirit ───────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Need the Comforter?',
    bodyEn:
        'Lonely or empty? Hymn 60 — “The Comforter Has Come” — celebrates the Spirit who stays.',
    titleFr: 'Besoin du Consolateur ?',
    bodyFr:
        'Seul ou vide ? Le cantique 60 — « Le grand jour s’est levé » — célèbre l’Esprit qui demeure.',
  ),
  PraiseMessage(
    titleEn: 'Showers of blessing',
    bodyEn:
        'Dry season in the soul? Hymn 14 — “There Shall Be Showers” — asks for fresh rain from heaven.',
    titleFr: 'Fraîches rosées',
    bodyFr:
        'Saison sèche dans l’âme ? Le cantique 14 — « Fraîches rosées » — demande une pluie nouvelle du ciel.',
  ),
  PraiseMessage(
    titleEn: 'Revive us again',
    bodyEn:
        'Feeling spiritually sleepy? Hymn 85 — “Revive Thy Work, O Lord” — is a cry for awakening.',
    titleFr: 'Réveille-nous, Seigneur',
    bodyFr:
        'Endormi spirituellement ? Le cantique 85 — « Réveille-nous, Seigneur » — est un cri de réveil.',
  ),

  // ── Thanksgiving / blessing God ─────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Grateful this morning?',
    bodyEn:
        'Start with hymn 1 — “To God Be the Glory”. Praise fits a thankful mood perfectly.',
    titleFr: 'Reconnaissant ce matin ?',
    bodyFr:
        'Commence avec le cantique 1 — « À Dieu soit la gloire ». La louange va parfaitement à la gratitude.',
  ),
  PraiseMessage(
    titleEn: 'Bless the Lord',
    bodyEn:
        'Bless His name with hymn 88 — “Praise to the Lord”. A grateful tongue is a gift to God.',
    titleFr: 'Bénissons Dieu',
    bodyFr:
        'Bénis Son nom avec le cantique 88 — « Bénissons Dieu, notre Roi ». Une langue reconnaissante est un don pour Dieu.',
  ),
  PraiseMessage(
    titleEn: 'How great Thou art',
    bodyEn:
        'Awe-struck by creation or mercy? Hymn 23 — “O Lord, My God” — lifts wonder into worship.',
    titleFr: 'Dieu tout-puissant',
    bodyFr:
        'Émerveillé par la création ou la grâce ? Le cantique 23 — « Dieu tout-puissant » — transforme l’émerveillement en adoration.',
  ),
  PraiseMessage(
    titleEn: 'We will glorify',
    bodyEn:
        'Gather your voice with hymn 97 — “We Will Glorify”. Majesty belongs to Him alone.',
    titleFr: 'Nous Te glorifions',
    bodyFr:
        'Élève ta voix avec le cantique 97 — « Nous Te glorifions ». La majesté Lui appartient seul.',
  ),

  // ── Fellowship / love for others ────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Missing fellowship?',
    bodyEn:
        'Cherish the bond with hymn 103 — “Blest Be the Tie That Binds”. Love unites the family of God.',
    titleFr: 'Tu manques de communion ?',
    bodyFr:
        'Chéris le lien avec le cantique 103 — « Béni soit le lien ». L’amour unit la famille de Dieu.',
  ),
  PraiseMessage(
    titleEn: 'Sweet fellowship',
    bodyEn:
        'Delight in hymn 81 — “Oh, What Fellowship”. Walking with Jesus is shared joy.',
    titleFr: 'Quelle communion',
    bodyFr:
        'Réjouis-toi avec le cantique 81 — « Quelle communion ». Marcher avec Jésus est une joie partagée.',
  ),

  // ── Wonder / Saviour focus ──────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Wonder at the Saviour',
    bodyEn:
        'Marvel again with hymn 71 — “A Wonderful Saviour”. Jesus still hides the soul in the rock.',
    titleFr: 'Sauveur adorable',
    bodyFr:
        'Émerveille-toi encore avec le cantique 71 — « Sauveur adorable ». Jésus cache encore l’âme dans le rocher.',
  ),
  PraiseMessage(
    titleEn: 'What a wonderful Saviour',
    bodyEn:
        'Celebrate Him with hymn 92a — “What a Wonderful, Wonderful Saviour”. He is worthy of endless praise.',
    titleFr: 'Quel Sauveur merveilleux',
    bodyFr:
        'Célèbre-Le avec le cantique 92a — « Quel Sauveur merveilleux ». Il mérite une louange sans fin.',
  ),
  PraiseMessage(
    titleEn: 'The love of God',
    bodyEn:
        'Overwhelmed by grace? Hymn 89 — “The Love of God Is Greater” — stretches language toward infinity.',
    titleFr: 'L’amour de Dieu',
    bodyFr:
        'Submergé par la grâce ? Le cantique 89 — « L’amour de Dieu de loin » — pousse les mots vers l’infini.',
  ),
  PraiseMessage(
    titleEn: 'All hail the power',
    bodyEn:
        'Crown Him with hymn 104 — “All Hail the Power”. Every heart should bring its tribute.',
    titleFr: 'Ô nom divin',
    bodyFr:
        'Couronne-Le avec le cantique 104 — « Ô nom divin ». Chaque cœur devrait Lui apporter son hommage.',
  ),
  PraiseMessage(
    titleEn: 'Majesty',
    bodyEn:
        'Enter worship with hymn 109 — “Majesty”. Bow low and lift Jesus high.',
    titleFr: 'Majesté',
    bodyFr:
        'Entre dans l’adoration avec le cantique 109 — « Majesté ». Baisse-toi et élève Jésus.',
  ),

  // ── Mission / calling others ────────────────────────────────────────────
  PraiseMessage(
    titleEn: 'Heart for the lost?',
    bodyEn:
        'Compassion stirring? Hymn 18 — “Bring Them In” — calls you to gather souls with the Shepherd.',
    titleFr: 'Cœur pour les perdus ?',
    bodyFr:
        'La compassion t’anime ? Le cantique 18 — « Écoutez l’appel du Berger » — t’invite à rassembler les âmes.',
  ),
  PraiseMessage(
    titleEn: 'Whosoever will',
    bodyEn:
        'Share the open invitation: hymn 75 — “Whosoever Will”. The gospel is for everyone.',
    titleFr: 'Publiez bien haut',
    bodyFr:
        'Partage l’invitation ouverte : le cantique 75 — « Publiez bien haut ». L’Évangile est pour tous.',
  ),
  PraiseMessage(
    titleEn: 'Tell the old story',
    bodyEn:
        'Need fresh love for the gospel? Hymn 55 — “Tell Me the Old, Old Story” — never grows old.',
    titleFr: 'Redites-moi l’histoire',
    bodyFr:
        'Besoin d’un amour neuf pour l’Évangile ? Le cantique 55 — « Redites-moi l’histoire » — ne vieillit jamais.',
  ),

  // ── Mixed moods / daily encouragement with hymns ────────────────────────
  PraiseMessage(
    titleEn: 'From stress to song',
    bodyEn:
        'Stressed? Breathe, then open hymn 36 — “It Is Well”. Peace begins when the soul says yes to God.',
    titleFr: 'Du stress au chant',
    bodyFr:
        'Stressé ? Respire, puis ouvre le cantique 36 — « Quel repos céleste ». La paix commence quand l’âme dit oui à Dieu.',
  ),
  PraiseMessage(
    titleEn: 'If you feel forgotten',
    bodyEn:
        'God has not forgotten you. Sing hymn 39 — “Fear Not, I Am with Thee” — and walk on.',
    titleFr: 'Si tu te sens oublié',
    bodyFr:
        'Dieu ne t’a pas oublié. Chante le cantique 39 — « Ne crains rien, je t’aime » — et continue ta route.',
  ),
  PraiseMessage(
    titleEn: 'When joy feels far',
    bodyEn:
        'Even then, start with hymn 94 — “Count Your Blessings”. Gratitude often unlocks joy.',
    titleFr: 'Quand la joie semble loin',
    bodyFr:
        'Même alors, commence par le cantique 94 — « Compte les bienfaits ». La gratitude ouvre souvent la joie.',
  ),
  PraiseMessage(
    titleEn: 'Morning courage',
    bodyEn:
        'Begin bold: hymn 32 — “Stand Up for Jesus” — and face the day as a child of the King.',
    titleFr: 'Courage du matin',
    bodyFr:
        'Commence avec hardiesse : le cantique 32 — « Debout, sainte cohorte » — et affronte le jour en enfant du Roi.',
  ),
  PraiseMessage(
    titleEn: 'Evening nearness',
    bodyEn:
        'Before sleep, draw near with hymn 43 — “Nearer, My God, to Thee”. Rest in His presence.',
    titleFr: 'Proximité du soir',
    bodyFr:
        'Avant de dormir, approche-toi avec le cantique 43 — « Mon Dieu, plus près de Toi ». Repose-toi en Sa présence.',
  ),
  PraiseMessage(
    titleEn: 'If guilt is loud',
    bodyEn:
        'Come anyway. Hymn 11 — “Just As I Am” — is for hearts that have nothing to offer but need.',
    titleFr: 'Si la culpabilité crie',
    bodyFr:
        'Viens quand même. Le cantique 11 — « Tel que je suis » — est pour les cœurs qui n’ont que leur besoin à offrir.',
  ),
  PraiseMessage(
    titleEn: 'Celebrate the Name',
    bodyEn:
        'In every mood, His name is enough. Try hymn 2 — “The Name of Jesus” — and bless that Name.',
    titleFr: 'Célèbre le Nom',
    bodyFr:
        'En toute humeur, Son nom suffit. Essaie le cantique 2 — « Le nom de Jésus » — et bénis ce Nom.',
  ),
  PraiseMessage(
    titleEn: 'Victory mindset',
    bodyEn:
        'Walk as an overcomer with hymn 31 — “To Him Who Overcomes”. Your future is held by Christ.',
    titleFr: 'Esprit de victoire',
    bodyFr:
        'Marche en vainqueur avec le cantique 31 — « À celui qui sera vainqueur ». Ton avenir est tenu par Christ.',
  ),
  PraiseMessage(
    titleEn: 'Quiet trust',
    bodyEn:
        'No big words needed. Hymn 58 — “Simply Trusting” — is enough for a quiet, faithful day.',
    titleFr: 'Confiance tranquille',
    bodyFr:
        'Pas besoin de grands mots. Le cantique 58 — « À Jésus je m’abandonne » — suffit pour une journée fidèle et calme.',
  ),
  PraiseMessage(
    titleEn: 'Lift your eyes',
    bodyEn:
        'Feeling low? Hymn 79 — “My Faith Looks Up to Thee” — turns the gaze upward again.',
    titleFr: 'Lève les yeux',
    bodyFr:
        'Le moral bas ? Le cantique 79 — « Seigneur, à ton appel » — relève encore le regard.',
  ),
  PraiseMessage(
    titleEn: 'Mercy without end',
    bodyEn:
        'Amazed by grace? Sing hymn 59 — “What Unfathomable Mercy”. His kindness has no shoreline.',
    titleFr: 'Miséricorde insondable',
    bodyFr:
        'Émerveillé par la grâce ? Chante le cantique 59 — « Miséricorde insondable ». Sa bonté n’a pas de rivage.',
  ),
  PraiseMessage(
    titleEn: 'Walk joyfully',
    bodyEn:
        'Step out with hymn 107 — “Let Us Walk Joyfully”. The Christian road is tough, but not joyless.',
    titleFr: 'Marchons avec joie',
    bodyFr:
        'Avance avec le cantique 107 — « Marchons avec joie ». Le chemin chrétien est dur, mais pas sans joie.',
  ),
  PraiseMessage(
    titleEn: 'Father’s heart',
    bodyEn:
        'Need intimacy? Hymn 99 — “Abba Father” — brings you close to the Father’s love.',
    titleFr: 'Cœur de Père',
    bodyFr:
        'Besoin d’intimité ? Le cantique 99 — « Abba Père » — te rapproche de l’amour du Père.',
  ),
  PraiseMessage(
    titleEn: 'Glorify the Lord',
    bodyEn:
        'Let your soul rise with hymn 113 — “My Soul Glorifies the Lord”. Magnify Him above every mood.',
    titleFr: 'Mon âme exalte le Seigneur',
    bodyFr:
        'Que ton âme s’élève avec le cantique 113 — « Mon âme exalte le Seigneur ». Magnifie-Le au-dessus de toute humeur.',
  ),
  PraiseMessage(
    titleEn: 'Jesus at the door',
    bodyEn:
        'Is He knocking gently? Hymn 101 — “There’s a Stranger at the Door” — may be for this very moment.',
    titleFr: 'Jésus à la porte',
    bodyFr:
        'Frappe-t-Il doucement ? Le cantique 101 — « Jésus frappe à votre porte » — est peut-être pour cet instant précis.',
  ),
  PraiseMessage(
    titleEn: 'Pass me not',
    bodyEn:
        'Cry out with hymn 78 — “Pass Me Not”. The Saviour still stops for the one who calls.',
    titleFr: 'Ne me passe pas',
    bodyFr:
        'Crie avec le cantique 78 — « Sur la place du village ». Le Sauveur s’arrête encore pour celui qui appelle.',
  ),
  PraiseMessage(
    titleEn: 'O day of gladness',
    bodyEn:
        'If joy is rising, don’t wait — hymn 65 — “O Happy Day” — was written for moments like yours.',
    titleFr: 'Ô jour heureux',
    bodyFr:
        'Si la joie monte, n’attends pas — le cantique 65 — « Ô jour heureux » — a été écrit pour des moments comme le tien.',
  ),
  PraiseMessage(
    titleEn: 'Faithful through the night',
    bodyEn:
        'Sleepless or troubled? Whisper hymn 35 — “Abide with Me” — and trust the Watchman of Israel.',
    titleFr: 'Fidèle pendant la nuit',
    bodyFr:
        'Insomnie ou trouble ? Murmure le cantique 35 — « Reste avec nous » — et confie-toi au Gardien d’Israël.',
  ),
  PraiseMessage(
    titleEn: 'Your King forever',
    bodyEn:
        'Declare it with hymn 106 — “My King”. Jesus reigns over moods, days, and destinies.',
    titleFr: 'Mon Roi',
    bodyFr:
        'Déclare-le avec le cantique 106 — « Mon Roi ». Jésus règne sur les humeurs, les jours et les destins.',
  ),
  ...kPraiseMessagesExtra,
];
