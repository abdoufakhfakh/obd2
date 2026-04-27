// ─────────────────────────────────────────────────────────────────────────────
//  app_translations.dart
//  lib/utils/app_translations.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

final ValueNotifier<AppLanguage> appLanguageNotifier =
ValueNotifier(AppLanguage.arabic);

enum AppLanguage { arabic, french, english, spanish, german, italian }

class AppTranslations {
  static const Map<AppLanguage, Map<String, String>> _meta = {
    AppLanguage.arabic:  {'name': 'العربية',  'flag': '🇸🇦', 'dir': 'rtl'},
    AppLanguage.french:  {'name': 'Français', 'flag': '🇫🇷', 'dir': 'ltr'},
    AppLanguage.english: {'name': 'English',  'flag': '🇬🇧', 'dir': 'ltr'},
    AppLanguage.spanish: {'name': 'Español',  'flag': '🇪🇸', 'dir': 'ltr'},
    AppLanguage.german:  {'name': 'Deutsch',  'flag': '🇩🇪', 'dir': 'ltr'},
    AppLanguage.italian: {'name': 'Italiano', 'flag': '🇮🇹', 'dir': 'ltr'},
  };

  static String languageName(AppLanguage lang) => _meta[lang]!['name']!;
  static String languageFlag(AppLanguage lang) => _meta[lang]!['flag']!;
  static bool isRtl(AppLanguage lang) => _meta[lang]!['dir'] == 'rtl';
  static TextDirection textDirection([AppLanguage? lang]) {
    final l = lang ?? appLanguageNotifier.value;
    return isRtl(l) ? TextDirection.rtl : TextDirection.ltr;
  }
  static List<AppLanguage> get allLanguages => AppLanguage.values;

