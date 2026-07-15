import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  String get languageLabel => _locale.languageCode == 'sw' ? 'Kiswahili' : 'English';

  static const supportedLanguages = {
    'en': 'English',
    'sw': 'Kiswahili',
  };

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'welcome_title': 'Welcome to Agricultural Equipment Rental',
      'welcome_description': 'Are you a farmer looking to rent equipment or a company listing equipment?',
      'im_farmer': 'I\'m a Farmer',
      'im_company': 'I\'m a Company',
      'already_have_account': 'Already have an account',
      'select_language': 'Language',
      'contact_information': 'Contact Information',
      'company_contact': 'Company Contact',
      'owner_contact': 'Owner Contact',
      'call': 'Call',
      'whatsapp': 'WhatsApp',
      'email': 'Email',
      'rental_summary': 'Rental Summary',
      'equipment_location': 'Equipment Location',
      'open_equipment_in_google_maps': 'Open Equipment in Google Maps',
      'back_to_home': 'Back to Home',
      'no_location_data': 'No location data available yet',
      'failed_to_load_location': 'Failed to load location',
      'latest_gps_location': 'Latest GPS Location',
      'add_google_api_key': 'Add a Google Maps API key in lib/config/google_maps_config.dart to view the map preview.',
      'no_equipment_available_locations': 'No equipment available to display locations.',
      'no_equipment_added': 'No equipment added yet',
      'add_your_first_equipment': 'Add Your First Equipment',
      'language_selection_title': 'Select Language',
      'notifications': 'Push Notifications',
      'notifications_subtitle': 'Receive notifications about rentals and updates',
      'dark_mode': 'Dark Mode',
      'dark_mode_subtitle': 'Switch between light and dark themes',
      'privacy_policy': 'Privacy Policy',
      'terms_of_service': 'Terms of Service',
      'about': 'About',
      'version': 'Version 1.0.0',
    },
    'sw': {
      'welcome_title': 'Karibu kwa Kodi ya Vifaa vya Kilimo',
      'welcome_description': 'Je, wewe ni mkulima unayetaka kukodisha vifaa au kampuni inayoorodhesha vifaa?',
      'im_farmer': 'Mimi ni Mkulima',
      'im_company': 'Mimi ni Kampuni',
      'already_have_account': 'Tayari nina akaunti',
      'select_language': 'Lugha',
      'contact_information': 'Taarifa za Mawasiliano',
      'company_contact': 'Mawasiliano ya Kampuni',
      'owner_contact': 'Mawasiliano ya Mwenye',
      'call': 'Piga',
      'whatsapp': 'WhatsApp',
      'email': 'Barua pepe',
      'rental_summary': 'Muhtasari wa Kodi',
      'equipment_location': 'Eneo la Vifaa',
      'open_equipment_in_google_maps': 'Fungua Vifaa kwenye Google Maps',
      'back_to_home': 'Rudi Nyumbani',
      'no_location_data': 'Hakuna data ya eneo iliyopatikana bado',
      'failed_to_load_location': 'Imeshindwa kupakia eneo',
      'latest_gps_location': 'Eneo la GPS la Hivi Karibuni',
      'add_google_api_key': 'Ongeza Google Maps API key katika lib/config/google_maps_config.dart ili kuona ramani.',
      'no_equipment_available_locations': 'Hakuna vifaa vinavyopatikana kuonyesha maeneo.',
      'no_equipment_added': 'Hakuna vifaa vilivyoongezwa bado',
      'add_your_first_equipment': 'Ongeza Kifaa Chako cha Kwanza',
      'language_selection_title': 'Chagua Lugha',
      'notifications': 'Arifa za Push',
      'notifications_subtitle': 'Pokea arifa kuhusu kodi na masasisho',
      'dark_mode': 'Hali Nyeusi',
      'dark_mode_subtitle': 'Badilisha kati ya mwangaza na giza',
      'privacy_policy': 'Sera ya Faragha',
      'terms_of_service': 'Masharti ya Huduma',
      'about': 'Kuhusu',
      'version': 'Toleo 1.0.0',
    },
  };

  String text(String key) {
    return _localizedValues[_locale.languageCode]?[key] ?? _localizedValues['en']?[key] ?? key;
  }

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }
}
