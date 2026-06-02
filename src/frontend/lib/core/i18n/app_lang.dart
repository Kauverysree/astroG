import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/app_storage.dart';

/// Global UI language. Persisted; defaults to English.
class LangNotifier extends StateNotifier<String> {
  LangNotifier() : super('en') {
    AppStorage.getLanguage().then((v) => state = v == 'ta' ? 'ta' : 'en');
  }

  Future<void> set(String lang) async {
    state = lang;
    await AppStorage.setLanguage(lang);
  }

  Future<void> toggle() => set(state == 'ta' ? 'en' : 'ta');
}

final langProvider = StateNotifierProvider<LangNotifier, String>((ref) => LangNotifier());

/// Tiny string table. `L10n.of(lang).<key>` returns the localised text.
class L10n {
  const L10n._(this.en);
  final bool en;

  static L10n of(String lang) => L10n._(lang != 'ta');

  String pick(String e, String t) => en ? e : t;

  // App / sections
  String get appName       => 'ASTRO-G';
  String get dashboard     => pick('Home', 'முகப்பு');
  String get bookings      => pick('Bookings', 'பதிவுகள்');
  String get customers     => pick('Customers', 'வாடிக்கையாளர்கள்');
  String get payments      => pick('Payments', 'கட்டணங்கள்');
  String get insights      => pick('Insights', 'பகுப்பாய்வு');
  String get settings      => pick('Settings', 'அமைப்புகள்');

  // Greetings
  String get goodMorning   => pick('Good Morning', 'காலை வணக்கம்');
  String get goodAfternoon => pick('Good Afternoon', 'மதிய வணக்கம்');
  String get goodEvening   => pick('Good Evening', 'மாலை வணக்கம்');
  String get astrologer    => pick('Astrologer', 'ஜோதிடர்');

  // Panchang banner
  String get muhurtham     => pick('Muhurtham', 'முகூர்த்தம்');
  String get goodTime      => pick('Good time', 'நல்ல நேரம்');
  String get badTime       => pick('Rahu Kalam', 'ராகு காலம்');
  String get auspicious    => pick('Auspicious', 'சுபம்');

  // KPIs
  String get todaysBookings => pick("Today's Bookings", 'இன்றைய பதிவுகள்');
  String get todayRevenue   => pick('Today Revenue', 'இன்றைய வருவாய்');
  String get pendingDues    => pick('Pending Dues', 'நிலுவை');
  String get totalClients   => pick('Total Clients', 'மொத்த வாடிக்கையாளர்கள்');

  // Common
  String get newBooking    => pick('New Booking', 'புதிய பதிவு');
  String get services      => pick('Services', 'சேவைகள்');
  String get upcoming      => pick('Upcoming Appointments', 'வரவிருக்கும் சந்திப்புகள்');
  String get seeAll        => pick('See all', 'அனைத்தும்');
  String get noBookings    => pick('No bookings yet', 'இன்னும் பதிவுகள் இல்லை');
  String get noBookingsHint=> pick('Tap "New Booking" to add one', '"புதிய பதிவு" தட்டவும்');
  String get search        => pick('Search', 'தேடல்');
  String get addClient     => pick('Add Client', 'வாடிக்கையாளரைச் சேர்');
  String get logout        => pick('Log out', 'வெளியேறு');

  // New booking form
  String get customerName  => pick('Customer name', 'வாடிக்கையாளர் பெயர்');
  String get enterName     => pick('Enter customer name', 'பெயரை உள்ளிடவும்');
  String get mobile        => pick('Mobile number', 'மொபைல் எண்');
  String get enterMobile   => pick('Enter 10-digit mobile number', '10 இலக்க எண்');
  String get service       => pick('Service', 'சேவை');
  String get mode          => pick('Consultation mode', 'ஆலோசனை முறை');
  String get date          => pick('Date', 'தேதி');
  String get time          => pick('Time', 'நேரம்');
  String get fee           => pick('Consultation fee (₹)', 'கட்டணம் (₹)');
  String get enterFee      => pick('Enter amount', 'தொகையை உள்ளிடவும்');
  String get notes         => pick('Notes', 'குறிப்புகள்');
  String get notesHint     => pick('Birth details, questions, references…', 'பிறப்பு விவரங்கள்…');
  String get createBooking => pick('Create Booking', 'பதிவை உருவாக்கு');
  String get required_     => pick('Required', 'தேவை');
}