  static const Map<String, Map<AppLanguage, String>> _strings = {

    // ══ Navigation (5 pages) ═══════════════════════════════════════════════════
    'nav.home': {
      AppLanguage.arabic: 'الرئيسية',     AppLanguage.french: 'Accueil',
      AppLanguage.english: 'Home',         AppLanguage.spanish: 'Inicio',
      AppLanguage.german: 'Startseite',    AppLanguage.italian: 'Home',
    },
    'nav.messages': {
      AppLanguage.arabic: 'الرسائل',      AppLanguage.french: 'Messages',
      AppLanguage.english: 'Messages',     AppLanguage.spanish: 'Mensajes',
      AppLanguage.german: 'Nachrichten',   AppLanguage.italian: 'Messaggi',
    },
    'nav.engine': {
      AppLanguage.arabic: 'المحرك',       AppLanguage.french: 'Moteur',
      AppLanguage.english: 'Engine',       AppLanguage.spanish: 'Motor',
      AppLanguage.german: 'Motor',         AppLanguage.italian: 'Motore',
    },
    'nav.gps': {
      AppLanguage.arabic: 'GPS',           AppLanguage.french: 'GPS',
      AppLanguage.english: 'GPS',          AppLanguage.spanish: 'GPS',
      AppLanguage.german: 'GPS',           AppLanguage.italian: 'GPS',
    },
    'nav.profile': {
      AppLanguage.arabic: 'الملف',        AppLanguage.french: 'Profil',
      AppLanguage.english: 'Profile',      AppLanguage.spanish: 'Perfil',
      AppLanguage.german: 'Profil',        AppLanguage.italian: 'Profilo',
    },

    // ══ Voice assistant ════════════════════════════════════════════════════════
    'voice.off': {
      AppLanguage.arabic: 'المساعد مغلق',     AppLanguage.french: 'Assistant désactivé',
      AppLanguage.english: 'Assistant off',    AppLanguage.spanish: 'Asistente apagado',
      AppLanguage.german: 'Assistent aus',     AppLanguage.italian: 'Assistente spento',
    },
    'voice.listening': {
      AppLanguage.arabic: 'جاري الاستماع...',  AppLanguage.french: 'Écoute en cours...',
      AppLanguage.english: 'Listening...',      AppLanguage.spanish: 'Escuchando...',
      AppLanguage.german: 'Höre zu...',         AppLanguage.italian: 'In ascolto...',
    },
    'voice.speaking': {
      AppLanguage.arabic: 'جاري الرد...',      AppLanguage.french: 'Réponse en cours...',
      AppLanguage.english: 'Speaking...',       AppLanguage.spanish: 'Respondiendo...',
      AppLanguage.german: 'Antworte...',        AppLanguage.italian: 'Rispondo...',
    },
    'voice.activate': {
      AppLanguage.arabic: 'تفعيل',             AppLanguage.french: 'Activer',
      AppLanguage.english: 'Activate',          AppLanguage.spanish: 'Activar',
      AppLanguage.german: 'Aktivieren',         AppLanguage.italian: 'Attiva',
    },
    'voice.stop': {
      AppLanguage.arabic: 'إيقاف',             AppLanguage.french: 'Arrêter',
      AppLanguage.english: 'Stop',              AppLanguage.spanish: 'Detener',
      AppLanguage.german: 'Stopp',              AppLanguage.italian: 'Ferma',
    },

    // ══ Mission statuses ═══════════════════════════════════════════════════════
    'status.completed': {
      AppLanguage.arabic: 'مكتملة',            AppLanguage.french: 'Terminée',
      AppLanguage.english: 'Completed',         AppLanguage.spanish: 'Completada',
      AppLanguage.german: 'Abgeschlossen',      AppLanguage.italian: 'Completata',
    },
    'status.in_progress': {
      AppLanguage.arabic: 'جارية',             AppLanguage.french: 'En cours',
      AppLanguage.english: 'In Progress',       AppLanguage.spanish: 'En curso',
      AppLanguage.german: 'Läuft',              AppLanguage.italian: 'In corso',
    },
    'status.planned': {
      AppLanguage.arabic: 'قادمة',             AppLanguage.french: 'Planifiée',
      AppLanguage.english: 'Planned',           AppLanguage.spanish: 'Planificada',
      AppLanguage.german: 'Geplant',            AppLanguage.italian: 'Pianificata',
    },

    // ══ Home page ══════════════════════════════════════════════════════════════
    'home.emergency_calls': {
      AppLanguage.arabic: 'اتصالات الطوارئ',   AppLanguage.french: 'Appels d\'urgence',
      AppLanguage.english: 'Emergency Calls',   AppLanguage.spanish: 'Llamadas de emergencia',
      AppLanguage.german: 'Notrufe',            AppLanguage.italian: 'Chiamate di emergenza',
    },
    'home.tech_status': {
      AppLanguage.arabic: 'الحالة الفنية',     AppLanguage.french: 'État technique',
      AppLanguage.english: 'Technical Status',  AppLanguage.spanish: 'Estado técnico',
      AppLanguage.german: 'Technischer Status', AppLanguage.italian: 'Stato tecnico',
    },
    'home.missions': {
      AppLanguage.arabic: 'جدول المهام',       AppLanguage.french: 'Planning des missions',
      AppLanguage.english: 'Mission Schedule',  AppLanguage.spanish: 'Calendario de misiones',
      AppLanguage.german: 'Missionplan',        AppLanguage.italian: 'Pianificazione missioni',
    },
    'home.active_mission': {
      AppLanguage.arabic: 'المهمة الجارية',    AppLanguage.french: 'Mission en cours',
      AppLanguage.english: 'Active Mission',    AppLanguage.spanish: 'Misión activa',
      AppLanguage.german: 'Aktive Mission',     AppLanguage.italian: 'Missione attiva',
    },
    'home.eta': {
      AppLanguage.arabic: 'الوصول المتوقع: 16:45', AppLanguage.french: 'Arrivée prévue: 16:45',
      AppLanguage.english: 'Expected arrival: 16:45', AppLanguage.spanish: 'Llegada prevista: 16:45',
      AppLanguage.german: 'Ankunft: 16:45',    AppLanguage.italian: 'Arrivo previsto: 16:45',
    },
    'home.call': {
      AppLanguage.arabic: 'اتصل بـ',           AppLanguage.french: 'Appeler',
      AppLanguage.english: 'Call',              AppLanguage.spanish: 'Llamar a',
      AppLanguage.german: 'Anruf',              AppLanguage.italian: 'Chiama',
    },
    'home.fuel': {
      AppLanguage.arabic: 'الوقود',            AppLanguage.french: 'Carburant',
      AppLanguage.english: 'Fuel',              AppLanguage.spanish: 'Combustible',
      AppLanguage.german: 'Kraftstoff',         AppLanguage.italian: 'Carburante',
    },
    'home.battery': {
      AppLanguage.arabic: 'البطارية',          AppLanguage.french: 'Batterie',
      AppLanguage.english: 'Battery',           AppLanguage.spanish: 'Batería',
      AppLanguage.german: 'Batterie',           AppLanguage.italian: 'Batteria',
    },
    'home.distance': {
      AppLanguage.arabic: 'المسافة',           AppLanguage.french: 'Distance',
      AppLanguage.english: 'Distance',          AppLanguage.spanish: 'Distancia',
      AppLanguage.german: 'Entfernung',         AppLanguage.italian: 'Distanza',
    },
    'home.focus_mode': {
      AppLanguage.arabic: 'عرض المهام',        AppLanguage.french: 'Vue missions',
      AppLanguage.english: 'Mission view',      AppLanguage.spanish: 'Vista misiones',
      AppLanguage.german: 'Missionsansicht',    AppLanguage.italian: 'Vista missioni',
    },
    'home.normal_mode': {
      AppLanguage.arabic: 'وضع عادي',          AppLanguage.french: 'Vue normale',
      AppLanguage.english: 'Normal view',       AppLanguage.spanish: 'Vista normal',
      AppLanguage.german: 'Normalansicht',      AppLanguage.italian: 'Vista normale',
    },
    'home.all_missions': {
      AppLanguage.arabic: 'جدول كامل المهام',  AppLanguage.french: 'Toutes les missions',
      AppLanguage.english: 'All missions',      AppLanguage.spanish: 'Todas las misiones',
      AppLanguage.german: 'Alle Missionen',     AppLanguage.italian: 'Tutte le missioni',
    },
    'home.tap_navigate': {
      AppLanguage.arabic: '🧭 انقر للملاحة',   AppLanguage.french: '🧭 Appuyez pour naviguer',
      AppLanguage.english: '🧭 Tap to navigate', AppLanguage.spanish: '🧭 Toca para navegar',
      AppLanguage.german: '🧭 Tippen zum Navigieren', AppLanguage.italian: '🧭 Tocca per navigare',
    },
    'home.truck_name': {
      AppLanguage.arabic: 'شاحنة فولفو FH',
      AppLanguage.french: 'Camion Volvo FH',
      AppLanguage.english: 'Volvo FH Truck',
      AppLanguage.spanish: 'Camión Volvo FH',
      AppLanguage.german: 'Volvo FH LKW',
      AppLanguage.italian: 'Camion Volvo FH',
    },
    'home.driver_name': {
      AppLanguage.arabic: 'السائق: أحمد بن سالم',
      AppLanguage.french: 'Chauffeur: Ahmed Ben Salem',
      AppLanguage.english: 'Driver: Ahmed Ben Salem',
      AppLanguage.spanish: 'Conductor: Ahmed Ben Salem',
      AppLanguage.german: 'Fahrer: Ahmed Ben Salem',
      AppLanguage.italian: 'Autista: Ahmed Ben Salem',
    },
    'home.contact.manager': {
      AppLanguage.arabic: 'مدير',
      AppLanguage.french: 'Manager',
      AppLanguage.english: 'Manager',
      AppLanguage.spanish: 'Gerente',
      AppLanguage.german: 'Manager',
      AppLanguage.italian: 'Manager',
    },
    'home.contact.client': {
      AppLanguage.arabic: 'عميل',
      AppLanguage.french: 'Client',
      AppLanguage.english: 'Client',
      AppLanguage.spanish: 'Cliente',
      AppLanguage.german: 'Kunde',
      AppLanguage.italian: 'Cliente',
    },
    'home.contact.optima': {
      AppLanguage.arabic: 'أوبتيما',
      AppLanguage.french: 'Optima',
      AppLanguage.english: 'Optima',
      AppLanguage.spanish: 'Optima',
      AppLanguage.german: 'Optima',
      AppLanguage.italian: 'Optima',
    },

    // ══ Profile — general ══════════════════════════════════════════════════════
    'profile.km_month': {
      AppLanguage.arabic: 'الكيلومترات هذا الشهر', AppLanguage.french: 'KILOMÈTRES CE MOIS',
      AppLanguage.english: 'KM THIS MONTH',    AppLanguage.spanish: 'KM ESTE MES',
      AppLanguage.german: 'KM DIESEN MONAT',   AppLanguage.italian: 'KM QUESTO MESE',
    },
    'profile.drive_time': {
      AppLanguage.arabic: 'وقت القيادة',       AppLanguage.french: 'TEMPS DE CONDUITE',
      AppLanguage.english: 'DRIVING TIME',      AppLanguage.spanish: 'TIEMPO DE CONDUCCIÓN',
      AppLanguage.german: 'FAHRZEIT',           AppLanguage.italian: 'TEMPO DI GUIDA',
    },
    'profile.eco_score': {
      AppLanguage.arabic: 'نقاط القيادة الاقتصادية', AppLanguage.french: 'SCORE ÉCO-CONDUITE',
      AppLanguage.english: 'ECO-DRIVING SCORE', AppLanguage.spanish: 'PUNTUACIÓN ECO',
      AppLanguage.german: 'ÖKO-FAHRSCORE',      AppLanguage.italian: 'PUNTEGGIO ECO',
    },
    'profile.history': {
      AppLanguage.arabic: 'سجل المهام',        AppLanguage.french: 'HISTORIQUE DES TRAJETS',
      AppLanguage.english: 'TRIP HISTORY',      AppLanguage.spanish: 'HISTORIAL DE VIAJES',
      AppLanguage.german: 'FAHRTVERLAUF',       AppLanguage.italian: 'STORICO VIAGGI',
    },
    'profile.documents': {
      AppLanguage.arabic: 'وثائق السيارة',     AppLanguage.french: 'DOCUMENTS DE BORD',
      AppLanguage.english: 'VEHICLE DOCUMENTS', AppLanguage.spanish: 'DOCUMENTOS DEL VEHÍCULO',
      AppLanguage.german: 'FAHRZEUGDOKUMENTE',  AppLanguage.italian: 'DOCUMENTI VEICOLO',
    },
    'profile.assistant_settings': {
      AppLanguage.arabic: 'إعدادات المساعد',   AppLanguage.french: 'RÉGLAGES ASSISTANT',
      AppLanguage.english: 'ASSISTANT SETTINGS', AppLanguage.spanish: 'AJUSTES ASISTENTE',
      AppLanguage.german: 'ASSISTENTEN-EINSTELLUNGEN', AppLanguage.italian: 'IMPOSTAZIONI ASSISTENTE',
    },
    'profile.language': {
      AppLanguage.arabic: 'لغة التطبيق',       AppLanguage.french: 'LANGUE DE L\'APPLICATION',
      AppLanguage.english: 'APP LANGUAGE',      AppLanguage.spanish: 'IDIOMA DE LA APLICACIÓN',
      AppLanguage.german: 'APP-SPRACHE',        AppLanguage.italian: 'LINGUA DELL\'APP',
    },
    'profile.logout': {
      AppLanguage.arabic: 'إنهاء الجلسة',      AppLanguage.french: 'TERMINER LA SESSION',
      AppLanguage.english: 'END SESSION',       AppLanguage.spanish: 'CERRAR SESIÓN',
      AppLanguage.german: 'SITZUNG BEENDEN',    AppLanguage.italian: 'FINE SESSIONE',
    },
    'profile.history_title': {
      AppLanguage.arabic: 'السجل',             AppLanguage.french: 'HISTORIQUE',
      AppLanguage.english: 'HISTORY',           AppLanguage.spanish: 'HISTORIAL',
      AppLanguage.german: 'VERLAUF',            AppLanguage.italian: 'STORICO',
    },
    'profile.completed_trips': {
      AppLanguage.arabic: 'الرحلات المكتملة',  AppLanguage.french: 'TRAJETS TERMINÉS',
      AppLanguage.english: 'COMPLETED TRIPS',   AppLanguage.spanish: 'VIAJES COMPLETADOS',
      AppLanguage.german: 'ABGESCHLOSSENE FAHRTEN', AppLanguage.italian: 'VIAGGI COMPLETATI',
    },
    'profile.select_language': {
      AppLanguage.arabic: 'اختر لغة التطبيق',  AppLanguage.french: 'Choisir la langue',
      AppLanguage.english: 'Choose app language', AppLanguage.spanish: 'Elegir idioma',
      AppLanguage.german: 'Sprache wählen',     AppLanguage.italian: 'Scegli lingua',
    },
    'profile.driver': {
      AppLanguage.arabic: 'سائق',              AppLanguage.french: 'Conducteur',
      AppLanguage.english: 'Driver',            AppLanguage.spanish: 'Conductor',
      AppLanguage.german: 'Fahrer',             AppLanguage.italian: 'Autista',
    },

    // ══ Profile — Documents view ═══════════════════════════════════════════════
    'docs.title': {
      AppLanguage.arabic: 'الملف الشخصي',      AppLanguage.french: 'Profil',
      AppLanguage.english: 'Profile',           AppLanguage.spanish: 'Perfil',
      AppLanguage.german: 'Profil',             AppLanguage.italian: 'Profilo',
    },
    'docs.subtitle': {
      AppLanguage.arabic: 'وثائق السائق',      AppLanguage.french: 'DOCUMENTS CONDUCTEUR',
      AppLanguage.english: 'DRIVER DOCUMENTS',  AppLanguage.spanish: 'DOCUMENTOS DEL CONDUCTOR',
      AppLanguage.german: 'FAHRERDOKUMENTE',    AppLanguage.italian: 'DOCUMENTI AUTISTA',
    },
    'docs.completion': {
      AppLanguage.arabic: 'اكتمال الملف',      AppLanguage.french: 'Complétion du dossier',
      AppLanguage.english: 'File completion',   AppLanguage.spanish: 'Finalización del expediente',
      AppLanguage.german: 'Datei-Vollständigkeit', AppLanguage.italian: 'Completamento file',
    },
    'docs.all_complete': {
      AppLanguage.arabic: '✅ جميع الوثائق مكتملة!', AppLanguage.french: '✅ Tous les documents sont complets!',
      AppLanguage.english: '✅ All documents complete!', AppLanguage.spanish: '✅ ¡Todos los documentos completos!',
      AppLanguage.german: '✅ Alle Dokumente vollständig!', AppLanguage.italian: '✅ Tutti i documenti completi!',
    },
    'docs.add_remaining': {
      AppLanguage.arabic: 'أضف',               AppLanguage.french: 'Ajoutez',
      AppLanguage.english: 'Add',               AppLanguage.spanish: 'Añade',
      AppLanguage.german: 'Füge',               AppLanguage.italian: 'Aggiungi',
    },
    'docs.add_remaining_suffix': {
      AppLanguage.arabic: 'وثيقة',             AppLanguage.french: 'document(s)',
      AppLanguage.english: 'document(s)',       AppLanguage.spanish: 'documento(s)',
      AppLanguage.german: 'Dokument(e)',        AppLanguage.italian: 'documento/i',
    },
    'docs.identity_section': {
      AppLanguage.arabic: 'وثائق الهوية والقيادة', AppLanguage.french: 'IDENTITÉ & CONDUITE',
      AppLanguage.english: 'IDENTITY & DRIVING DOCS', AppLanguage.spanish: 'IDENTIDAD Y DOCUMENTOS DE CONDUCCIÓN',
      AppLanguage.german: 'IDENTITÄT & FAHRERDOKUMENTE', AppLanguage.italian: 'IDENTITÀ E DOCUMENTI DI GUIDA',
    },
    'docs.uploading': {
      AppLanguage.arabic: 'جارٍ الرفع إلى Cloudinary...',
      AppLanguage.french: 'Téléversement vers Cloudinary...',
      AppLanguage.english: 'Uploading to Cloudinary...',
      AppLanguage.spanish: 'Subiendo a Cloudinary...',
      AppLanguage.german: 'Wird zu Cloudinary hochgeladen...',
      AppLanguage.italian: 'Caricamento su Cloudinary...',
    },
    'docs.preview': {
      AppLanguage.arabic: 'معاينة',            AppLanguage.french: 'Aperçu',
      AppLanguage.english: 'Preview',           AppLanguage.spanish: 'Vista previa',
      AppLanguage.german: 'Vorschau',           AppLanguage.italian: 'Anteprima',
    },
    'docs.update': {
      AppLanguage.arabic: 'تحديث',             AppLanguage.french: 'Mettre à jour',
      AppLanguage.english: 'Update',            AppLanguage.spanish: 'Actualizar',
      AppLanguage.german: 'Aktualisieren',      AppLanguage.italian: 'Aggiorna',
    },
    'docs.delete': {
      AppLanguage.arabic: 'حذف',               AppLanguage.french: 'Supprimer',
      AppLanguage.english: 'Delete',            AppLanguage.spanish: 'Eliminar',
      AppLanguage.german: 'Löschen',            AppLanguage.italian: 'Elimina',
    },
    'docs.add': {
      AppLanguage.arabic: 'إضافة',             AppLanguage.french: 'Ajouter',
      AppLanguage.english: 'Add',               AppLanguage.spanish: 'Agregar',
      AppLanguage.german: 'Hinzufügen',         AppLanguage.italian: 'Aggiungi',
    },
    'docs.delete_title': {
      AppLanguage.arabic: 'حذف الوثيقة',       AppLanguage.french: 'Supprimer le document',
      AppLanguage.english: 'Delete document',   AppLanguage.spanish: 'Eliminar documento',
      AppLanguage.german: 'Dokument löschen',   AppLanguage.italian: 'Elimina documento',
    },
    'docs.delete_confirm_prefix': {
      AppLanguage.arabic: 'هل تريد حذف',       AppLanguage.french: 'Voulez-vous supprimer',
      AppLanguage.english: 'Do you want to delete',   AppLanguage.spanish: '¿Desea eliminar',
      AppLanguage.german: 'Möchten Sie löschen',      AppLanguage.italian: 'Vuoi eliminare',
    },
    'docs.cancel': {
      AppLanguage.arabic: 'إلغاء',             AppLanguage.french: 'Annuler',
      AppLanguage.english: 'Cancel',            AppLanguage.spanish: 'Cancelar',
      AppLanguage.german: 'Abbrechen',          AppLanguage.italian: 'Annulla',
    },
    'docs.deleted': {
      AppLanguage.arabic: '🗑️ تم الحذف',       AppLanguage.french: '🗑️ Supprimé',
      AppLanguage.english: '🗑️ Deleted',        AppLanguage.spanish: '🗑️ Eliminado',
      AppLanguage.german: '🗑️ Gelöscht',        AppLanguage.italian: '🗑️ Eliminato',
    },
    'docs.upload_failed': {
      AppLanguage.arabic: '❌ فشل الرفع — تحقق من إعدادات Cloudinary',
      AppLanguage.french: '❌ Échec du téléversement — Vérifiez les paramètres Cloudinary',
      AppLanguage.english: '❌ Upload failed — Check Cloudinary settings',
      AppLanguage.spanish: '❌ Error al subir — Verifique la configuración de Cloudinary',
      AppLanguage.german: '❌ Upload fehlgeschlagen — Cloudinary-Einstellungen prüfen',
      AppLanguage.italian: '❌ Caricamento fallito — Controlla le impostazioni di Cloudinary',
    },
    'docs.error_prefix': {
      AppLanguage.arabic: '❌ خطأ:',            AppLanguage.french: '❌ Erreur:',
      AppLanguage.english: '❌ Error:',          AppLanguage.spanish: '❌ Error:',
      AppLanguage.german: '❌ Fehler:',          AppLanguage.italian: '❌ Errore:',
    },
    'docs.cloudinary_warning': {
      AppLanguage.arabic: 'أضف Cloud Name و Upload Preset من Cloudinary في profile_page.dart',
      AppLanguage.french: 'Ajoutez Cloud Name et Upload Preset de Cloudinary dans profile_page.dart',
      AppLanguage.english: 'Add Cloud Name and Upload Preset from Cloudinary in profile_page.dart',
      AppLanguage.spanish: 'Agregue Cloud Name y Upload Preset de Cloudinary en profile_page.dart',
      AppLanguage.german: 'Fügen Sie Cloud Name und Upload Preset von Cloudinary in profile_page.dart hinzu',
      AppLanguage.italian: 'Aggiungere Cloud Name e Upload Preset da Cloudinary in profile_page.dart',
    },
    'docs.choose_source': {
      AppLanguage.arabic: 'اختر مصدر الصورة',  AppLanguage.french: 'Choisir la source',
      AppLanguage.english: 'Choose image source', AppLanguage.spanish: 'Elegir fuente de imagen',
      AppLanguage.german: 'Bildquelle wählen',  AppLanguage.italian: 'Scegli sorgente immagine',
    },
    'docs.camera': {
      AppLanguage.arabic: 'الكاميرا',          AppLanguage.french: 'Caméra',
      AppLanguage.english: 'Camera',            AppLanguage.spanish: 'Cámara',
      AppLanguage.german: 'Kamera',             AppLanguage.italian: 'Fotocamera',
    },
    'docs.gallery': {
      AppLanguage.arabic: 'المعرض',            AppLanguage.french: 'Galerie',
      AppLanguage.english: 'Gallery',           AppLanguage.spanish: 'Galería',
      AppLanguage.german: 'Galerie',            AppLanguage.italian: 'Galleria',
    },

    // ══ Document items (names) ═════════════════════════════════════════════════
    'doc.permis': {
      AppLanguage.arabic: 'رخصة القيادة',      AppLanguage.french: 'Permis de conduire',
      AppLanguage.english: 'Driving licence',   AppLanguage.spanish: 'Permiso de conducir',
      AppLanguage.german: 'Führerschein',       AppLanguage.italian: 'Patente di guida',
    },
    'doc.cin': {
      AppLanguage.arabic: 'بطاقة الهوية الوطنية', AppLanguage.french: 'Carte d\'identité (CIN)',
      AppLanguage.english: 'National ID card',  AppLanguage.spanish: 'Cédula de identidad',
      AppLanguage.german: 'Personalausweis',    AppLanguage.italian: 'Carta d\'identità',
    },
    'doc.carte_grise': {
      AppLanguage.arabic: 'البطاقة الرمادية',  AppLanguage.french: 'Carte grise du véhicule',
      AppLanguage.english: 'Vehicle registration', AppLanguage.spanish: 'Tarjeta de circulación',
      AppLanguage.german: 'Fahrzeugschein',     AppLanguage.italian: 'Libretto di circolazione',
    },
    'doc.assurance': {
      AppLanguage.arabic: 'وثيقة التأمين',     AppLanguage.french: 'Attestation d\'assurance',
      AppLanguage.english: 'Insurance certificate', AppLanguage.spanish: 'Póliza de seguro',
      AppLanguage.german: 'Versicherungsnachweis', AppLanguage.italian: 'Attestato assicurativo',
    },
    'doc.visite_technique': {
      AppLanguage.arabic: 'الفحص التقني',      AppLanguage.french: 'Contrôle technique',
      AppLanguage.english: 'Technical inspection', AppLanguage.spanish: 'Inspección técnica',
      AppLanguage.german: 'Hauptuntersuchung', AppLanguage.italian: 'Revisione tecnica',
    },
    'doc.carte_conducteur': {
      AppLanguage.arabic: 'بطاقة السائق',      AppLanguage.french: 'Carte conducteur',
      AppLanguage.english: 'Driver card',       AppLanguage.spanish: 'Tarjeta de conductor',
      AppLanguage.german: 'Fahrerkarte',        AppLanguage.italian: 'Carta conducente',
    },

    // ══ Doc upload success ═════════════════════════════════════════════════════
    'docs.upload_success_prefix': {
      AppLanguage.arabic: '✅ تم رفع',          AppLanguage.french: '✅ Téléversé:',
      AppLanguage.english: '✅ Uploaded:',       AppLanguage.spanish: '✅ Subido:',
      AppLanguage.german: '✅ Hochgeladen:',     AppLanguage.italian: '✅ Caricato:',
    },

    // ══ Sensors page ═══════════════════════════════════════════════════════════
    'sensors.title': {
      AppLanguage.arabic: 'البيانات الفنية',   AppLanguage.french: 'Données techniques',
      AppLanguage.english: 'Technical Data',    AppLanguage.spanish: 'Datos técnicos',
      AppLanguage.german: 'Technische Daten',   AppLanguage.italian: 'Dati tecnici',
    },
    'sensors.tab.engine': {
      AppLanguage.arabic: 'المحرك',            AppLanguage.french: 'Moteur',
      AppLanguage.english: 'Engine',            AppLanguage.spanish: 'Motor',
      AppLanguage.german: 'Motor',              AppLanguage.italian: 'Motore',
    },
    'sensors.tab.fridge': {
      AppLanguage.arabic: 'الثلاجة',           AppLanguage.french: 'Réfrigérateur',
      AppLanguage.english: 'Fridge',            AppLanguage.spanish: 'Refrigerador',
      AppLanguage.german: 'Kühlraum',           AppLanguage.italian: 'Frigo',
    },
    'sensors.engine.temp': {
      AppLanguage.arabic: 'درجة الحرارة',      AppLanguage.french: 'Température',
      AppLanguage.english: 'Temperature',       AppLanguage.spanish: 'Temperatura',
      AppLanguage.german: 'Temperatur',         AppLanguage.italian: 'Temperatura',
    },
    'sensors.engine.oil': {
      AppLanguage.arabic: 'الزيت',             AppLanguage.french: 'Huile',
      AppLanguage.english: 'Oil',               AppLanguage.spanish: 'Aceite',
      AppLanguage.german: 'Öl',                 AppLanguage.italian: 'Olio',
    },
    'sensors.engine.speed': {
      AppLanguage.arabic: 'السرعة',            AppLanguage.french: 'Vitesse',
      AppLanguage.english: 'Speed',             AppLanguage.spanish: 'Velocidad',
      AppLanguage.german: 'Geschwindigkeit',    AppLanguage.italian: 'Velocità',
    },
    'sensors.fridge.temp': {
      AppLanguage.arabic: 'درجة الحرارة داخل الحجرة', AppLanguage.french: 'Temp. intérieure',
      AppLanguage.english: 'Chamber temperature', AppLanguage.spanish: 'Temp. interior',
      AppLanguage.german: 'Kammertemperatur',   AppLanguage.italian: 'Temp. interna',
    },
    'sensors.fridge.humidity': {
      AppLanguage.arabic: 'الرطوبة',           AppLanguage.french: 'Humidité',
      AppLanguage.english: 'Humidity',          AppLanguage.spanish: 'Humedad',
      AppLanguage.german: 'Luftfeuchtigkeit',   AppLanguage.italian: 'Umidità',
    },
    'sensors.unit.bar': {
      AppLanguage.arabic: 'بار', AppLanguage.french: 'bar',
      AppLanguage.english: 'bar', AppLanguage.spanish: 'bar',
      AppLanguage.german: 'bar',  AppLanguage.italian: 'bar',
    },
    'sensors.unit.kmh': {
      AppLanguage.arabic: 'كم/س', AppLanguage.french: 'km/h',
      AppLanguage.english: 'km/h', AppLanguage.spanish: 'km/h',
      AppLanguage.german: 'km/h',  AppLanguage.italian: 'km/h',
    },

    // ══ Conversations ══════════════════════════════════════════════════════════
    'conv.title': {
      AppLanguage.arabic: 'الراديو والرسائل',  AppLanguage.french: 'Radio & Messages',
      AppLanguage.english: 'Radio & Messages',  AppLanguage.spanish: 'Radio y mensajes',
      AppLanguage.german: 'Funk & Nachrichten', AppLanguage.italian: 'Radio e messaggi',
    },
    'conv.subtitle': {
      AppLanguage.arabic: 'تواصل الفريق',      AppLanguage.french: 'COMMUNICATIONS ÉQUIPE',
      AppLanguage.english: 'TEAM COMMUNICATIONS', AppLanguage.spanish: 'COMUNICACIONES EQUIPO',
      AppLanguage.german: 'TEAM-KOMMUNIKATION', AppLanguage.italian: 'COMUNICAZIONI TEAM',
    },
    'conv.last_message': {
      AppLanguage.arabic: 'آخر رسالة تم استلامها منذ 5 دقائق',
      AppLanguage.french: 'Dernier message reçu il y a 5 min',
      AppLanguage.english: 'Last message received 5 min ago',
      AppLanguage.spanish: 'Último mensaje recibido hace 5 min',
      AppLanguage.german: 'Letzte Nachricht vor 5 Min.',
      AppLanguage.italian: 'Ultimo messaggio 5 min fa',
    },

    // ══ Messages ═══════════════════════════════════════════════════════════════
    'msg.connected': {
      AppLanguage.arabic: 'راديو متصل',        AppLanguage.french: 'RADIO CONNECTÉE',
      AppLanguage.english: 'RADIO CONNECTED',   AppLanguage.spanish: 'RADIO CONECTADA',
      AppLanguage.german: 'FUNK VERBUNDEN',     AppLanguage.italian: 'RADIO CONNESSA',
    },
    'msg.empty': {
      AppLanguage.arabic: 'لا توجد رسائل',     AppLanguage.french: 'AUCUN MESSAGE',
      AppLanguage.english: 'NO MESSAGES',       AppLanguage.spanish: 'SIN MENSAJES',
      AppLanguage.german: 'KEINE NACHRICHTEN',  AppLanguage.italian: 'NESSUN MESSAGGIO',
    },
    'msg.hint': {
      AppLanguage.arabic: 'قل "شاحنة" للتحدث...',
      AppLanguage.french: 'Dites "CAMION" pour parler...',
      AppLanguage.english: 'Say "TRUCK" to speak...',
      AppLanguage.spanish: 'Di "CAMIÓN" para hablar...',
      AppLanguage.german: 'Sagen Sie "LKW" zum Sprechen...',
      AppLanguage.italian: 'Di\' "CAMION" per parlare...',
    },
    'msg.me': {
      AppLanguage.arabic: 'أنا', AppLanguage.french: 'MOI',
      AppLanguage.english: 'ME', AppLanguage.spanish: 'YO',
      AppLanguage.german: 'ICH', AppLanguage.italian: 'IO',
    },
    'msg.just_now': {
      AppLanguage.arabic: 'الآن',              AppLanguage.french: 'À l\'instant',
      AppLanguage.english: 'Just now',          AppLanguage.spanish: 'Ahora mismo',
      AppLanguage.german: 'Gerade eben',        AppLanguage.italian: 'Adesso',
    },

    // ══ AI Assistant ═══════════════════════════════════════════════════════════
    'ai.title': {
      AppLanguage.arabic: 'المساعد الذكي',     AppLanguage.french: 'Assistant IA',
      AppLanguage.english: 'AI Assistant',      AppLanguage.spanish: 'Asistente IA',
      AppLanguage.german: 'KI-Assistent',       AppLanguage.italian: 'Assistente IA',
    },
    'ai.subtitle.connected': {
      AppLanguage.arabic: 'متصل • Groq AI ⚡',  AppLanguage.french: 'Connecté • Groq AI ⚡',
      AppLanguage.english: 'Connected • Groq AI ⚡', AppLanguage.spanish: 'Conectado • Groq AI ⚡',
      AppLanguage.german: 'Verbunden • Groq AI ⚡', AppLanguage.italian: 'Connesso • Groq AI ⚡',
    },
    'ai.subtitle.listening': {
      AppLanguage.arabic: '🎤 يستمع...',        AppLanguage.french: '🎤 Écoute...',
      AppLanguage.english: '🎤 Listening...',    AppLanguage.spanish: '🎤 Escuchando...',
      AppLanguage.german: '🎤 Hört zu...',       AppLanguage.italian: '🎤 In ascolto...',
    },
    'ai.subtitle.typing': {
      AppLanguage.arabic: 'يكتب...',            AppLanguage.french: 'Écrit...',
      AppLanguage.english: 'Typing...',          AppLanguage.spanish: 'Escribiendo...',
      AppLanguage.german: 'Schreibt...',         AppLanguage.italian: 'Scrive...',
    },
    'ai.reset': {
      AppLanguage.arabic: 'إعادة المحادثة',     AppLanguage.french: 'Réinitialiser',
      AppLanguage.english: 'Reset chat',         AppLanguage.spanish: 'Reiniciar chat',
      AppLanguage.german: 'Chat zurücksetzen',   AppLanguage.italian: 'Reimposta chat',
    },
    'ai.welcome': {
      AppLanguage.arabic: 'مرحباً! أنا مساعدك الذكي 🚛\nيمكنك الكتابة أو الضغط على 🎤 للتحدث',
      AppLanguage.french: 'Bonjour! Je suis votre assistant IA 🚛\nÉcrivez ou appuyez sur 🎤 pour parler',
      AppLanguage.english: 'Hello! I\'m your AI assistant 🚛\nType or press 🎤 to speak',
      AppLanguage.spanish: '¡Hola! Soy tu asistente IA 🚛\nEscribe o presiona 🎤 para hablar',
      AppLanguage.german: 'Hallo! Ich bin Ihr KI-Assistent 🚛\nSchreiben oder 🎤 drücken zum Sprechen',
      AppLanguage.italian: 'Ciao! Sono il tuo assistente IA 🚛\nScrivi o premi 🎤 per parlare',
    },
    'ai.reset_msg': {
      AppLanguage.arabic: 'تمت إعادة المحادثة 🔄\nكيف يمكنني مساعدتك؟',
      AppLanguage.french: 'Conversation réinitialisée 🔄\nComment puis-je vous aider?',
      AppLanguage.english: 'Chat reset 🔄\nHow can I help you?',
      AppLanguage.spanish: 'Chat reiniciado 🔄\n¿Cómo puedo ayudarte?',
      AppLanguage.german: 'Chat zurückgesetzt 🔄\nWie kann ich Ihnen helfen?',
      AppLanguage.italian: 'Chat reimpostata 🔄\nCome posso aiutarti?',
    },
    'ai.error': {
      AppLanguage.arabic: 'خطأ في الاتصال. حاول مجدداً.',
      AppLanguage.french: 'Erreur de connexion. Réessayez.',
      AppLanguage.english: 'Connection error. Please try again.',
      AppLanguage.spanish: 'Error de conexión. Inténtalo de nuevo.',
      AppLanguage.german: 'Verbindungsfehler. Bitte erneut versuchen.',
      AppLanguage.italian: 'Errore di connessione. Riprova.',
    },
    'ai.voice.banner': {
      AppLanguage.arabic: '🎤 جاري الاستماع... تحدث الآن',
      AppLanguage.french: '🎤 Écoute en cours... Parlez maintenant',
      AppLanguage.english: '🎤 Listening... Speak now',
      AppLanguage.spanish: '🎤 Escuchando... Habla ahora',
      AppLanguage.german: '🎤 Hört zu... Sprechen Sie jetzt',
      AppLanguage.italian: '🎤 In ascolto... Parla ora',
    },
    'ai.voice.stop': {
      AppLanguage.arabic: 'إيقاف', AppLanguage.french: 'Arrêter',
      AppLanguage.english: 'Stop', AppLanguage.spanish: 'Detener',
      AppLanguage.german: 'Stopp', AppLanguage.italian: 'Ferma',
    },
    'ai.voice.unavailable': {
      AppLanguage.arabic: 'الميكروفون غير متاح على هذا الجهاز',
      AppLanguage.french: 'Microphone non disponible sur cet appareil',
      AppLanguage.english: 'Microphone not available on this device',
      AppLanguage.spanish: 'Micrófono no disponible en este dispositivo',
      AppLanguage.german: 'Mikrofon auf diesem Gerät nicht verfügbar',
      AppLanguage.italian: 'Microfono non disponibile su questo dispositivo',
    },
    'ai.input.hint': {
      AppLanguage.arabic: 'اكتب أو تحدث...',   AppLanguage.french: 'Écrivez ou parlez...',
      AppLanguage.english: 'Type or speak...',   AppLanguage.spanish: 'Escribe o habla...',
      AppLanguage.german: 'Schreiben oder sprechen...', AppLanguage.italian: 'Scrivi o parla...',
    },
    'ai.input.hint_listening': {
      AppLanguage.arabic: '🎤 جاري التعرف على صوتك...',
      AppLanguage.french: '🎤 Reconnaissance vocale...',
      AppLanguage.english: '🎤 Recognizing your voice...',
      AppLanguage.spanish: '🎤 Reconociendo tu voz...',
      AppLanguage.german: '🎤 Stimme wird erkannt...',
      AppLanguage.italian: '🎤 Riconoscimento vocale...',
    },
    'ai.voice.locale': {
      AppLanguage.arabic: 'ar-SA', AppLanguage.french: 'fr-FR',
      AppLanguage.english: 'en-US', AppLanguage.spanish: 'es-ES',
      AppLanguage.german: 'de-DE', AppLanguage.italian: 'it-IT',
    },

    // ══ GPS Page ═══════════════════════════════════════════════════════════════
    'gps.title': {
      AppLanguage.arabic: 'تتبع GPS',
      AppLanguage.french: 'Suivi GPS',
      AppLanguage.english: 'GPS Tracking',
      AppLanguage.spanish: 'Seguimiento GPS',
      AppLanguage.german: 'GPS Verfolgung',
      AppLanguage.italian: 'Tracciamento GPS',
    },
    'gps.start': {
      AppLanguage.arabic: 'بدء التتبع',
      AppLanguage.french: 'Démarrer',
      AppLanguage.english: 'Start Tracking',
      AppLanguage.spanish: 'Iniciar',
      AppLanguage.german: 'Start',
      AppLanguage.italian: 'Avvia',
    },
    'gps.stop': {
      AppLanguage.arabic: 'إيقاف',
      AppLanguage.french: 'Arrêter',
      AppLanguage.english: 'Stop',
      AppLanguage.spanish: 'Detener',
      AppLanguage.german: 'Stopp',
      AppLanguage.italian: 'Ferma',
    },
  };

  static String t(String key, [AppLanguage? lang]) {
    final l = lang ?? appLanguageNotifier.value;
    return _strings[key]?[l] ?? _strings[key]?[AppLanguage.english] ?? key;
  }
}