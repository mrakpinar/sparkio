import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('tr'),
    Locale('es'),
    Locale('de'),
  ];

  static const delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final value = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(value != null, 'AppLocalizations not found in context.');
    return value!;
  }

  String get _code {
    final code = locale.languageCode.toLowerCase();
    return supportedLocales.any((item) => item.languageCode == code)
        ? code
        : 'en';
  }

  String get friend {
    switch (_code) {
      case 'tr':
        return 'Arkadaş';
      case 'es':
        return 'Amigo';
      case 'de':
        return 'Freund';
      default:
        return 'Friend';
    }
  }

  String greetingForHour(int hour) {
    switch (_code) {
      case 'tr':
        if (hour < 12) return 'Günaydın';
        if (hour < 18) return 'Tünaydın';
        return 'İyi akşamlar';
      case 'es':
        if (hour < 12) return 'Buenos días';
        if (hour < 18) return 'Buenas tardes';
        return 'Buenas noches';
      case 'de':
        if (hour < 12) return 'Guten Morgen';
        if (hour < 18) return 'Guten Tag';
        return 'Guten Abend';
      default:
        if (hour < 12) return 'Good morning';
        if (hour < 18) return 'Good afternoon';
        return 'Good evening';
    }
  }

  String dailyEncouragement(DateTime date) {
    const messages = [
      'Small steps make a big difference.',
      'A little progress is still progress.',
      'Make room for a moment of calm.',
      'Go at your own pace today.',
      'One small action can brighten your day.',
      'You can begin again, one step at a time.',
      'Be kind to yourself as you grow.',
    ];
    final day = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(2026))
        .inDays;
    return tr(messages[day % messages.length]);
  }

  String get stats {
    switch (_code) {
      case 'tr':
        return 'İstatistikler';
      case 'es':
        return 'Estadísticas';
      case 'de':
        return 'Statistiken';
      default:
        return 'Stats';
    }
  }

  String get menu {
    switch (_code) {
      case 'tr':
        return 'Menü';
      case 'es':
        return 'Menú';
      case 'de':
        return 'Menü';
      default:
        return 'Menu';
    }
  }

  String get yourSpace {
    switch (_code) {
      case 'tr':
        return 'Senin alanın';
      case 'es':
        return 'Tu espacio';
      case 'de':
        return 'Dein Bereich';
      default:
        return 'Your space';
    }
  }

  String get thingsYouCanDo {
    switch (_code) {
      case 'tr':
        return 'Yapabileceklerin';
      case 'es':
        return 'Lo que puedes hacer';
      case 'de':
        return 'Was du tun kannst';
      default:
        return 'Things you can do';
    }
  }

  String get yourJourney {
    switch (_code) {
      case 'tr':
        return 'Yolculuğun';
      case 'es':
        return 'Tu camino';
      case 'de':
        return 'Deine Reise';
      default:
        return 'Your journey';
    }
  }

  String get needHelp {
    switch (_code) {
      case 'tr':
        return 'Yardım mı lazım?';
      case 'es':
        return '¿Necesitas ayuda?';
      case 'de':
        return 'Brauchst du Hilfe?';
      default:
        return 'Need help?';
    }
  }

  String get appLanguage {
    switch (_code) {
      case 'tr':
        return 'Uygulama dili';
      case 'es':
        return 'Idioma de la app';
      case 'de':
        return 'App-Sprache';
      default:
        return 'App language';
    }
  }

  String get chooseLanguage {
    switch (_code) {
      case 'tr':
        return 'Dil seç';
      case 'es':
        return 'Elige un idioma';
      case 'de':
        return 'Sprache wählen';
      default:
        return 'Choose language';
    }
  }

  String get chooseLanguageSubtitle {
    switch (_code) {
      case 'tr':
        return 'Sparkio anında bu dile geçecek.';
      case 'es':
        return 'Sparkio cambiará al instante.';
      case 'de':
        return 'Sparkio wechselt sofort zu dieser Sprache.';
      default:
        return 'Sparkio will switch to this language right away.';
    }
  }

  String get followSystem {
    switch (_code) {
      case 'tr':
        return 'Sistemi takip et';
      case 'es':
        return 'Seguir el sistema';
      case 'de':
        return 'Systemsprache';
      default:
        return 'Follow system';
    }
  }

  String languageDisplayName(String code) {
    switch (_code) {
      case 'tr':
        switch (code) {
          case 'tr':
            return 'Türkçe';
          case 'es':
            return 'İspanyolca';
          case 'de':
            return 'Almanca';
          default:
            return 'İngilizce';
        }
      case 'es':
        switch (code) {
          case 'tr':
            return 'Turco';
          case 'es':
            return 'Español';
          case 'de':
            return 'Alemán';
          default:
            return 'Inglés';
        }
      case 'de':
        switch (code) {
          case 'tr':
            return 'Türkisch';
          case 'es':
            return 'Spanisch';
          case 'de':
            return 'Deutsch';
          default:
            return 'Englisch';
        }
      default:
        switch (code) {
          case 'tr':
            return 'Turkish';
          case 'es':
            return 'Spanish';
          case 'de':
            return 'German';
          default:
            return 'English';
        }
    }
  }

  String get createMySpark {
    switch (_code) {
      case 'tr':
        return 'Spark oluştur';
      case 'es':
        return 'Crear mi spark';
      case 'de':
        return 'Meinen Spark erstellen';
      default:
        return 'Create my spark';
    }
  }

  String get addACustomHabit {
    switch (_code) {
      case 'tr':
        return 'Özel bir alışkanlık ekle';
      case 'es':
        return 'Añade un hábito personalizado';
      case 'de':
        return 'Füge eine eigene Gewohnheit hinzu';
      default:
        return 'Add a custom habit';
    }
  }

  String get refreshTasks {
    switch (_code) {
      case 'tr':
        return 'Görevleri yenile';
      case 'es':
        return 'Actualizar tareas';
      case 'de':
        return 'Aufgaben erneuern';
      default:
        return 'Refresh tasks';
    }
  }

  String get loadANewTaskSet {
    switch (_code) {
      case 'tr':
        return 'Yeni bir görev seti yükle';
      case 'es':
        return 'Cargar un nuevo grupo de tareas';
      case 'de':
        return 'Neues Aufgaben-Set laden';
      default:
        return 'Load a new task set';
    }
  }

  String get achievements {
    switch (_code) {
      case 'tr':
        return 'Başarılar';
      case 'es':
        return 'Logros';
      case 'de':
        return 'Erfolge';
      default:
        return 'Achievements';
    }
  }

  String unlockedCount(int earned, int total) {
    switch (_code) {
      case 'tr':
        return '$earned/$total açıldı';
      case 'es':
        return '$earned/$total desbloqueados';
      case 'de':
        return '$earned/$total freigeschaltet';
      default:
        return '$earned/$total unlocked';
    }
  }

  String get challenges {
    switch (_code) {
      case 'tr':
        return 'Meydan okumalar';
      case 'es':
        return 'Desafíos';
      case 'de':
        return 'Challenges';
      default:
        return 'Challenges';
    }
  }

  String get challengeSubtitle {
    switch (_code) {
      case 'tr':
        return 'Meydan okuma modunu başlat veya yönet';
      case 'es':
        return 'Inicia o gestiona el modo desafío';
      case 'de':
        return 'Challenge-Modus starten oder verwalten';
      default:
        return 'Start or manage challenge mode';
    }
  }

  String get premium {
    return 'Premium';
  }

  String get premiumSubtitle {
    switch (_code) {
      case 'tr':
        return 'Sınırsız spark için yükselt';
      case 'es':
        return 'Mejora para obtener sparks ilimitados';
      case 'de':
        return 'Upgrade für unbegrenzte Sparks';
      default:
        return 'Upgrade for unlimited sparks';
    }
  }

  String get weeklyPlan {
    switch (_code) {
      case 'tr':
        return 'Haftalık plan';
      case 'es':
        return 'Plan semanal';
      case 'de':
        return 'Wochenplan';
      default:
        return 'Weekly plan';
    }
  }

  String goalsCount(int done, int total) {
    switch (_code) {
      case 'tr':
        return '$done/$total hedef';
      case 'es':
        return '$done/$total metas';
      case 'de':
        return '$done/$total Ziele';
      default:
        return '$done/$total goals';
    }
  }

  String get setGoalsForThisWeek {
    switch (_code) {
      case 'tr':
        return 'Bu hafta için hedef belirle';
      case 'es':
        return 'Define objetivos para esta semana';
      case 'de':
        return 'Ziele für diese Woche festlegen';
      default:
        return 'Set goals for this week';
    }
  }

  String get noGoals {
    switch (_code) {
      case 'tr':
        return 'Hedef yok';
      case 'es':
        return 'Sin objetivos';
      case 'de':
        return 'Keine Ziele';
      default:
        return 'No goals';
    }
  }

  String get talkToUs {
    switch (_code) {
      case 'tr':
        return 'Bize yaz';
      case 'es':
        return 'Habla con nosotros';
      case 'de':
        return 'Schreib uns';
      default:
        return 'Talk to us';
    }
  }

  String get supportReplyTime {
    switch (_code) {
      case 'tr':
        return '<24 saat içinde döneriz';
      case 'es':
        return 'Respondemos en menos de 24 h';
      case 'de':
        return 'Antwort in unter 24 Std.';
      default:
        return 'We reply in <24h';
    }
  }

  String levelTitle(int level) {
    switch (_code) {
      case 'tr':
        if (level >= 20) return 'Akış Ustası';
        if (level >= 14) return 'Momentum Kurucu';
        if (level >= 9) return 'Tutarlılık Kurucu';
        if (level >= 5) return 'Alışkanlık Başlatıcı';
        return 'İlk Spark';
      case 'es':
        if (level >= 20) return 'Maestro del flujo';
        if (level >= 14) return 'Creador de impulso';
        if (level >= 9) return 'Constructor de constancia';
        if (level >= 5) return 'Iniciador de hábitos';
        return 'Primer spark';
      case 'de':
        if (level >= 20) return 'Flow-Meister';
        if (level >= 14) return 'Momentum-Macher';
        if (level >= 9) return 'Konstanz-Bauer';
        if (level >= 5) return 'Gewohnheitsstarter';
        return 'Erster Spark';
      default:
        if (level >= 20) return 'Flow Master';
        if (level >= 14) return 'Momentum Maker';
        if (level >= 9) return 'Consistency Builder';
        if (level >= 5) return 'Habit Starter';
        return 'First Spark';
    }
  }

  String get startYourStreakToday {
    switch (_code) {
      case 'tr':
        return 'Serini bugün başlat';
      case 'es':
        return 'Empieza tu racha hoy';
      case 'de':
        return 'Starte deine Serie heute';
      default:
        return 'Start your streak today';
    }
  }

  String dayStreak(int count) {
    switch (_code) {
      case 'tr':
        if (count == 0) return 'Henüz serin yok';
        return '$count günlük seri';
      case 'es':
        if (count == 0) return 'Aún no hay racha';
        return count == 1 ? 'racha de 1 día' : 'racha de $count días';
      case 'de':
        if (count == 0) return 'Noch keine Serie';
        return count == 1 ? '1 Tag in Folge' : '$count Tage in Folge';
      default:
        if (count == 0) return 'No streak yet';
        return count == 1 ? 'Streak: 1 day' : 'Streak: $count days';
    }
  }

  String currentStreak(int count) {
    switch (_code) {
      case 'tr':
        return 'Güncel serin: $count gün';
      case 'es':
        return 'Racha actual: $count ${count == 1 ? 'día' : 'días'}';
      case 'de':
        return 'Aktuelle Serie: $count ${count == 1 ? 'Tag' : 'Tage'}';
      default:
        return 'Current streak: $count ${count == 1 ? 'day' : 'days'}';
    }
  }

  String sparksLitCount(int count) {
    switch (_code) {
      case 'tr':
        return count == 1 ? '1 spark yakıldı' : '$count spark yakıldı';
      case 'es':
        return count == 1 ? '1 spark encendido' : '$count sparks encendidos';
      case 'de':
        return count == 1 ? '1 Spark entfacht' : '$count Sparks entfacht';
      default:
        return count == 1 ? '1 spark lit' : '$count sparks lit';
    }
  }

  String levelLabel(int level, String title) {
    switch (_code) {
      case 'tr':
        return 'Seviye $level - $title';
      case 'es':
        return 'Nivel $level - $title';
      case 'de':
        return 'Level $level - $title';
      default:
        return 'Level $level - $title';
    }
  }

  String unlocksAtLevel(int level) {
    switch (_code) {
      case 'tr':
        return 'Seviye $level açılır';
      case 'es':
        return 'Se desbloquea en nivel $level';
      case 'de':
        return 'Wird auf Level $level freigeschaltet';
      default:
        return 'Unlocks at Level $level';
    }
  }

  String get darkMode {
    switch (_code) {
      case 'tr':
        return 'Koyu mod';
      case 'es':
        return 'Modo oscuro';
      case 'de':
        return 'Dunkelmodus';
      default:
        return 'Dark Mode';
    }
  }

  String themeOnboardingNote(int level) {
    switch (_code) {
      case 'tr':
        return 'Açık tema varsayılandır. Koyu tema $level. seviyede açılır.';
      case 'es':
        return 'El tema claro es el predeterminado. El oscuro se desbloquea en el nivel $level.';
      case 'de':
        return 'Das helle Design ist voreingestellt. Das dunkle Design wird auf Level $level freigeschaltet.';
      default:
        return 'Light theme is the default. Dark theme unlocks at Level $level.';
    }
  }

  String darkThemeLocked(int level) {
    switch (_code) {
      case 'tr':
        return 'Kilitli · $level. seviyede açılır';
      case 'es':
        return 'Bloqueado · Se desbloquea en el nivel $level';
      case 'de':
        return 'Gesperrt · Ab Level $level verfügbar';
      default:
        return 'Locked · Unlocks at Level $level';
    }
  }

  String get darkThemeUnlockedMessage {
    switch (_code) {
      case 'tr':
        return 'Koyu tema açıldı! Menüden açık veya koyu temayı seçebilirsin.';
      case 'es':
        return '¡Tema oscuro desbloqueado! Elige el tema claro u oscuro en el menú.';
      case 'de':
        return 'Dunkles Design freigeschaltet! Wähle im Menü zwischen hellem und dunklem Design.';
      default:
        return 'Dark theme unlocked! Choose light or dark in the menu.';
    }
  }

  String get tapOrSwipeToggle {
    switch (_code) {
      case 'tr':
        return 'Değiştirmek için dokun veya yatay kaydır';
      case 'es':
        return 'Toca o desliza horizontalmente para cambiar';
      case 'de':
        return 'Tippe oder wische horizontal zum Wechseln';
      default:
        return 'Tap or swipe horizontally to toggle';
    }
  }

  String get referralRewards {
    switch (_code) {
      case 'tr':
        return 'Davet ödülleri';
      case 'es':
        return 'Recompensas por referidos';
      case 'de':
        return 'Empfehlungsbelohnungen';
      default:
        return 'Referral rewards';
    }
  }

  String get referralBenefit {
    switch (_code) {
      case 'tr':
        return '+1 spark slotu + 1 gün premium';
      case 'es':
        return '+1 espacio de spark + 1 día premium';
      case 'de':
        return '+1 Spark-Slot + 1 Tag Premium';
      default:
        return '+1 spark slot + 1 day premium';
    }
  }

  String get openProfileToCopyCode {
    switch (_code) {
      case 'tr':
        return 'Kodu kopyalamak veya daveti almak için Profili aç.';
      case 'es':
        return 'Abre el perfil para copiar el código o reclamar la invitación.';
      case 'de':
        return 'Öffne das Profil, um den Code zu kopieren oder die Einladung anzunehmen.';
      default:
        return 'Open Profile to copy code or claim invite.';
    }
  }

  String get open {
    switch (_code) {
      case 'tr':
        return 'Aç';
      case 'es':
        return 'Abrir';
      case 'de':
        return 'Öffnen';
      default:
        return 'Open';
    }
  }

  String get quickSettingsCaption {
    switch (_code) {
      case 'tr':
        return 'Hızlı ayarlar ve ilerleme kontrolleri.';
      case 'es':
        return 'Ajustes rápidos y controles de progreso.';
      case 'de':
        return 'Schnelle Einstellungen und Fortschrittskontrollen.';
      default:
        return 'Quick settings and progress controls.';
    }
  }

  String get homeHeroTitle {
    switch (_code) {
      case 'tr':
        return 'Buradasın. Momentumunu kur.';
      case 'es':
        return 'Ya estás aquí. Construye impulso.';
      case 'de':
        return 'Du bist da. Baue Momentum auf.';
      default:
        return 'You arrived. Build momentum.';
    }
  }

  String todaySparks(int done, int total) {
    switch (_code) {
      case 'tr':
        return 'Bugün: $done/$total spark';
      case 'es':
        return 'Hoy: $done/$total sparks';
      case 'de':
        return 'Heute: $done/$total Sparks';
      default:
        return 'Today: $done/$total sparks';
    }
  }

  String dayCount(int count) {
    switch (_code) {
      case 'tr':
        return 'Gün $count';
      case 'es':
        return 'Día $count';
      case 'de':
        return 'Tag $count';
      default:
        return 'Day $count';
    }
  }

  String get oneTinyStepIsEnough {
    switch (_code) {
      case 'tr':
        return 'Tek bir küçük adım yeterli.';
      case 'es':
        return 'Un pequeño paso es suficiente.';
      case 'de':
        return 'Ein kleiner Schritt reicht.';
      default:
        return 'One tiny step is enough.';
    }
  }

  String get weekly {
    switch (_code) {
      case 'tr':
        return 'Haftalık';
      case 'es':
        return 'Semanal';
      case 'de':
        return 'Woche';
      default:
        return 'Weekly';
    }
  }

  String get yourNextTinyStep {
    switch (_code) {
      case 'tr':
        return 'Sıradaki küçük adımın';
      case 'es':
        return 'Tu siguiente pequeño paso';
      case 'de':
        return 'Dein nächster kleiner Schritt';
      default:
        return 'Your next tiny step';
    }
  }

  String get nice {
    switch (_code) {
      case 'tr':
        return 'Harika.';
      case 'es':
        return 'Bien.';
      case 'de':
        return 'Gut.';
      default:
        return 'Nice.';
    }
  }

  String get youDidIt {
    switch (_code) {
      case 'tr':
        return 'Bunu yaptın.';
      case 'es':
        return 'Lo hiciste.';
      case 'de':
        return 'Du hast es geschafft.';
      default:
        return 'You did it.';
    }
  }

  String get takeOneEasyBreath {
    switch (_code) {
      case 'tr':
        return 'Bir rahat nefes al';
      case 'es':
        return 'Toma una respiración suave';
      case 'de':
        return 'Nimm einen ruhigen Atemzug';
      default:
        return 'Take one easy breath';
    }
  }

  String secondsLabel(int seconds) {
    switch (_code) {
      case 'tr':
        return '$seconds saniye';
      case 'es':
        return seconds == 1 ? '1 segundo' : '$seconds segundos';
      case 'de':
        return seconds == 1 ? '1 Sekunde' : '$seconds Sekunden';
      default:
        return seconds == 1 ? '1 second' : '$seconds seconds';
    }
  }

  String minutesLabel(int minutes) {
    switch (_code) {
      case 'tr':
        return '$minutes dakika';
      case 'es':
        return minutes == 1 ? '1 minuto' : '$minutes minutos';
      case 'de':
        return minutes == 1 ? '1 Minute' : '$minutes Minuten';
      default:
        return minutes == 1 ? '1 minute' : '$minutes minutes';
    }
  }

  String minuteShortLabel(int minutes) {
    switch (_code) {
      case 'tr':
        return '$minutes dk';
      case 'es':
        return '$minutes min';
      case 'de':
        return '$minutes Min';
      default:
        return '$minutes min';
    }
  }

  String approxNoPressure(String duration) {
    switch (_code) {
      case 'tr':
        return '~$duration - baskı yok';
      case 'es':
        return '~$duration - sin presión';
      case 'de':
        return '~$duration - ohne Druck';
      default:
        return '~$duration - no pressure';
    }
  }

  String timeLeft(String value) {
    switch (_code) {
      case 'tr':
        return '$value kaldı';
      case 'es':
        return '$value restantes';
      case 'de':
        return '$value übrig';
      default:
        return '$value left';
    }
  }

  String startSparkNumber(int number) {
    switch (_code) {
      case 'tr':
        return 'Spark #$number başlat';
      case 'es':
        return 'Iniciar spark #$number';
      case 'de':
        return 'Spark #$number starten';
      default:
        return 'Start spark #$number';
    }
  }

  String get beginNow {
    switch (_code) {
      case 'tr':
        return 'Şimdi başla';
      case 'es':
        return 'Empieza ahora';
      case 'de':
        return 'Jetzt beginnen';
      default:
        return 'Begin now';
    }
  }

  String get noPressureJustMomentum {
    switch (_code) {
      case 'tr':
        return 'Baskı yok.\nSadece momentum.';
      case 'es':
        return 'Sin presión.\nSolo impulso.';
      case 'de':
        return 'Kein Druck.\nNur Momentum.';
      default:
        return 'No pressure.\nJust momentum.';
    }
  }

  String get keepYourRhythm {
    switch (_code) {
      case 'tr':
        return 'Ritmini koru.';
      case 'es':
        return 'Mantén tu ritmo.';
      case 'de':
        return 'Halte deinen Rhythmus.';
      default:
        return 'Keep your rhythm.';
    }
  }

  String get paused {
    switch (_code) {
      case 'tr':
        return 'Duraklatıldı';
      case 'es':
        return 'En pausa';
      case 'de':
        return 'Pausiert';
      default:
        return 'Paused';
    }
  }

  String get niceYouShowedUp {
    switch (_code) {
      case 'tr':
        return 'Harika. Geldin.';
      case 'es':
        return 'Bien. Te presentaste.';
      case 'de':
        return 'Gut. Du warst da.';
      default:
        return 'Nice. You showed up.';
    }
  }

  String sparksToday(int done, int total) {
    switch (_code) {
      case 'tr':
        return '$done/$total spark bugün';
      case 'es':
        return '$done/$total sparks hoy';
      case 'de':
        return '$done/$total Sparks heute';
      default:
        return '$done/$total sparks today';
    }
  }

  String get oneSmallWinAdded {
    switch (_code) {
      case 'tr':
        return 'Bir küçük kazanım eklendi.';
      case 'es':
        return 'Se sumó una pequeña victoria.';
      case 'de':
        return 'Ein kleiner Erfolg wurde hinzugefügt.';
      default:
        return 'One small win added.';
    }
  }

  String weeklyConsistency(int done, int total) {
    switch (_code) {
      case 'tr':
        return 'Haftalık tutarlılık: $done/$total';
      case 'es':
        return 'Constancia semanal: $done/$total';
      case 'de':
        return 'Wöchentliche Konstanz: $done/$total';
      default:
        return 'Weekly consistency: $done/$total';
    }
  }

  String get iAmDoneForToday {
    switch (_code) {
      case 'tr':
        return 'Bugünlük bu kadar';
      case 'es':
        return 'He terminado por hoy';
      case 'de':
        return 'Für heute bin ich fertig';
      default:
        return "I'm done for today";
    }
  }

  String get youreInMotion {
    switch (_code) {
      case 'tr':
        return 'Harekettesin.';
      case 'es':
        return 'Ya estás en movimiento.';
      case 'de':
        return 'Du bist in Bewegung.';
      default:
        return "You're in motion.";
    }
  }

  String get todaysRhythm {
    switch (_code) {
      case 'tr':
        return 'Bugünün ritmi';
      case 'es':
        return 'Ritmo de hoy';
      case 'de':
        return 'Dein Rhythmus heute';
      default:
        return "Today's rhythm";
    }
  }

  String otherTasksTodayLabel(int count) {
    switch (_code) {
      case 'tr':
        return count == 0
            ? 'Bugün için başka görev yok'
            : 'Bugün için $count görev daha';
      case 'es':
        if (count == 0) return 'No hay más tareas para hoy';
        return count == 1
            ? '1 tarea más para hoy'
            : '$count tareas más para hoy';
      case 'de':
        if (count == 0) return 'Heute keine weiteren Aufgaben';
        return count == 1
            ? 'Heute noch 1 Aufgabe'
            : 'Heute noch $count Aufgaben';
      default:
        if (count == 0) return 'No other tasks today';
        return count == 1 ? '1 more task today' : '$count more tasks today';
    }
  }

  String get done {
    switch (_code) {
      case 'tr':
        return 'Bitti';
      case 'es':
        return 'Hecho';
      case 'de':
        return 'Erledigt';
      default:
        return 'Done';
    }
  }

  String get now {
    switch (_code) {
      case 'tr':
        return 'Şimdi';
      case 'es':
        return 'Ahora';
      case 'de':
        return 'Jetzt';
      default:
        return 'Now';
    }
  }

  String get later {
    switch (_code) {
      case 'tr':
        return 'Sonra';
      case 'es':
        return 'Después';
      case 'de':
        return 'Später';
      default:
        return 'Later';
    }
  }

  String get justGettingStarted {
    switch (_code) {
      case 'tr':
        return 'Yeni başlıyorsun.';
      case 'es':
        return 'Estás empezando.';
      case 'de':
        return 'Du fängst gerade erst an.';
      default:
        return "You're just getting started.";
    }
  }

  String stepCount(int count) {
    switch (_code) {
      case 'tr':
        return count == 1 ? '1 adım' : '$count adım';
      case 'es':
        return count == 1 ? '1 paso' : '$count pasos';
      case 'de':
        return count == 1 ? '1 Schritt' : '$count Schritte';
      default:
        return count == 1 ? '1 step' : '$count steps';
    }
  }

  String get nothingWaitingRightNow {
    switch (_code) {
      case 'tr':
        return 'Şu an bekleyen bir şey yok';
      case 'es':
        return 'No hay nada esperando ahora';
      case 'de':
        return 'Gerade wartet nichts auf dich';
      default:
        return 'Nothing waiting right now';
    }
  }

  String get optionalNoPressure {
    switch (_code) {
      case 'tr':
        return 'Opsiyonel\nBaskı yok.';
      case 'es':
        return 'Opcional\nSin presión.';
      case 'de':
        return 'Optional\nKein Druck.';
      default:
        return 'Optional\nNo pressure.';
    }
  }

  String tr(String key) => _lookup(_code, key);

  String trf(String key, Map<String, Object> values) {
    var text = _lookup(_code, key);
    values.forEach((placeholder, value) {
      text = text.replaceAll('{$placeholder}', '$value');
    });
    return text;
  }

  static String lookup(String languageCode, String key) {
    return _lookup(languageCode, key);
  }

  static String _lookup(String languageCode, String key) {
    final normalized = languageCode.toLowerCase();
    final variants = _textMap[key];
    if (variants == null) return key;
    return variants[normalized] ?? variants['en'] ?? key;
  }

  static const Map<String, Map<String, String>> _textMap = {
    'One tiny step is enough today.': {
      'tr': 'Bugün tek bir küçük adım yeter.',
      'es': 'Hoy basta con un pequeño paso.',
      'de': 'Heute reicht ein kleiner Schritt.',
      'en': 'One tiny step is enough today.',
    },
    'Your sparks are ready. One tiny step is enough to start.': {
      'tr': 'Sparkların hazır. Başlamak için küçük bir adım yeter.',
      'es': 'Tus sparks están listos. Un pequeño paso basta para empezar.',
      'de': 'Deine Sparks sind bereit. Ein kleiner Schritt reicht für den Anfang.',
      'en': 'Your sparks are ready. One tiny step is enough to start.',
    },
    'No reminder on days you have already finished.': {
      'tr': 'Günü tamamladıysan o gün hatırlatma gelmez.',
      'es': 'Si ya completaste el día, no recibirás recordatorio.',
      'de': 'Hast du den Tag schon geschafft, kommt keine Erinnerung.',
      'en': 'No reminder on days you have already finished.',
    },
    'Automatic': {
      'tr': 'Otomatik',
      'es': 'Automático',
      'de': 'Automatisch',
      'en': 'Automatic',
    },
    'Learns when you usually finish tasks. For now {time}.': {
      'tr': 'Görevlerini genelde ne zaman bitirdiğini öğrenir. Şimdilik {time}.',
      'es': 'Aprende cuándo sueles completar tus tareas. Por ahora, {time}.',
      'de': 'Lernt, wann du deine Aufgaben meist erledigst. Vorerst {time}.',
      'en': 'Learns when you usually finish tasks. For now {time}.',
    },
    'When you usually finish tasks: {time}': {
      'tr': 'Görevlerini genelde bitirdiğin saat: {time}',
      'es': 'Cuando sueles completar tus tareas: {time}',
      'de': 'Wenn du Aufgaben meist erledigst: {time}',
      'en': 'When you usually finish tasks: {time}',
    },
    'Choose a time': {
      'tr': 'Saat seç',
      'es': 'Elegir una hora',
      'de': 'Uhrzeit wählen',
      'en': 'Choose a time',
    },
    'Same time every day': {
      'tr': 'Her gün aynı saatte',
      'es': 'Todos los días a la misma hora',
      'de': 'Jeden Tag zur gleichen Zeit',
      'en': 'Same time every day',
    },
    'No daily reminder': {
      'tr': 'Günlük hatırlatma gelmez',
      'es': 'Sin recordatorio diario',
      'de': 'Keine tägliche Erinnerung',
      'en': 'No daily reminder',
    },
    'Daily reminder set for {time}.': {
      'tr': 'Günlük hatırlatma ayarlandı: {time}',
      'es': 'Recordatorio diario a las {time}.',
      'de': 'Tägliche Erinnerung um {time}.',
      'en': 'Daily reminder set for {time}.',
    },
    'You showed up on a hard day.': {
      'tr': 'Zor bir günde de geldin.',
      'es': 'Apareciste en un día difícil.',
      'de': 'Du warst an einem harten Tag da.',
      'en': 'You showed up on a hard day.',
    },
    'You had 1 hard day in the last {days} days, and you still showed up.': {
      'tr': 'Son {days} günde 1 zor gün yaşadın, o gün de geldin.',
      'es': 'En los últimos {days} días tuviste 1 día difícil y aun así apareciste.',
      'de': 'In den letzten {days} Tagen hattest du 1 harten Tag und warst trotzdem da.',
      'en': 'You had 1 hard day in the last {days} days, and you still showed up.',
    },
    'You had {total} hard days in the last {days} days, and you showed up on all of them.': {
      'tr': 'Son {days} günde {total} zor gün yaşadın, hepsinde yine geldin.',
      'es': 'En los últimos {days} días tuviste {total} días difíciles y apareciste en todos.',
      'de': 'In den letzten {days} Tagen hattest du {total} harte Tage und warst an allen da.',
      'en': 'You had {total} hard days in the last {days} days, and you showed up on all of them.',
    },
    'You had {total} hard days in the last {days} days, and you still showed up on {count}.': {
      'tr': 'Son {days} günde {total} zor gün yaşadın, {count} tanesinde yine geldin.',
      'es': 'En los últimos {days} días tuviste {total} días difíciles y aun así apareciste en {count}.',
      'de': 'In den letzten {days} Tagen hattest du {total} harte Tage und warst trotzdem an {count} davon da.',
      'en': 'You had {total} hard days in the last {days} days, and you still showed up on {count}.',
    },
    'You have energy today': {
      'tr': 'Bugün enerjin yerinde',
      'es': 'Hoy tienes energía',
      'de': 'Du hast heute Energie',
      'en': 'You have energy today',
    },
    'Want to add one more step? Your streak does not depend on it.': {
      'tr': 'Bir adım daha ekleyelim mi? Serini etkilemez.',
      'es': '¿Añadimos un paso más? No afecta a tu racha.',
      'de': 'Noch einen Schritt dazu? Deine Serie hängt nicht davon ab.',
      'en': 'Want to add one more step? Your streak does not depend on it.',
    },
    'I\'m good': {
      'tr': 'Böyle iyi',
      'es': 'Así está bien',
      'de': 'Passt so',
      'en': 'I\'m good',
    },
    'Add a step': {
      'tr': 'Bir adım ekle',
      'es': 'Añadir un paso',
      'de': 'Ja, gern',
      'en': 'Add a step',
    },
    'Added: {task}': {
      'tr': 'Eklendi: {task}',
      'es': 'Añadido: {task}',
      'de': 'Hinzugefügt: {task}',
      'en': 'Added: {task}',
    },
    'Let\'s keep today light': {
      'tr': 'Bugün hafif geçelim',
      'es': 'Hoy vamos con calma',
      'de': 'Heute lassen wir es ruhig angehen',
      'en': 'Let\'s keep today light',
    },
    'One task keeps your streak today. The rest is optional.': {
      'tr': 'Bugün 1 görev serini korur. Gerisi isteğe bağlı.',
      'es': 'Hoy 1 tarea mantiene tu racha. El resto es opcional.',
      'de': 'Heute hält 1 Aufgabe deine Serie. Der Rest ist freiwillig.',
      'en': 'One task keeps your streak today. The rest is optional.',
    },
    'One task is enough today. The rest is optional.': {
      'tr': 'Bugün 1 görev yeter. Gerisi isteğe bağlı.',
      'es': 'Hoy basta con 1 tarea. El resto es opcional.',
      'de': 'Heute reicht 1 Aufgabe. Der Rest ist freiwillig.',
      'en': 'One task is enough today. The rest is optional.',
    },
    'Keep my plan': {
      'tr': 'Planım kalsın',
      'es': 'Mantener mi plan',
      'de': 'Plan behalten',
      'en': 'Keep my plan',
    },
    'Make it light': {
      'tr': 'Hafiflet',
      'es': 'Día ligero',
      'de': 'Leichter Tag',
      'en': 'Make it light',
    },
    'Light day': {
      'tr': 'Hafif gün',
      'es': 'Día ligero',
      'de': 'Leichter Tag',
      'en': 'Light day',
    },
    'You showed up. That is enough for today.': {
      'tr': 'Bugün de geldin. Bu kadarı yeter.',
      'es': 'Hoy también apareciste. Es suficiente.',
      'de': 'Du warst heute da. Das reicht für heute.',
      'en': 'You showed up. That is enough for today.',
    },
    'Back to normal': {
      'tr': 'Normale dön',
      'es': 'Volver al plan normal',
      'de': 'Zurück zum normalen Plan',
      'en': 'Back to normal',
    },
    'Could not save your choice. Please try again.': {
      'tr': 'Seçimin kaydedilemedi. Lütfen tekrar dene.',
      'es': 'No se pudo guardar tu elección. Inténtalo de nuevo.',
      'de': 'Deine Auswahl konnte nicht gespeichert werden. Bitte versuche es erneut.',
      'en': 'Could not save your choice. Please try again.',
    },
    'Try: Read 5 pages': {
      'tr': 'Örneğin: 5 sayfa oku',
      'es': 'Prueba: leer 5 páginas',
      'de': 'Zum Beispiel: 5 Seiten lesen',
      'en': 'Try: Read 5 pages',
    },
    'Try: Drink 2 glasses of water': {
      'tr': 'Örneğin: 2 bardak su iç',
      'es': 'Prueba: beber 2 vasos de agua',
      'de': 'Zum Beispiel: 2 Gläser Wasser trinken',
      'en': 'Try: Drink 2 glasses of water',
    },
    'Try: Stretch for 3 min': {
      'tr': 'Örneğin: 3 dakika esne',
      'es': 'Prueba: estirar 3 min',
      'de': 'Zum Beispiel: 3 Min dehnen',
      'en': 'Try: Stretch for 3 min',
    },
    'Try: Write one small goal': {
      'tr': 'Örneğin: küçük bir hedef yaz',
      'es': 'Prueba: escribir una meta pequeña',
      'de': 'Zum Beispiel: ein kleines Ziel aufschreiben',
      'en': 'Try: Write one small goal',
    },
    'Try: Take a 10-minute walk': {
      'tr': 'Örneğin: 10 dakika yürü',
      'es': 'Prueba: caminar 10 minutos',
      'de': 'Zum Beispiel: 10 Minuten spazieren',
      'en': 'Try: Take a 10-minute walk',
    },
    'You completed {count} sparks today. Close the day.': {
      'tr': 'Bugün {count} spark tamamladın. Günü kapat.',
      'es': 'Hoy completaste {count} sparks. Cierra el día.',
      'de': 'Heute {count} Sparks geschafft. Schließe den Tag ab.',
      'en': 'You completed {count} sparks today. Close the day.',
    },
    'End of day': {
      'tr': 'Gün sonu',
      'es': 'Fin del día',
      'de': 'Tagesende',
      'en': 'End of day',
    },
    'Mini review': {
      'tr': 'Mini değerlendirme',
      'es': 'Mini repaso',
      'de': 'Kurzer Rückblick',
      'en': 'Mini review',
    },
    'Dismiss': {
      'tr': 'Kapat',
      'es': 'Descartar',
      'de': 'Schließen',
      'en': 'Dismiss',
    },
    'Hide': {
      'tr': 'Gizle',
      'es': 'Ocultar',
      'de': 'Ausblenden',
      'en': 'Hide',
    },
    'Yesterday slipped. No pressure.': {
      'tr': 'Dün kaçtı. Baskı yok.',
      'es': 'Ayer se te pasó. Sin presión.',
      'de': 'Gestern hat es nicht geklappt. Kein Druck.',
      'en': 'Yesterday slipped. No pressure.',
    },
    'You took a short break. No pressure.': {
      'tr': 'Kısa bir ara verdin. Baskı yok.',
      'es': 'Te tomaste una pausa. Sin presión.',
      'de': 'Du hast kurz pausiert. Kein Druck.',
      'en': 'You took a short break. No pressure.',
    },
    'Start this 2-minute comeback and continue gently.': {
      'tr': '2 dakikalık bu adımla dön, sakince devam et.',
      'es': 'Vuelve con estos 2 minutos y sigue con calma.',
      'de': 'Starte mit diesen 2 Minuten und mach ruhig weiter.',
      'en': 'Start this 2-minute comeback and continue gently.',
    },
    '2-minute comeback plan': {
      'tr': '2 dakikalık geri dönüş planı',
      'es': 'Plan de regreso de 2 minutos',
      'de': '2-Minuten-Comeback-Plan',
      'en': '2-minute comeback plan',
    },
    '2 min': {
      'tr': '2 dk',
      'es': '2 min',
      'de': '2 Min',
      'en': '2 min',
    },
    'Start 2-minute reset': {
      'tr': '2 dakikalık molayı başlat',
      'es': 'Empezar pausa de 2 minutos',
      'de': '2-Minuten-Reset starten',
      'en': 'Start 2-minute reset',
    },
    'This week: {count} sparks. Top category: {category}.': {
      'tr': 'Bu hafta: {count} spark. Öne çıkan kategori: {category}.',
      'es': 'Esta semana: {count} sparks. Categoría principal: {category}.',
      'de': 'Diese Woche: {count} Sparks. Top-Kategorie: {category}.',
      'en': 'This week: {count} sparks. Top category: {category}.',
    },
    'This week: {count} sparks': {
      'tr': 'Bu hafta: {count} spark',
      'es': 'Esta semana: {count} sparks',
      'de': 'Diese Woche: {count} Sparks',
      'en': 'This week: {count} sparks',
    },
    '20-second weekly review': {
      'tr': '20 saniyelik haftalık değerlendirme',
      'es': 'Repaso semanal de 20 segundos',
      'de': 'Wochenrückblick in 20 Sekunden',
      'en': '20-second weekly review',
    },
    'Top category: {category}': {
      'tr': 'Öne çıkan kategori: {category}',
      'es': 'Categoría principal: {category}',
      'de': 'Top-Kategorie: {category}',
      'en': 'Top category: {category}',
    },
    'Suggested target for next week: {count}': {
      'tr': 'Gelecek hafta için önerilen hedef: {count}',
      'es': 'Objetivo sugerido para la próxima semana: {count}',
      'de': 'Vorgeschlagenes Ziel für nächste Woche: {count}',
      'en': 'Suggested target for next week: {count}',
    },
    'Next week target: {count}': {
      'tr': 'Gelecek hafta hedefi: {count}',
      'es': 'Objetivo de la próxima semana: {count}',
      'de': 'Ziel für nächste Woche: {count}',
      'en': 'Next week target: {count}',
    },
    'SPARKIO WEEKLY REVIEW': {
      'tr': 'SPARKIO HAFTALIK DEĞERLENDİRME',
      'es': 'REPASO SEMANAL DE SPARKIO',
      'de': 'SPARKIO WOCHENRÜCKBLICK',
      'en': 'SPARKIO WEEKLY REVIEW',
    },
    'Preparing...': {
      'tr': 'Hazırlanıyor...',
      'es': 'Preparando...',
      'de': 'Wird vorbereitet...',
      'en': 'Preparing...',
    },
    'Share weekly card': {
      'tr': 'Haftalık kartı paylaş',
      'es': 'Compartir tarjeta semanal',
      'de': 'Wochenkarte teilen',
      'en': 'Share weekly card',
    },
    'Apply suggestion': {
      'tr': 'Öneriyi uygula',
      'es': 'Aplicar sugerencia',
      'de': 'Vorschlag übernehmen',
      'en': 'Apply suggestion',
    },
    'Next week plan queued: {count} sparks': {
      'tr': 'Gelecek haftanın planı hazır: {count} spark',
      'es': 'Plan de la próxima semana listo: {count} sparks',
      'de': 'Plan für nächste Woche steht: {count} Sparks',
      'en': 'Next week plan queued: {count} sparks',
    },
    'Skip limit reached': {
      'tr': 'Atlama hakkın doldu',
      'es': 'Límite de saltos alcanzado',
      'de': 'Skip-Limit erreicht',
      'en': 'Skip limit reached',
    },
    'You can skip 1 task per day on the free plan. Unlock more skips or go Premium.': {
      'tr': 'Ücretsiz planda günde 1 görev atlayabilirsin. Daha fazla atlama hakkı aç veya Premium’a geç.',
      'es': 'Con el plan gratuito puedes saltar 1 tarea al día. Desbloquea más saltos o hazte Premium.',
      'de': 'Im Gratis-Plan kannst du 1 Aufgabe pro Tag überspringen. Schalte mehr Skips frei oder hol dir Premium.',
      'en': 'You can skip 1 task per day on the free plan. Unlock more skips or go Premium.',
    },
    'Watch ad for skip': {
      'tr': 'Reklam izle ve atla',
      'es': 'Ver anuncio para saltar',
      'de': 'Werbung ansehen und überspringen',
      'en': 'Watch ad for skip',
    },
    'Task skipped.': {
      'tr': 'Görev atlandı.',
      'es': 'Tarea saltada.',
      'de': 'Aufgabe übersprungen.',
      'en': 'Task skipped.',
    },
    'Daily skip limit reached.': {
      'tr': 'Günlük atlama hakkın doldu.',
      'es': 'Alcanzaste el límite diario de saltos.',
      'de': 'Tägliches Skip-Limit erreicht.',
      'en': 'Daily skip limit reached.',
    },
    'How are you feeling?': {
      'tr': 'Nasıl hissediyorsun?',
      'es': '¿Cómo te sientes?',
      'de': 'Wie fühlst du dich?',
      'en': 'How are you feeling?',
    },
    'Mood chip: Feeling stressed': {
      'tr': 'Stresliyim',
      'es': 'Con estrés',
      'de': 'Gestresst',
      'en': 'Feeling stressed',
    },
    'Mood chip: Low energy': {
      'tr': 'Enerjim düşük',
      'es': 'Poca energía',
      'de': 'Wenig Energie',
      'en': 'Low energy',
    },
    'Mood chip: Need focus': {
      'tr': 'Odaklanmam lazım',
      'es': 'Necesito enfoque',
      'de': 'Brauche Fokus',
      'en': 'Need focus',
    },
    'All core unlocks active': {
      'tr': 'Tüm temel özellikler açık',
      'es': 'Todas las funciones básicas activas',
      'de': 'Alle Kernfunktionen freigeschaltet',
      'en': 'All core unlocks active',
    },
    'Try again': {
      'tr': 'Tekrar dene',
      'es': 'Reintentar',
      'de': 'Erneut versuchen',
      'en': 'Try again',
    },
    'Start your second spark?': {
      'tr': 'İkinci sparkına başlayalım mı?',
      'es': '¿Empiezas tu segundo spark?',
      'de': 'Deinen zweiten Spark starten?',
      'en': 'Start your second spark?',
    },
    'You can keep going now or leave it ready for later.': {
      'tr': 'Şimdi devam edebilir ya da sonraya hazır bırakabilirsin.',
      'es': 'Puedes seguir ahora o dejarlo listo para después.',
      'de': 'Du kannst jetzt weitermachen oder ihn für später bereitlassen.',
      'en': 'You can keep going now or leave it ready for later.',
    },
    'Start second spark': {
      'tr': 'İkinci sparkı başlat',
      'es': 'Empezar segundo spark',
      'de': 'Zweiten Spark starten',
      'en': 'Start second spark',
    },
    'spark': {
      'tr': 'spark',
      'es': 'spark',
      'de': 'Spark',
      'en': 'spark',
    },
    'Referral rewards': {
      'tr': 'Davet ödülleri',
      'es': 'Recompensas por invitar',
      'de': 'Einladungsprämien',
      'en': 'Referral rewards',
    },
    'Referral is unavailable right now.': {
      'tr': 'Davet sistemi şu anda kullanılamıyor.',
      'es': 'Las invitaciones no están disponibles ahora.',
      'de': 'Einladungen sind gerade nicht verfügbar.',
      'en': 'Referral is unavailable right now.',
    },
    'Journey': {
      'tr': 'Yolculuk',
      'es': 'Recorrido',
      'de': 'Reise',
      'en': 'Journey',
    },
    'Edit profile': {
      'tr': 'Profili düzenle',
      'es': 'Editar perfil',
      'de': 'Profil bearbeiten',
      'en': 'Edit profile',
    },
    'No purchases to restore.': {
      'tr': 'Geri yüklenecek satın alma bulunamadı.',
      'es': 'No hay compras para restaurar.',
      'de': 'Keine Käufe zum Wiederherstellen.',
      'en': 'No purchases to restore.',
    },
    'Could not restore purchases. Please try again.': {
      'tr': 'Satın almalar geri yüklenemedi. Lütfen tekrar dene.',
      'es': 'No se pudieron restaurar las compras. Inténtalo de nuevo.',
      'de': 'Käufe konnten nicht wiederhergestellt werden. Bitte versuche es erneut.',
      'en': 'Could not restore purchases. Please try again.',
    },
    'We could not verify your purchase yet. It will be checked again automatically.': {
      'tr': 'Satın alman henüz doğrulanamadı. Otomatik olarak tekrar kontrol edilecek.',
      'es': 'Aún no pudimos verificar tu compra. Se comprobará de nuevo automáticamente.',
      'de': 'Wir konnten deinen Kauf noch nicht bestätigen. Er wird automatisch erneut geprüft.',
      'en': 'We could not verify your purchase yet. It will be checked again automatically.',
    },
    'Your daily sparks are ready. Let\'s keep the streak!': {
      'tr': 'Günlük sparkların hazır. Hadi seriyi koruyalım!',
      'es': 'Tus sparks diarios están listos. ¡Mantengamos la racha!',
      'de': 'Deine täglichen Sparks sind bereit. Halten wir die Serie!',
      'en': 'Your daily sparks are ready. Let\'s keep the streak!',
    },
    'Time left': {
      'tr': 'Kalan süre',
      'es': 'Tiempo restante',
      'de': 'Verbleibende Zeit',
      'en': 'Time left',
    },
    'Task timer finished': {
      'tr': 'Görev süresi doldu',
      'es': 'El temporizador terminó',
      'de': 'Aufgaben-Timer abgelaufen',
      'en': 'Task timer finished',
    },
    '{task} is ready to mark done.': {
      'tr': '{task} tamamlandı olarak işaretlenmeye hazır.',
      'es': '{task} está listo para marcarse como hecho.',
      'de': '{task} kann als erledigt markiert werden.',
      'en': '{task} is ready to mark done.',
    },
    'Timer notification could not be scheduled.': {
      'tr': 'Süre bildirimi ayarlanamadı.',
      'es': 'No se pudo programar la notificación del temporizador.',
      'de': 'Die Timer-Benachrichtigung konnte nicht geplant werden.',
      'en': 'Timer notification could not be scheduled.',
    },
    'Daily reminder': {
      'tr': 'Günlük hatırlatma',
      'es': 'Recordatorio diario',
      'de': 'Tägliche Erinnerung',
      'en': 'Daily reminder',
    },
    'On': {
      'tr': 'Açık',
      'es': 'Activado',
      'de': 'An',
      'en': 'On',
    },
    'Off': {
      'tr': 'Kapalı',
      'es': 'Desactivado',
      'de': 'Aus',
      'en': 'Off',
    },
    'Daily reminders are off.': {
      'tr': 'Günlük hatırlatmalar kapalı.',
      'es': 'Recordatorios diarios desactivados.',
      'de': 'Tägliche Erinnerungen sind aus.',
      'en': 'Daily reminders are off.',
    },
    'Allow notifications in your phone settings first.': {
      'tr': 'Önce telefon ayarlarından bildirimlere izin ver.',
      'es': 'Primero permite las notificaciones en los ajustes del teléfono.',
      'de': 'Erlaube zuerst Benachrichtigungen in den Telefoneinstellungen.',
      'en': 'Allow notifications in your phone settings first.',
    },
    'Ad privacy choices': {
      'tr': 'Reklam gizlilik tercihleri',
      'es': 'Opciones de privacidad de anuncios',
      'de': 'Datenschutzoptionen für Werbung',
      'en': 'Ad privacy choices',
    },
    'Change your ad consent.': {
      'tr': 'Reklam iznini değiştir.',
      'es': 'Cambia tu consentimiento de anuncios.',
      'de': 'Ändere deine Werbeeinwilligung.',
      'en': 'Change your ad consent.',
    },
    'Daily free limit reached ({count} {unit}).': {
      'tr': 'Günlük ücretsiz sınıra ulaşıldı ({count} {unit}).',
      'es': 'Límite diario gratuito alcanzado ({count} {unit}).',
      'de': 'Tägliches Gratislimit erreicht ({count} {unit}).',
      'en': 'Daily free limit reached ({count} {unit}).',
    },
    'Unknown task pack.': {
      'tr': 'Bilinmeyen görev paketi.',
      'es': 'Paquete de tareas desconocido.',
      'de': 'Unbekanntes Aufgabenpaket.',
      'en': 'Unknown task pack.',
    },
    'Unknown creator pack.': {
      'tr': 'Bilinmeyen üretici paketi.',
      'es': 'Paquete de creador desconocido.',
      'de': 'Unbekanntes Creator-Paket.',
      'en': 'Unknown creator pack.',
    },
    'These pack tasks are already in your list.': {
      'tr': 'Bu paketin görevleri zaten listende.',
      'es': 'Las tareas de este paquete ya están en tu lista.',
      'de': 'Die Aufgaben dieses Pakets sind schon in deiner Liste.',
      'en': 'These pack tasks are already in your list.',
    },
    'Referral reward applied: +{sparks} daily sparks and {days} days of Premium.': {
      'tr': 'Davet ödülü eklendi: +{sparks} günlük spark ve {days} gün Premium.',
      'es': 'Recompensa aplicada: +{sparks} sparks diarios y {days} días de Premium.',
      'de': 'Prämie gutgeschrieben: +{sparks} tägliche Sparks und {days} Tage Premium.',
      'en': 'Referral reward applied: +{sparks} daily sparks and {days} days of Premium.',
    },
    'Weekly plan saved: {done}/{total}': {
      'tr': 'Haftalık plan kaydedildi: {done}/{total}',
      'es': 'Plan semanal guardado: {done}/{total}',
      'de': 'Wochenplan gespeichert: {done}/{total}',
      'en': 'Weekly plan saved: {done}/{total}',
    },
    'No next spark suggestion right now.': {
      'tr': 'Şu anda yeni bir spark önerisi yok.',
      'es': 'No hay sugerencia de spark ahora.',
      'de': 'Gerade gibt es keinen Spark-Vorschlag.',
      'en': 'No next spark suggestion right now.',
    },
    'That spark is already in your list.': {
      'tr': 'Bu spark zaten listende.',
      'es': 'Ese spark ya está en tu lista.',
      'de': 'Dieser Spark ist schon in deiner Liste.',
      'en': 'That spark is already in your list.',
    },
    'Next best spark started.': {
      'tr': 'Sıradaki spark başladı.',
      'es': 'Siguiente spark iniciado.',
      'de': 'Nächster Spark gestartet.',
      'en': 'Next best spark started.',
    },
    'Theme switcher': {
      'tr': 'Tema değiştirme',
      'es': 'Cambio de tema',
      'de': 'Themenwechsel',
      'en': 'Theme switcher',
    },
    'Theme Switcher': {
      'tr': 'Tema değiştirme',
      'es': 'Cambio de tema',
      'de': 'Themenwechsel',
      'en': 'Theme Switcher',
    },
    'Creator Pack Marketplace': {
      'tr': 'Üretici paketleri',
      'es': 'Paquetes de creadores',
      'de': 'Creator-Pakete',
      'en': 'Creator Pack Marketplace',
    },
    '{feature} unlocks at Level {level}': {
      'tr': '{feature}: Seviye {level} ile açılır',
      'es': '{feature}: se desbloquea en el nivel {level}',
      'de': '{feature}: ab Level {level} verfügbar',
      'en': '{feature} unlocks at Level {level}',
    },
    'Enjoying Sparkio?': {
      'tr': 'Sparkio\'yu sevdin mi?',
      'es': '¿Te gusta Sparkio?',
      'de': 'Gefällt dir Sparkio?',
      'en': 'Enjoying Sparkio?',
    },
    'Your progress is great. Would you like to rate the app?': {
      'tr': 'Harika ilerliyorsun. Uygulamayı puanlamak ister misin?',
      'es': 'Vas muy bien. ¿Quieres valorar la app?',
      'de': 'Du machst tolle Fortschritte. Möchtest du die App bewerten?',
      'en': 'Your progress is great. Would you like to rate the app?',
    },
    'Rate now': {
      'tr': 'Şimdi puanla',
      'es': 'Valorar ahora',
      'de': 'Jetzt bewerten',
      'en': 'Rate now',
    },
    'Unable to open Instagram right now.': {
      'tr': 'Instagram şu anda açılamıyor.',
      'es': 'No se puede abrir Instagram ahora.',
      'de': 'Instagram kann gerade nicht geöffnet werden.',
      'en': 'Unable to open Instagram right now.',
    },
    'Inactive': {
      'tr': 'Aktif değil',
      'es': 'Inactivo',
      'de': 'Inaktiv',
      'en': 'Inactive',
    },
    'Expired': {
      'tr': 'Süresi doldu',
      'es': 'Caducado',
      'de': 'Abgelaufen',
      'en': 'Expired',
    },
    '{days}d {hours}h': {
      'tr': '{days} g {hours} sa',
      'es': '{days} d {hours} h',
      'de': '{days} T. {hours} Std.',
      'en': '{days}d {hours}h',
    },
    '{hours}h {minutes}m': {
      'tr': '{hours} sa {minutes} dk',
      'es': '{hours} h {minutes} min',
      'de': '{hours} Std. {minutes} Min.',
      'en': '{hours}h {minutes}m',
    },
    '{minutes}m': {
      'tr': '{minutes} dk',
      'es': '{minutes} min',
      'de': '{minutes} Min.',
      'en': '{minutes}m',
    },
    'Could not load ad. Try again later.': {
      'tr': 'Reklam yüklenemedi. Daha sonra tekrar dene.',
      'es': 'No se pudo cargar el anuncio. Inténtalo más tarde.',
      'de': 'Werbung konnte nicht geladen werden. Versuche es später erneut.',
      'en': 'Could not load ad. Try again later.',
    },
    'Watch the full ad to unlock.': {
      'tr': 'Açmak için reklamın tamamını izle.',
      'es': 'Mira el anuncio completo para desbloquear.',
      'de': 'Sieh dir die ganze Werbung an, um freizuschalten.',
      'en': 'Watch the full ad to unlock.',
    },
    'No ads unlocked.': {
      'tr': 'Reklamsız kullanım açıldı.',
      'es': 'Modo sin anuncios activado.',
      'de': 'Werbefrei freigeschaltet.',
      'en': 'No ads unlocked.',
    },
    'Premium unlocked.': {
      'tr': 'Premium açıldı.',
      'es': 'Premium desbloqueado.',
      'de': 'Premium freigeschaltet.',
      'en': 'Premium unlocked.',
    },
    'Daily limit reached.': {
      'tr': 'Günlük sınıra ulaşıldı.',
      'es': 'Límite diario alcanzado.',
      'de': 'Tageslimit erreicht.',
      'en': 'Daily limit reached.',
    },
    'Task is too vague. Try action + outcome (e.g. Drink one glass of water).': {
      'tr': 'Görev çok belirsiz. Ne yapacağını yaz (ör. Bir bardak su iç).',
      'es': 'La tarea es muy vaga. Escribe qué harás (p. ej. Beber un vaso de agua).',
      'de': 'Die Aufgabe ist zu vage. Schreib, was du tust (z. B. Ein Glas Wasser trinken).',
      'en': 'Task is too vague. Try action + outcome (e.g. Drink one glass of water).',
    },
    'Task is too vague. Use action + outcome, e.g. "Drink one glass of water".': {
      'tr': 'Görev çok belirsiz. Ne yapacağını yaz, ör. "Bir bardak su iç".',
      'es': 'La tarea es muy vaga. Escribe qué harás, p. ej. "Beber un vaso de agua".',
      'de': 'Die Aufgabe ist zu vage. Schreib, was du tust, z. B. "Ein Glas Wasser trinken".',
      'en': 'Task is too vague. Use action + outcome, e.g. "Drink one glass of water".',
    },
    'Could not add task.': {
      'tr': 'Görev eklenemedi.',
      'es': 'No se pudo añadir la tarea.',
      'de': 'Aufgabe konnte nicht hinzugefügt werden.',
      'en': 'Could not add task.',
    },
    'Task added.': {
      'tr': 'Görev eklendi.',
      'es': 'Tarea añadida.',
      'de': 'Aufgabe hinzugefügt.',
      'en': 'Task added.',
    },
    'AI tasks are Premium only.': {
      'tr': 'AI görevleri yalnızca Premium\'da.',
      'es': 'Las tareas con IA son solo para Premium.',
      'de': 'KI-Aufgaben gibt es nur mit Premium.',
      'en': 'AI tasks are Premium only.',
    },
    'AI task added.': {
      'tr': 'AI görevi eklendi.',
      'es': 'Tarea de IA añadida.',
      'de': 'KI-Aufgabe hinzugefügt.',
      'en': 'AI task added.',
    },
    'Could not apply task pack.': {
      'tr': 'Görev paketi eklenemedi.',
      'es': 'No se pudo aplicar el paquete.',
      'de': 'Aufgabenpaket konnte nicht übernommen werden.',
      'en': 'Could not apply task pack.',
    },
    'Could not apply creator pack.': {
      'tr': 'Üretici paketi eklenemedi.',
      'es': 'No se pudo aplicar el paquete de creador.',
      'de': 'Creator-Paket konnte nicht übernommen werden.',
      'en': 'Could not apply creator pack.',
    },
    'Tasks added from pack: {count}': {
      'tr': 'Paketten eklenen görev: {count}',
      'es': 'Tareas añadidas del paquete: {count}',
      'de': 'Aufgaben aus dem Paket hinzugefügt: {count}',
      'en': 'Tasks added from pack: {count}',
    },
    'Unable to share right now.': {
      'tr': 'Şu anda paylaşılamıyor.',
      'es': 'No se puede compartir ahora.',
      'de': 'Teilen ist gerade nicht möglich.',
      'en': 'Unable to share right now.',
    },
    'My Sparkio streak: {count} days.': {
      'tr': 'Sparkio serim: {count} gün.',
      'es': 'Mi racha en Sparkio: {count} días.',
      'de': 'Meine Sparkio-Serie: {count} Tage.',
      'en': 'My Sparkio streak: {count} days.',
    },
    'Share your streak': {
      'tr': 'Serini paylaş',
      'es': 'Comparte tu racha',
      'de': 'Teile deine Serie',
      'en': 'Share your streak',
    },
    'Your progress, ready for stories.': {
      'tr': 'İlerlemen hikâyeler için hazır.',
      'es': 'Tu progreso, listo para historias.',
      'de': 'Dein Fortschritt, bereit für Storys.',
      'en': 'Your progress, ready for stories.',
    },
    'Share': {
      'tr': 'Paylaş',
      'es': 'Compartir',
      'de': 'Teilen',
      'en': 'Share',
    },
    'DAY {day}': {
      'tr': '{day}. GÜN',
      'es': 'DÍA {day}',
      'de': 'TAG {day}',
      'en': 'DAY {day}',
    },
    '{done} of {total} sparks completed': {
      'tr': '{total} sparktan {done} tamamlandı',
      'es': '{done} de {total} sparks completados',
      'de': '{done} von {total} Sparks geschafft',
      'en': '{done} of {total} sparks completed',
    },
    'Showing up.': {
      'tr': 'Buradayım.',
      'es': 'Aquí sigo.',
      'de': 'Ich bleibe dran.',
      'en': 'Showing up.',
    },
    'Start My Streak': {
      'tr': 'Serimi başlat',
      'es': 'Empezar mi racha',
      'de': 'Meine Serie starten',
      'en': 'Start My Streak',
    },
    'Create My Spark': {
      'tr': 'Sparkımı oluştur',
      'es': 'Crear mi spark',
      'de': 'Meinen Spark erstellen',
      'en': 'Create My Spark',
    },
    'Begin Today': {
      'tr': 'Bugün başla',
      'es': 'Empezar hoy',
      'de': 'Heute beginnen',
      'en': 'Begin Today',
    },
    'Takes less than 5 seconds': {
      'tr': '5 saniyeden kısa sürer',
      'es': 'Menos de 5 segundos',
      'de': 'Dauert unter 5 Sekunden',
      'en': 'Takes less than 5 seconds',
    },
    'Premium: Unlimited Sparks': {
      'tr': 'Premium: Sınırsız spark',
      'es': 'Premium: sparks ilimitados',
      'de': 'Premium: Unbegrenzte Sparks',
      'en': 'Premium: Unlimited Sparks',
    },
    'Free Plan: {count} {unit} left': {
      'tr': 'Ücretsiz plan: {count} {unit} kaldı',
      'es': 'Plan gratis: quedan {count} {unit}',
      'de': 'Gratisplan: noch {count} {unit}',
      'en': 'Free Plan: {count} {unit} left',
    },
    'Go Unlimited': {
      'tr': 'Sınırsıza geç',
      'es': 'Sin límites',
      'de': 'Unbegrenzt nutzen',
      'en': 'Go Unlimited',
    },
    'Extra task added.': {
      'tr': 'Ek görev eklendi.',
      'es': 'Tarea extra añadida.',
      'de': 'Zusätzliche Aufgabe hinzugefügt.',
      'en': 'Extra task added.',
    },
    'No extra tasks available.': {
      'tr': 'Eklenecek başka görev yok.',
      'es': 'No hay más tareas disponibles.',
      'de': 'Keine weiteren Aufgaben verfügbar.',
      'en': 'No extra tasks available.',
    },
    'Streak recovered.': {
      'tr': 'Seri kurtarıldı.',
      'es': 'Racha recuperada.',
      'de': 'Serie wiederhergestellt.',
      'en': 'Streak recovered.',
    },
    'There is no missed streak to recover.': {
      'tr': 'Kurtarılacak bir seri yok.',
      'es': 'No hay ninguna racha que recuperar.',
      'de': 'Es gibt keine Serie zum Wiederherstellen.',
      'en': 'There is no missed streak to recover.',
    },
    'Badge unlocked': {
      'tr': 'Rozet açıldı',
      'es': 'Insignia desbloqueada',
      'de': 'Abzeichen freigeschaltet',
      'en': 'Badge unlocked',
    },
    'Nice!': {
      'tr': 'Harika!',
      'es': '¡Genial!',
      'de': 'Super!',
      'en': 'Nice!',
    },
    'Level up': {
      'tr': 'Seviye atladın',
      'es': 'Subiste de nivel',
      'de': 'Levelaufstieg',
      'en': 'Level up',
    },
    'You reached level {level} · {title}': {
      'tr': 'Seviye {level} oldun · {title}',
      'es': 'Llegaste al nivel {level} · {title}',
      'de': 'Du hast Level {level} erreicht · {title}',
      'en': 'You reached level {level} · {title}',
    },
    'Total XP: {xp}': {
      'tr': 'Toplam XP: {xp}',
      'es': 'XP total: {xp}',
      'de': 'XP gesamt: {xp}',
      'en': 'Total XP: {xp}',
    },
    'Unlocked: {feature}': {
      'tr': 'Açıldı: {feature}',
      'es': 'Desbloqueado: {feature}',
      'de': 'Freigeschaltet: {feature}',
      'en': 'Unlocked: {feature}',
    },
    '{current}/{total} XP to next level': {
      'tr': 'Sonraki seviye: {current}/{total} XP',
      'es': 'Siguiente nivel: {current}/{total} XP',
      'de': 'Nächstes Level: {current}/{total} XP',
      'en': '{current}/{total} XP to next level',
    },
    '10 tasks': {
      'tr': '10 görev',
      'es': '10 tareas',
      'de': '10 Aufgaben',
      'en': '10 tasks',
    },
    '50 tasks': {
      'tr': '50 görev',
      'es': '50 tareas',
      'de': '50 Aufgaben',
      'en': '50 tasks',
    },
    '100 tasks': {
      'tr': '100 görev',
      'es': '100 tareas',
      'de': '100 Aufgaben',
      'en': '100 tasks',
    },
    '3-day streak': {
      'tr': '3 günlük seri',
      'es': 'Racha de 3 días',
      'de': '3-Tage-Serie',
      'en': '3-day streak',
    },
    '7-day streak': {
      'tr': '7 günlük seri',
      'es': 'Racha de 7 días',
      'de': '7-Tage-Serie',
      'en': '7-day streak',
    },
    'Mind x10': {
      'tr': 'Zihin x10',
      'es': 'Mente x10',
      'de': 'Geist x10',
      'en': 'Mind x10',
    },
    'Body x10': {
      'tr': 'Vücut x10',
      'es': 'Cuerpo x10',
      'de': 'Körper x10',
      'en': 'Body x10',
    },
    'Growth x10': {
      'tr': 'Gelişim x10',
      'es': 'Crecimiento x10',
      'de': 'Wachstum x10',
      'en': 'Growth x10',
    },
    'Calm x10': {
      'tr': 'Sakinlik x10',
      'es': 'Calma x10',
      'de': 'Ruhe x10',
      'en': 'Calm x10',
    },
    'Health x10': {
      'tr': 'Sağlık x10',
      'es': 'Salud x10',
      'de': 'Gesundheit x10',
      'en': 'Health x10',
    },
    'Complete 10 total tasks.': {
      'tr': 'Toplam 10 görev tamamla.',
      'es': 'Completa 10 tareas en total.',
      'de': 'Schließe insgesamt 10 Aufgaben ab.',
      'en': 'Complete 10 total tasks.',
    },
    'Complete 50 total tasks.': {
      'tr': 'Toplam 50 görev tamamla.',
      'es': 'Completa 50 tareas en total.',
      'de': 'Schließe insgesamt 50 Aufgaben ab.',
      'en': 'Complete 50 total tasks.',
    },
    'Complete 100 total tasks.': {
      'tr': 'Toplam 100 görev tamamla.',
      'es': 'Completa 100 tareas en total.',
      'de': 'Schließe insgesamt 100 Aufgaben ab.',
      'en': 'Complete 100 total tasks.',
    },
    'Finish tasks 3 days in a row.': {
      'tr': '3 gün üst üste görev tamamla.',
      'es': 'Completa tareas 3 días seguidos.',
      'de': 'Erledige 3 Tage in Folge Aufgaben.',
      'en': 'Finish tasks 3 days in a row.',
    },
    'Keep a 7 day streak.': {
      'tr': '7 günlük seri yap.',
      'es': 'Mantén una racha de 7 días.',
      'de': 'Halte eine 7-Tage-Serie.',
      'en': 'Keep a 7 day streak.',
    },
    'Complete 10 Mind tasks.': {
      'tr': '10 Zihin görevi tamamla.',
      'es': 'Completa 10 tareas de Mente.',
      'de': 'Schließe 10 Geist-Aufgaben ab.',
      'en': 'Complete 10 Mind tasks.',
    },
    'Complete 10 Body tasks.': {
      'tr': '10 Vücut görevi tamamla.',
      'es': 'Completa 10 tareas de Cuerpo.',
      'de': 'Schließe 10 Körper-Aufgaben ab.',
      'en': 'Complete 10 Body tasks.',
    },
    'Complete 10 Growth tasks.': {
      'tr': '10 Gelişim görevi tamamla.',
      'es': 'Completa 10 tareas de Crecimiento.',
      'de': 'Schließe 10 Wachstums-Aufgaben ab.',
      'en': 'Complete 10 Growth tasks.',
    },
    'Complete 10 Calm tasks.': {
      'tr': '10 Sakinlik görevi tamamla.',
      'es': 'Completa 10 tareas de Calma.',
      'de': 'Schließe 10 Ruhe-Aufgaben ab.',
      'en': 'Complete 10 Calm tasks.',
    },
    'Complete 10 Health tasks.': {
      'tr': '10 Sağlık görevi tamamla.',
      'es': 'Completa 10 tareas de Salud.',
      'de': 'Schließe 10 Gesundheits-Aufgaben ab.',
      'en': 'Complete 10 Health tasks.',
    },
    'New badge': {
      'tr': 'Yeni rozet',
      'es': 'Nueva insignia',
      'de': 'Neues Abzeichen',
      'en': 'New badge',
    },
    'You unlocked a new badge.': {
      'tr': 'Yeni bir rozet açtın.',
      'es': 'Desbloqueaste una nueva insignia.',
      'de': 'Du hast ein neues Abzeichen freigeschaltet.',
      'en': 'You unlocked a new badge.',
    },
    'Daily refresh limit reached.': {
      'tr': 'Günlük yenileme sınırına ulaşıldı.',
      'es': 'Límite diario de renovaciones alcanzado.',
      'de': 'Tägliches Aktualisierungslimit erreicht.',
      'en': 'Daily refresh limit reached.',
    },
    'Start a new set': {
      'tr': 'Yeni bir set başlat',
      'es': 'Empieza un nuevo grupo',
      'de': 'Neues Set starten',
      'en': 'Start a new set',
    },
    'Take a fresh moment.': {
      'tr': 'Yeni bir an yakala.',
      'es': 'Tómate un momento nuevo.',
      'de': 'Nimm dir einen frischen Moment.',
      'en': 'Take a fresh moment.',
    },
    'Includes a bonus task with Premium.': {
      'tr': 'Premium ile bonus görev içerir.',
      'es': 'Incluye una tarea extra con Premium.',
      'de': 'Mit Premium inklusive Bonusaufgabe.',
      'en': 'Includes a bonus task with Premium.',
    },
    'Continue with Premium': {
      'tr': 'Premium ile devam et',
      'es': 'Continuar con Premium',
      'de': 'Mit Premium fortfahren',
      'en': 'Continue with Premium',
    },
    'Watch a short ad': {
      'tr': 'Kısa bir reklam izle',
      'es': 'Ver un anuncio corto',
      'de': 'Kurze Werbung ansehen',
      'en': 'Watch a short ad',
    },
    'Loading ad, please wait...': {
      'tr': 'Reklam yükleniyor, lütfen bekle...',
      'es': 'Cargando anuncio, espera...',
      'de': 'Werbung wird geladen, bitte warten...',
      'en': 'Loading ad, please wait...',
    },
    'Couldn\'t load ad. Please try again.': {
      'tr': 'Reklam yüklenemedi. Lütfen tekrar dene.',
      'es': 'No se pudo cargar el anuncio. Inténtalo de nuevo.',
      'de': 'Werbung konnte nicht geladen werden. Bitte versuche es erneut.',
      'en': 'Couldn\'t load ad. Please try again.',
    },
    'Watch the complete ad to unlock new tasks.': {
      'tr': 'Yeni görevleri açmak için reklamın tamamını izle.',
      'es': 'Mira el anuncio completo para desbloquear nuevas tareas.',
      'de': 'Sieh dir die ganze Werbung an, um neue Aufgaben freizuschalten.',
      'en': 'Watch the complete ad to unlock new tasks.',
    },
    'No tasks available right now.': {
      'tr': 'Şu anda görev yok.',
      'es': 'No hay tareas disponibles ahora.',
      'de': 'Gerade sind keine Aufgaben verfügbar.',
      'en': 'No tasks available right now.',
    },
    'Not enough tasks available right now.': {
      'tr': 'Şu anda yeterli görev yok.',
      'es': 'No hay suficientes tareas ahora.',
      'de': 'Gerade sind nicht genug Aufgaben verfügbar.',
      'en': 'Not enough tasks available right now.',
    },
    'New tasks loaded! ({count})': {
      'tr': 'Yeni görevler yüklendi! ({count})',
      'es': '¡Nuevas tareas cargadas! ({count})',
      'de': 'Neue Aufgaben geladen! ({count})',
      'en': 'New tasks loaded! ({count})',
    },
    'What should we call you?': {
      'tr': 'Sana nasıl hitap edelim?',
      'es': '¿Cómo te llamamos?',
      'de': 'Wie sollen wir dich nennen?',
      'en': 'What should we call you?',
    },
    'We use this name across your Sparkio experience.': {
      'tr': 'Bu adı Sparkio\'da sana hitap ederken kullanırız.',
      'es': 'Usamos este nombre en toda tu experiencia en Sparkio.',
      'de': 'Wir verwenden diesen Namen überall in Sparkio.',
      'en': 'We use this name across your Sparkio experience.',
    },
    'Could not refresh tasks. Showing last saved tasks.': {
      'tr': 'Görevler yenilenemedi. Son kaydedilen görevler gösteriliyor.',
      'es': 'No se pudieron actualizar las tareas. Se muestran las últimas guardadas.',
      'de': 'Aufgaben konnten nicht aktualisiert werden. Zuletzt gespeicherte werden angezeigt.',
      'en': 'Could not refresh tasks. Showing last saved tasks.',
    },
    'No active tasks found on the server.': {
      'tr': 'Sunucuda aktif görev bulunamadı.',
      'es': 'No hay tareas activas en el servidor.',
      'de': 'Keine aktiven Aufgaben auf dem Server gefunden.',
      'en': 'No active tasks found on the server.',
    },
    'No tasks available right now. Please try again later.': {
      'tr': 'Şu anda görev yok. Lütfen daha sonra tekrar dene.',
      'es': 'No hay tareas ahora. Inténtalo más tarde.',
      'de': 'Gerade keine Aufgaben verfügbar. Bitte versuche es später erneut.',
      'en': 'No tasks available right now. Please try again later.',
    },
    'Service temporarily unavailable. Please try again.': {
      'tr': 'Hizmete geçici olarak ulaşılamıyor. Lütfen tekrar dene.',
      'es': 'Servicio no disponible temporalmente. Inténtalo de nuevo.',
      'de': 'Dienst vorübergehend nicht verfügbar. Bitte versuche es erneut.',
      'en': 'Service temporarily unavailable. Please try again.',
    },
    'Task service permission denied.': {
      'tr': 'Görev hizmetine erişim izni yok.',
      'es': 'Permiso denegado para el servicio de tareas.',
      'de': 'Zugriff auf den Aufgabendienst verweigert.',
      'en': 'Task service permission denied.',
    },
    'Could not load tasks. Check your internet connection and try again.': {
      'tr': 'Görevler yüklenemedi. İnternet bağlantını kontrol edip tekrar dene.',
      'es': 'No se pudieron cargar las tareas. Revisa tu conexión e inténtalo de nuevo.',
      'de': 'Aufgaben konnten nicht geladen werden. Prüfe deine Internetverbindung und versuche es erneut.',
      'en': 'Could not load tasks. Check your internet connection and try again.',
    },
    'AI Coach': {
      'tr': 'AI Koç',
      'es': 'Coach IA',
      'de': 'KI-Coach',
      'en': 'AI Coach',
    },
    'Generate personalized daily sparks in one tap.': {
      'tr': 'Tek dokunuşla sana özel günlük sparklar oluştur.',
      'es': 'Genera sparks diarios personalizados con un toque.',
      'de': 'Erstelle persönliche tägliche Sparks mit einem Tipp.',
      'en': 'Generate personalized daily sparks in one tap.',
    },
    'Create smart habits for you.': {
      'tr': 'Senin için akıllı alışkanlıklar oluşturur.',
      'es': 'Crea hábitos inteligentes para ti.',
      'de': 'Erstellt smarte Gewohnheiten für dich.',
      'en': 'Create smart habits for you.',
    },
    'Generate with AI': {
      'tr': 'AI ile oluştur',
      'es': 'Generar con IA',
      'de': 'Mit KI erstellen',
      'en': 'Generate with AI',
    },
    'Drink water every 2h': {
      'tr': '2 saatte bir su iç',
      'es': 'Bebe agua cada 2 h',
      'de': 'Trink alle 2 Std. Wasser',
      'en': 'Drink water every 2h',
    },
    '5-min stretch at night': {
      'tr': 'Gece 5 dk esneme',
      'es': '5 min de estiramiento por la noche',
      'de': 'Abends 5 Min. dehnen',
      'en': '5-min stretch at night',
    },
    '+{xp} XP earned': {
      'tr': '+{xp} XP kazanıldı',
      'es': '+{xp} XP ganados',
      'de': '+{xp} XP erhalten',
      'en': '+{xp} XP earned',
    },
    '+{xp} XP reward': {
      'tr': '+{xp} XP ödül',
      'es': '+{xp} XP de recompensa',
      'de': '+{xp} XP Belohnung',
      'en': '+{xp} XP reward',
    },
    'Rough day yesterday?': {
      'tr': 'Dün zor bir gün müydü?',
      'es': '¿Ayer fue un día difícil?',
      'de': 'War gestern ein harter Tag?',
      'en': 'Rough day yesterday?',
    },
    'Skip and use {name}': {
      'tr': 'Atla ve {name} adıyla devam et',
      'es': 'Omitir y usar {name}',
      'de': 'Überspringen und {name} verwenden',
      'en': 'Skip and use {name}',
    },
    'Small daily habits': {
      'tr': 'Küçük günlük alışkanlıklar',
      'es': 'Pequeños hábitos diarios',
      'de': 'Kleine tägliche Gewohnheiten',
      'en': 'Small daily habits',
    },
    'Make room to recharge': {
      'tr': 'Dinlenmeye yer aç',
      'es': 'Haz espacio para recargar energías',
      'de': 'Raum zum Auftanken',
      'en': 'Make room to recharge',
    },
    'One thing at a time': {
      'tr': 'Tek bir şeye odaklan',
      'es': 'Una cosa a la vez',
      'de': 'Eine Sache nach der anderen',
      'en': 'One thing at a time',
    },
    'Step {current} of {total}': {
      'tr': 'Adım {current} / {total}',
      'es': 'Paso {current} de {total}',
      'de': 'Schritt {current} von {total}',
      'en': 'Step {current} of {total}',
    },
    'Small steps make a big difference.': {
      'tr': 'Küçük adımlar büyük fark yaratır.',
      'es': 'Los pequeños pasos marcan una gran diferencia.',
      'de': 'Kleine Schritte machen einen großen Unterschied.',
      'en': 'Small steps make a big difference.',
    },
    'A little progress is still progress.': {
      'tr': 'Az da olsa ilerlemek, ilerlemektir.',
      'es': 'Un pequeño avance también es progreso.',
      'de': 'Auch ein kleiner Fortschritt ist ein Fortschritt.',
      'en': 'A little progress is still progress.',
    },
    'Make room for a moment of calm.': {
      'tr': 'Sakin bir ana yer aç.',
      'es': 'Haz espacio para un momento de calma.',
      'de': 'Schaffe Raum für einen ruhigen Moment.',
      'en': 'Make room for a moment of calm.',
    },
    'Go at your own pace today.': {
      'tr': 'Bugün kendi hızında ilerle.',
      'es': 'Hoy ve a tu propio ritmo.',
      'de': 'Gehe heute in deinem eigenen Tempo voran.',
      'en': 'Go at your own pace today.',
    },
    'One small action can brighten your day.': {
      'tr': 'Küçük bir adım gününü güzelleştirebilir.',
      'es': 'Una pequeña acción puede alegrarte el día.',
      'de': 'Eine kleine Handlung kann deinen Tag verschönern.',
      'en': 'One small action can brighten your day.',
    },
    'You can begin again, one step at a time.': {
      'tr': 'Adım adım yeniden başlayabilirsin.',
      'es': 'Puedes volver a empezar, paso a paso.',
      'de': 'Du kannst neu anfangen, Schritt für Schritt.',
      'en': 'You can begin again, one step at a time.',
    },
    'Be kind to yourself as you grow.': {
      'tr': 'Gelişirken kendine nazik davran.',
      'es': 'Trátate con amabilidad mientras creces.',
      'de': 'Sei freundlich zu dir selbst, während du wächst.',
      'en': 'Be kind to yourself as you grow.',
    },
    'How are you feeling today?': {
      'tr': 'Bugün nasılsın?',
      'es': '¿Cómo te sientes hoy?',
      'de': 'Wie fühlst du dich heute?',
      'en': 'How are you feeling today?',
    },
    'Optional check-in': {
      'tr': 'İsteğe bağlı',
      'es': 'Opcional',
      'de': 'Freiwillig',
      'en': 'Optional',
    },
    'Feeling very low': {
      'tr': 'Çok kötü hissediyorum',
      'es': 'Me siento muy mal',
      'de': 'Ich fühle mich sehr schlecht',
      'en': 'Feeling very low',
    },
    'Feeling low': {
      'tr': 'Kötü hissediyorum',
      'es': 'Me siento mal',
      'de': 'Ich fühle mich schlecht',
      'en': 'Feeling low',
    },
    'Feeling okay': {
      'tr': 'İdare ediyorum',
      'es': 'Me siento regular',
      'de': 'Mir geht es so weit okay',
      'en': 'Feeling okay',
    },
    'Feeling good': {
      'tr': 'İyi hissediyorum',
      'es': 'Me siento bien',
      'de': 'Ich fühle mich gut',
      'en': 'Feeling good',
    },
    'Feeling great': {
      'tr': 'Harika hissediyorum',
      'es': 'Me siento genial',
      'de': 'Ich fühle mich großartig',
      'en': 'Feeling great',
    },
    'Lv {level}': {
      'tr': 'Sv. {level}',
      'es': 'Nv. {level}',
      'de': 'Lv. {level}',
      'en': 'Lv {level}',
    },
    'Mood could not be saved. Please try again.': {
      'tr': 'Ruh halin kaydedilemedi. Lütfen tekrar dene.',
      'es': 'No se pudo guardar tu estado de ánimo. Inténtalo de nuevo.',
      'de': 'Deine Stimmung konnte nicht gespeichert werden. Versuche es erneut.',
      'en': 'Mood could not be saved. Please try again.',
    },
    'Keep your spark going.': {
      'tr': 'Kıvılcımını canlı tut.',
      'es': 'Mantén viva tu chispa.',
      'de': 'Halte deinen Funken lebendig.',
      'en': 'Keep your spark going.',
    },
    'Suggest another step': {
      'tr': 'Başka bir adım öner',
      'es': 'Sugerir otro paso',
      'de': 'Anderen Schritt vorschlagen',
      'en': 'Suggest another step',
    },
    'Completed sparks: {count}': {
      'tr': 'Tamamlanan kıvılcımlar: {count}',
      'es': 'Sparks completados: {count}',
      'de': 'Abgeschlossene Sparks: {count}',
      'en': 'Completed sparks: {count}',
    },
    'Lv {level} · {current}/{target} XP': {
      'tr': 'Sv. {level} · {current}/{target} XP',
      'es': 'Nv. {level} · {current}/{target} XP',
      'de': 'Lv. {level} · {current}/{target} XP',
      'en': 'Lv {level} · {current}/{target} XP',
    },
    'Milestones': {
      'tr': 'Kilometre taşları',
      'es': 'Hitos',
      'de': 'Meilensteine',
      'en': 'Milestones',
    },
    'Unable to load badges right now.': {
      'tr': 'Rozetler şu anda yüklenemiyor.',
      'es': 'No se pueden cargar los logros ahora mismo.',
      'de': 'Abzeichen können gerade nicht geladen werden.',
      'en': 'Unable to load badges right now.',
    },
    'Completed milestones': {
      'tr': 'Tamamlanan kilometre taşları',
      'es': 'Hitos completados',
      'de': 'Abgeschlossene Meilensteine',
      'en': 'Completed milestones',
    },
    'Complete tasks to unlock your first milestone.': {
      'tr': 'İlk kilometre taşını açmak için görevleri tamamla.',
      'es': 'Completa tareas para desbloquear tu primer hito.',
      'de': 'Erledige Aufgaben, um deinen ersten Meilenstein freizuschalten.',
      'en': 'Complete tasks to unlock your first milestone.',
    },
    'Next milestones': {
      'tr': 'Sıradaki kilometre taşları',
      'es': 'Próximos hitos',
      'de': 'Nächste Meilensteine',
      'en': 'Next milestones',
    },
    'All milestones unlocked!': {
      'tr': 'Tüm kilometre taşları açıldı!',
      'es': '¡Todos los hitos desbloqueados!',
      'de': 'Alle Meilensteine freigeschaltet!',
      'en': 'All milestones unlocked!',
    },
    '{earned} of {total} milestones unlocked': {
      'tr': '{total} kilometre taşından {earned} tanesi açıldı',
      'es': '{earned} de {total} hitos desbloqueados',
      'de': '{earned} von {total} Meilensteinen freigeschaltet',
      'en': '{earned} of {total} milestones unlocked',
    },
    '{earned} of {total} milestones': {
      'tr': '{earned}/{total} kilometre taşı',
      'es': '{earned} de {total} hitos',
      'de': '{earned} von {total} Meilensteinen',
      'en': '{earned} of {total} milestones',
    },
    'Complete 10 sparks': {
      'tr': '10 spark tamamla',
      'es': 'Completa 10 sparks',
      'de': '10 Sparks abschließen',
      'en': 'Complete 10 sparks',
    },
    'Build momentum with 10 completed sparks.': {
      'tr': '10 tamamlanan spark ile momentum oluştur.',
      'es': 'Construye impulso con 10 sparks completados.',
      'de': 'Baue Momentum mit 10 abgeschlossenen Sparks auf.',
      'en': 'Build momentum with 10 completed sparks.',
    },
    'Build 50 sparks': {
      'tr': '50 spark oluştur',
      'es': 'Construye 50 sparks',
      'de': '50 Sparks aufbauen',
      'en': 'Build 50 sparks',
    },
    'Keep showing up and reach 50 sparks.': {
      'tr': 'Gelmeye devam et ve 50 sparka ulaş.',
      'es': 'Sigue apareciendo y llega a 50 sparks.',
      'de': 'Bleib dran und erreiche 50 Sparks.',
      'en': 'Keep showing up and reach 50 sparks.',
    },
    'Complete 100 sparks': {
      'tr': '100 spark tamamla',
      'es': 'Completa 100 sparks',
      'de': '100 Sparks abschließen',
      'en': 'Complete 100 sparks',
    },
    'Turn consistency into a 100 spark streak of effort.': {
      'tr': 'Tutarlılığı 100 sparklık bir çabaya dönüştür.',
      'es': 'Convierte la constancia en una racha de 100 sparks.',
      'de': 'Verwandle Konstanz in eine 100-Spark-Serie.',
      'en': 'Turn consistency into a 100 spark streak of effort.',
    },
    'Keep rhythm for 3 days': {
      'tr': 'Ritmi 3 gün koru',
      'es': 'Mantén el ritmo 3 días',
      'de': 'Halte den Rhythmus 3 Tage',
      'en': 'Keep rhythm for 3 days',
    },
    'Show up three days in a row.': {
      'tr': 'Üç gün üst üste görün.',
      'es': 'Preséntate tres días seguidos.',
      'de': 'Sei drei Tage in Folge da.',
      'en': 'Show up three days in a row.',
    },
    'Hold a 7-day flow': {
      'tr': '7 günlük akışı koru',
      'es': 'Mantén un flujo de 7 días',
      'de': 'Halte einen 7-Tage-Flow',
      'en': 'Hold a 7-day flow',
    },
    'Keep your rhythm for seven days.': {
      'tr': 'Ritmini yedi gün koru.',
      'es': 'Mantén tu ritmo durante siete días.',
      'de': 'Halte deinen Rhythmus sieben Tage lang.',
      'en': 'Keep your rhythm for seven days.',
    },
    'Complete 10 Mind sparks': {
      'tr': '10 Zihin sparkı tamamla',
      'es': 'Completa 10 sparks de Mente',
      'de': '10 Geist-Sparks abschließen',
      'en': 'Complete 10 Mind sparks',
    },
    'Give your mind ten focused resets.': {
      'tr': 'Zihnine on odaklı reset ver.',
      'es': 'Dale a tu mente diez reinicios enfocados.',
      'de': 'Gib deinem Geist zehn fokussierte Resets.',
      'en': 'Give your mind ten focused resets.',
    },
    'Complete 10 Body sparks': {
      'tr': '10 Vücut sparkı tamamla',
      'es': 'Completa 10 sparks de Cuerpo',
      'de': '10 Körper-Sparks abschließen',
      'en': 'Complete 10 Body sparks',
    },
    'Move and recharge with ten body sparks.': {
      'tr': 'On vücut sparkı ile hareket et ve yenilen.',
      'es': 'Muévete y recárgate con diez sparks de cuerpo.',
      'de': 'Bewege dich und lade dich mit zehn Körper-Sparks auf.',
      'en': 'Move and recharge with ten body sparks.',
    },
    'Complete 10 Growth sparks': {
      'tr': '10 Gelişim sparkı tamamla',
      'es': 'Completa 10 sparks de Crecimiento',
      'de': '10 Wachstum-Sparks abschließen',
      'en': 'Complete 10 Growth sparks',
    },
    'Create progress with ten growth sparks.': {
      'tr': 'On gelişim sparkı ile ilerleme oluştur.',
      'es': 'Crea progreso con diez sparks de crecimiento.',
      'de': 'Erzeuge Fortschritt mit zehn Wachstum-Sparks.',
      'en': 'Create progress with ten growth sparks.',
    },
    'Complete 10 Calm sparks': {
      'tr': '10 Sakin sparkı tamamla',
      'es': 'Completa 10 sparks de Calma',
      'de': '10 Ruhe-Sparks abschließen',
      'en': 'Complete 10 Calm sparks',
    },
    'Protect calm moments with ten calm sparks.': {
      'tr': 'On sakin spark ile sakin anları koru.',
      'es': 'Protege momentos de calma con diez sparks calmados.',
      'de': 'Schütze ruhige Momente mit zehn Ruhe-Sparks.',
      'en': 'Protect calm moments with ten calm sparks.',
    },
    'Complete 10 Health sparks': {
      'tr': '10 Sağlık sparkı tamamla',
      'es': 'Completa 10 sparks de Salud',
      'de': '10 Gesundheits-Sparks abschließen',
      'en': 'Complete 10 Health sparks',
    },
    'Support your energy with ten health sparks.': {
      'tr': 'Enerjini on sağlık sparkı ile destekle.',
      'es': 'Apoya tu energía con diez sparks de salud.',
      'de': 'Unterstütze deine Energie mit zehn Gesundheits-Sparks.',
      'en': 'Support your energy with ten health sparks.',
    },
    'Your Stats': {
      'tr': 'İstatistiklerin',
      'es': 'Tus estadísticas',
      'de': 'Deine Statistiken',
      'en': 'Your Stats',
    },
    'Sparks lit': {
      'tr': 'Yakılan sparks',
      'es': 'Sparks encendidos',
      'de': 'Entfachte Sparks',
      'en': 'Sparks lit',
    },
    'Your rhythm': {
      'tr': 'Ritmin',
      'es': 'Tu ritmo',
      'de': 'Dein Rhythmus',
      'en': 'Your rhythm',
    },
    'day streak': {
      'tr': 'gün seri',
      'es': 'días de racha',
      'de': 'Tage Serie',
      'en': 'day streak',
    },
    'Favorite category': {
      'tr': 'Favori kategori',
      'es': 'Categoría favorita',
      'de': 'Lieblingskategorie',
      'en': 'Favorite category',
    },
    'This week': {
      'tr': 'Bu hafta',
      'es': 'Esta semana',
      'de': 'Diese Woche',
      'en': 'This week',
    },
    'sparks': {'tr': 'spark', 'es': 'sparks', 'de': 'Sparks', 'en': 'sparks'},
    'Weekly Activity': {
      'tr': 'Haftalık aktivite',
      'es': 'Actividad semanal',
      'de': 'Wöchentliche Aktivität',
      'en': 'Weekly Activity',
    },
    'Consistency': {
      'tr': 'Tutarlılık',
      'es': 'Constancia',
      'de': 'Konstanz',
      'en': 'Consistency',
    },
    'Mood Flow': {
      'tr': 'Duygu akışı',
      'es': 'Evolución del ánimo',
      'de': 'Stimmungsverlauf',
      'en': 'Mood Flow',
    },
    'No mood entries in the last 7 days.': {
      'tr': 'Son 7 gün için duygu kaydı yok.',
      'es': 'No hay registros de ánimo en los últimos 7 días.',
      'de': 'In den letzten 7 Tagen gibt es keine Stimmungseinträge.',
      'en': 'No mood entries in the last 7 days.',
    },
    'No activity this week yet. Start today!': {
      'tr': 'Bu hafta henüz etkinlik yok. Bugün başla!',
      'es': 'Aún no hay actividad esta semana. ¡Empieza hoy!',
      'de': 'Diese Woche gibt es noch keine Aktivität. Starte heute!',
      'en': 'No activity this week yet. Start today!',
    },
    'Build a streak to see your consistency.': {
      'tr': 'Tutarlılığını görmek için bir seri başlat.',
      'es': 'Crea una racha para ver tu constancia.',
      'de': 'Beginne eine Serie, um deine Regelmäßigkeit zu sehen.',
      'en': 'Build a streak to see your consistency.',
    },
    'Your latest achievement will appear here.': {
      'tr': 'Son başarın burada görünecek.',
      'es': 'Tu último logro aparecerá aquí.',
      'de': 'Dein letzter Erfolg wird hier angezeigt.',
      'en': 'Your latest achievement will appear here.',
    },
    'Personal Insights': {
      'tr': 'Kişisel içgörüler',
      'es': 'Insights personales',
      'de': 'Persönliche Einblicke',
      'en': 'Personal Insights',
    },
    'Category Focus': {
      'tr': 'Kategori odağı',
      'es': 'Enfoque por categoría',
      'de': 'Kategorie-Fokus',
      'en': 'Category Focus',
    },
    'Your patterns will appear here.': {
      'tr': 'Desenlerin burada görünecek.',
      'es': 'Tus patrones aparecerán aquí.',
      'de': 'Deine Muster werden hier erscheinen.',
      'en': 'Your patterns will appear here.',
    },
    'Recent Win': {
      'tr': 'Son kazanım',
      'es': 'Última victoria',
      'de': 'Letzter Erfolg',
      'en': 'Recent Win',
    },
    'Badges': {
      'tr': 'Rozetler',
      'es': 'Insignias',
      'de': 'Abzeichen',
      'en': 'Badges',
    },
    'Your first milestone is closer than you think.': {
      'tr': 'İlk kilometre taşın sandığından daha yakın.',
      'es': 'Tu primer hito está más cerca de lo que crees.',
      'de': 'Dein erster Meilenstein ist näher, als du denkst.',
      'en': 'Your first milestone is closer than you think.',
    },
    'Weekly progress': {
      'tr': 'Haftalık ilerleme',
      'es': 'Progreso semanal',
      'de': 'Wöchentlicher Fortschritt',
      'en': 'Weekly progress',
    },
    'Personal Insights locked': {
      'tr': 'Kişisel içgörüler kilitli',
      'es': 'Insights personales bloqueados',
      'de': 'Persönliche Einblicke gesperrt',
      'en': 'Personal Insights locked',
    },
    'Reach Level {level} to unlock this module.': {
      'tr': 'Bu modülü açmak için Seviye {level}\'e ulaş.',
      'es': 'Alcanza el nivel {level} para desbloquear este módulo.',
      'de': 'Erreiche Level {level}, um dieses Modul freizuschalten.',
      'en': 'Reach Level {level} to unlock this module.',
    },
    'First spark': {
      'tr': 'İlk spark',
      'es': 'Primer spark',
      'de': 'Erster Spark',
      'en': 'First spark',
    },
    '3-day rhythm': {
      'tr': '3 günlük ritim',
      'es': 'Ritmo de 3 días',
      'de': '3-Tage-Rhythmus',
      'en': '3-day rhythm',
    },
    '10 sparks': {
      'tr': '10 spark',
      'es': '10 sparks',
      'de': '10 Sparks',
      'en': '10 sparks',
    },
    'Momentum': {
      'tr': 'Momentum',
      'es': 'Impulso',
      'de': 'Momentum',
      'en': 'Momentum',
    },
    'Morning': {'tr': 'Sabah', 'es': 'Mañana', 'de': 'Morgen', 'en': 'Morning'},
    'Afternoon': {
      'tr': 'Öğleden sonra',
      'es': 'Tarde',
      'de': 'Nachmittag',
      'en': 'Afternoon',
    },
    'Evening': {'tr': 'Akşam', 'es': 'Noche', 'de': 'Abend', 'en': 'Evening'},
    'Night': {'tr': 'Gece', 'es': 'Noche', 'de': 'Nacht', 'en': 'Night'},
    'Mind': {'tr': 'Zihin', 'es': 'Mente', 'de': 'Geist', 'en': 'Mind'},
    'Body': {'tr': 'Vücut', 'es': 'Cuerpo', 'de': 'Körper', 'en': 'Body'},
    'Growth': {
      'tr': 'Gelişim',
      'es': 'Crecimiento',
      'de': 'Wachstum',
      'en': 'Growth',
    },
    'Calm': {'tr': 'Sakin', 'es': 'Calma', 'de': 'Ruhe', 'en': 'Calm'},
    'Health': {
      'tr': 'Sağlık',
      'es': 'Salud',
      'de': 'Gesundheit',
      'en': 'Health',
    },
    'Complete more sparks to unlock personal insights.': {
      'tr': 'Kişisel içgörüleri açmak için daha fazla spark tamamla.',
      'es': 'Completa más sparks para desbloquear insights personales.',
      'de': 'Schließe mehr Sparks ab, um persönliche Einblicke freizuschalten.',
      'en': 'Complete more sparks to unlock personal insights.',
    },
    'Best completion time': {
      'tr': 'En iyi tamamlama zamanı',
      'es': 'Mejor hora para completar',
      'de': 'Beste Abschlusszeit',
      'en': 'Best completion time',
    },
    'We need a few more completions to detect your peak hour.': {
      'tr': 'En verimli saatini bulmak için birkaç tamamlama daha gerekiyor.',
      'es':
          'Necesitamos algunas completaciones más para detectar tu hora pico.',
      'de':
          'Wir brauchen noch ein paar Abschlüsse, um deine Spitzenzeit zu erkennen.',
      'en': 'We need a few more completions to detect your peak hour.',
    },
    'Skip': {'tr': 'Geç', 'es': 'Saltar', 'de': 'Überspringen', 'en': 'Skip'},
    'Continue': {
      'tr': 'Devam et',
      'es': 'Continuar',
      'de': 'Weiter',
      'en': 'Continue',
    },
    'Pause timer': {
      'tr': 'Duraklat',
      'es': 'Pausar temporizador',
      'de': 'Timer pausieren',
      'en': 'Pause timer',
    },
    'Resume timer': {
      'tr': 'Devam et',
      'es': 'Reanudar temporizador',
      'de': 'Timer fortsetzen',
      'en': 'Resume timer',
    },
    'Stop timer': {
      'tr': 'Sayacı durdur',
      'es': 'Detener temporizador',
      'de': 'Timer stoppen',
      'en': 'Stop timer',
    },
    'Leave focus session?': {
      'tr': 'Odak oturumundan çıkılsın mı?',
      'es': '¿Salir de la sesión de concentración?',
      'de': 'Fokussitzung verlassen?',
      'en': 'Leave focus session?',
    },
    'Task saved, but daily tasks could not be refreshed.': {
      'tr': 'Görev kaydedildi ancak günlük görevler yenilenemedi.',
      'es': 'La tarea se guardó, pero no se pudieron actualizar las tareas diarias.',
      'de':
          'Die Aufgabe wurde gespeichert, aber die täglichen Aufgaben konnten nicht aktualisiert werden.',
      'en': 'Task saved, but daily tasks could not be refreshed.',
    },
    'Completion could not be fully saved. Some progress may already be recorded.': {
      'tr':
          'Tamamlama bütünüyle kaydedilemedi. İlerlemenin bir kısmı kaydedilmiş olabilir.',
      'es':
          'No se pudo guardar la finalización por completo. Es posible que parte del progreso ya se haya guardado.',
      'de':
          'Der Abschluss konnte nicht vollständig gespeichert werden. Ein Teil des Fortschritts ist möglicherweise bereits gespeichert.',
      'en':
          'Completion could not be fully saved. Some progress may already be recorded.',
    },
    'Daily tasks could not be refreshed. Please try again.': {
      'tr': 'Günlük görevler yenilenemedi. Lütfen tekrar dene.',
      'es': 'No se pudieron actualizar las tareas diarias. Inténtalo de nuevo.',
      'de':
          'Die täglichen Aufgaben konnten nicht aktualisiert werden. Bitte versuche es erneut.',
      'en': 'Daily tasks could not be refreshed. Please try again.',
    },
    'This session belongs to a different day and was not counted today.': {
      'tr':
          'Bu oturum farklı bir güne ait olduğu için bugünün ilerlemesine eklenmedi.',
      'es': 'Esta sesión pertenece a otro día y no se ha contado hoy.',
      'de':
          'Diese Sitzung gehört zu einem anderen Tag und wurde heute nicht gezählt.',
      'en':
          'This session belongs to a different day and was not counted today.',
    },
    'Your timer will pause. You can resume this task today.': {
      'tr':
          'Sayaç duraklatılacak. Bugün bu göreve kaldığın yerden devam edebilirsin.',
      'es': 'El temporizador se pausará. Puedes retomar esta tarea hoy.',
      'de':
          'Der Timer wird pausiert. Du kannst diese Aufgabe heute fortsetzen.',
      'en': 'Your timer will pause. You can resume this task today.',
    },
    'Leaving will save the finished timer, but will not complete the task.': {
      'tr': 'Biten sayaç kaydedilecek; görev tamamlanmış sayılmayacak.',
      'es':
          'Se guardará el temporizador terminado, pero no se completará la tarea.',
      'de':
          'Der abgelaufene Timer wird gespeichert. Die Aufgabe wird nicht abgeschlossen.',
      'en':
          'Leaving will save the finished timer, but will not complete the task.',
    },
    'Leave session': {
      'tr': 'Oturumdan çık',
      'es': 'Salir de la sesión',
      'de': 'Sitzung verlassen',
      'en': 'Leave session',
    },
    'This session belongs to an earlier day. Leaving will not complete the task or carry this session into today.': {
      'tr':
          'Bu oturum önceki bir güne ait. Çıkış yapmak görevi tamamlamaz ve oturumu bugüne taşımaz.',
      'es':
          'Esta sesión pertenece a un día anterior. Salir no completará la tarea ni trasladará la sesión a hoy.',
      'de':
          'Diese Sitzung gehört zu einem früheren Tag. Beim Verlassen wird die Aufgabe weder abgeschlossen noch die Sitzung auf heute übertragen.',
      'en':
          'This session belongs to an earlier day. Leaving will not complete the task or carry this session into today.',
    },
    'Complete task': {
      'tr': 'Görevi tamamla',
      'es': 'Completar tarea',
      'de': 'Aufgabe abschließen',
      'en': 'Complete task',
    },
    'Finish early': {
      'tr': 'Erken tamamla',
      'es': 'Completar antes',
      'de': 'Vorzeitig abschließen',
      'en': 'Complete early',
    },
    'Return to session': {
      'tr': 'Oturuma dön',
      'es': 'Volver a la sesión',
      'de': 'Zur Sitzung zurück',
      'en': 'Return to session',
    },
    'Ambient Sound': {
      'tr': 'Ortam sesi',
      'es': 'Sonido ambiente',
      'de': 'Hintergrundklänge',
      'en': 'Ambient sound',
    },
    'Rain': {'tr': 'Yağmur', 'es': 'Lluvia', 'de': 'Regen', 'en': 'Rain'},
    'Cafe': {'tr': 'Kafe', 'es': 'Cafetería', 'de': 'Café', 'en': 'Café'},
    'Ocean': {
      'tr': 'Okyanus',
      'es': 'Océano',
      'de': 'Meeresrauschen',
      'en': 'Ocean',
    },
    'Ambient sound could not be played. Please try again.': {
      'tr': 'Ortam sesi çalınamadı. Lütfen tekrar dene.',
      'es': 'No se pudo reproducir el sonido ambiente. Inténtalo de nuevo.',
      'de':
          'Der Hintergrundklang konnte nicht abgespielt werden. Bitte versuche es erneut.',
      'en': 'Ambient sound could not be played. Please try again.',
    },
    'Timer finished for {task}. Complete the task to record it.': {
      'tr': '{task} için süre doldu. Kaydetmek için görevi tamamla.',
      'es':
          'El temporizador de {task} terminó. Completa la tarea para registrarla.',
      'de':
          'Der Timer für {task} ist abgelaufen. Schließe die Aufgabe ab, um sie zu erfassen.',
      'en': 'Timer finished for {task}. Complete the task to record it.',
    },
    'All done for today': {
      'tr': 'Bugünün görevleri tamamlandı',
      'es': 'Todo listo por hoy',
      'de': 'Für heute alles erledigt',
      'en': 'All done for today',
    },
    "You're set for today.": {
      'tr': 'Bugünlük bu kadar.',
      'es': 'Por hoy ya está.',
      'de': 'Für heute hast du es geschafft.',
      'en': "You're set for today.",
    },
    'Daily goal completed': {
      'tr': 'Günlük hedef tamamlandı',
      'es': 'Objetivo diario completado',
      'de': 'Tagesziel erreicht',
      'en': 'Daily goal completed',
    },
    'See you tomorrow.': {
      'tr': 'Yarın görüşürüz.',
      'es': 'Hasta mañana.',
      'de': 'Bis morgen.',
      'en': 'See you tomorrow.',
    },
    'View progress': {
      'tr': 'İlerlemeyi gör',
      'es': 'Ver progreso',
      'de': 'Fortschritt ansehen',
      'en': 'View progress',
    },
    'Supports your weekly {category} goal.': {
      'tr': 'Haftalık {category} hedefini destekler.',
      'es': 'Apoya tu objetivo semanal de {category}.',
      'de': 'Unterstützt dein Wochenziel für {category}.',
      'en': 'Supports your weekly {category} goal.',
    },
    'A quick {duration} task at your pace.': {
      'tr': 'Senin hızında, {duration} süren kısa bir görev.',
      'es': 'Una tarea breve de {duration} a tu ritmo.',
      'de': 'Eine kurze Aufgabe von {duration} in deinem Tempo.',
      'en': 'A quick {duration} task at your pace.',
    },
    'Category streak milestone: {category}, {count}': {
      'tr': '✨ {category}: {count} günlük seri! ✨',
      'es': '✨ {category}: ¡racha de {count} días! ✨',
      'de': '✨ {category}: {count} Tage in Folge! ✨',
      'en': '✨ {category}: {count}-day streak! ✨',
    },
    'Session could not be saved. Please try again.': {
      'tr': 'Oturum kaydedilemedi. Lütfen tekrar dene.',
      'es': 'No se pudo guardar la sesión. Inténtalo de nuevo.',
      'de':
          'Die Sitzung konnte nicht gespeichert werden. Bitte versuche es erneut.',
      'en': 'Session could not be saved. Please try again.',
    },
    'Get started': {
      'tr': 'Başla',
      'es': 'Comenzar',
      'de': 'Loslegen',
      'en': 'Get started',
    },
    'Daily Momentum': {
      'tr': 'Günlük momentum',
      'es': 'Impulso diario',
      'de': 'Tägliches Momentum',
      'en': 'Daily Momentum',
    },
    'Small actions. Real change.': {
      'tr': 'Küçük adımlar. Gerçek değişim.',
      'es': 'Pequeñas acciones. Cambio real.',
      'de': 'Kleine Schritte. Echter Wandel.',
      'en': 'Small actions. Real change.',
    },
    '3 quick tasks a day to build momentum.': {
      'tr': 'Momentum kurmak için günde 3 kısa görev.',
      'es': '3 tareas rápidas al día para crear impulso.',
      'de': '3 kurze Aufgaben pro Tag, um Momentum aufzubauen.',
      'en': '3 quick tasks a day to build momentum.',
    },
    '3 focused tasks': {
      'tr': '3 odaklı görev',
      'es': '3 tareas enfocadas',
      'de': '3 fokussierte Aufgaben',
      'en': '3 focused tasks',
    },
    'Streak + XP motivation': {
      'tr': 'Seri + XP motivasyonu',
      'es': 'Motivación con racha + XP',
      'de': 'Serien- und XP-Motivation',
      'en': 'Streak + XP motivation',
    },
    'Quick daily wins': {
      'tr': 'Hızlı günlük kazanımlar',
      'es': 'Pequeñas victorias diarias',
      'de': 'Schnelle tägliche Erfolge',
      'en': 'Quick daily wins',
    },
    'Focus Engine': {
      'tr': 'Odak motoru',
      'es': 'Motor de enfoque',
      'de': 'Fokusmotor',
      'en': 'Focus Engine',
    },
    'Build your daily rhythm': {
      'tr': 'Günlük ritmini kur',
      'es': 'Construye tu ritmo diario',
      'de': 'Baue deinen Tagesrhythmus auf',
      'en': 'Build your daily rhythm',
    },
    'A few minutes a day is enough to keep moving forward.': {
      'tr': 'İlerlemeyi sürdürmek için günde birkaç dakika yeter.',
      'es': 'Unos minutos al día bastan para seguir avanzando.',
      'de': 'Ein paar Minuten am Tag reichen, um weiterzukommen.',
      'en': 'A few minutes a day is enough to keep moving forward.',
    },
    'Stay focused for a few minutes': {
      'tr': 'Birkaç dakika odakta kal',
      'es': 'Mantén el foco unos minutos',
      'de': 'Bleib ein paar Minuten fokussiert',
      'en': 'Stay focused for a few minutes',
    },
    'See your progress grow daily': {
      'tr': 'İlerlemeni her gün büyürken gör',
      'es': 'Mira cómo tu progreso crece cada día',
      'de': 'Sieh, wie dein Fortschritt täglich wächst',
      'en': 'See your progress grow daily',
    },
    'Keep your routine on track': {
      'tr': 'Rutinini rayında tut',
      'es': 'Mantén tu rutina en camino',
      'de': 'Halte deine Routine im Takt',
      'en': 'Keep your routine on track',
    },
    'Progress Clarity': {
      'tr': 'İlerleme netliği',
      'es': 'Claridad del progreso',
      'de': 'Klarer Fortschritt',
      'en': 'Progress Clarity',
    },
    'Watch your momentum grow': {
      'tr': 'Momentumunun büyümesini izle',
      'es': 'Mira crecer tu impulso',
      'de': 'Sieh dein Momentum wachsen',
      'en': 'Watch your momentum grow',
    },
    'Small actions add up faster than you think.': {
      'tr': 'Küçük adımlar sandığından daha hızlı birikir.',
      'es': 'Las pequeñas acciones suman más rápido de lo que crees.',
      'de': 'Kleine Schritte summieren sich schneller, als du denkst.',
      'en': 'Small actions add up faster than you think.',
    },
    'Notice your consistency build': {
      'tr': 'Tutarlılığının oluştuğunu fark et',
      'es': 'Nota cómo se construye tu constancia',
      'de': 'Spüre, wie deine Konstanz entsteht',
      'en': 'Notice your consistency build',
    },
    'Feel the progress over time': {
      'tr': 'Zamanla ilerlemeyi hisset',
      'es': 'Siente el progreso con el tiempo',
      'de': 'Spüre den Fortschritt mit der Zeit',
      'en': 'Feel the progress over time',
    },
    'Turn effort into momentum': {
      'tr': 'Çabayı momentuma dönüştür',
      'es': 'Convierte el esfuerzo en impulso',
      'de': 'Verwandle Einsatz in Momentum',
      'en': 'Turn effort into momentum',
    },
    'Suggested for you': {
      'tr': 'Senin için önerildi',
      'es': 'Sugerido para ti',
      'de': 'Für dich empfohlen',
      'en': 'Suggested for you',
    },
    '1 quick action': {
      'tr': '1 hızlı aksiyon',
      'es': '1 acción rápida',
      'de': '1 schnelle Aktion',
      'en': '1 quick action',
    },
    'No setup needed': {
      'tr': 'Kurulum gerektirmez',
      'es': 'No requiere preparación',
      'de': 'Keine Vorbereitung nötig',
      'en': 'No setup needed',
    },
    'Store not available': {
      'tr': 'Mağaza kullanılamıyor',
      'es': 'Tienda no disponible',
      'de': 'Store nicht verfügbar',
      'en': 'Store not available',
    },
    'Please try again later.': {
      'tr': 'Lütfen daha sonra tekrar dene.',
      'es': 'Inténtalo de nuevo más tarde.',
      'de': 'Bitte versuche es später erneut.',
      'en': 'Please try again later.',
    },
    'No subscriptions found': {
      'tr': 'Abonelik bulunamadı',
      'es': 'No se encontraron suscripciones',
      'de': 'Keine Abonnements gefunden',
      'en': 'No subscriptions found',
    },
    'Create subscriptions in Play Console.': {
      'tr': 'Play Console içinde abonelik oluştur.',
      'es': 'Crea suscripciones en Play Console.',
      'de': 'Erstelle Abos in der Play Console.',
      'en': 'Create subscriptions in Play Console.',
    },
    'Go Premium': {
      'tr': 'Premium’a geç',
      'es': 'Hazte Premium',
      'de': 'Premium holen',
      'en': 'Go Premium',
    },
    'Monthly or yearly auto-renewing subscription.': {
      'tr': 'Aylık veya yıllık otomatik yenilenen abonelik.',
      'es': 'Suscripción mensual o anual con renovación automática.',
      'de': 'Monatliches oder jährliches Abo mit automatischer Verlängerung.',
      'en': 'Monthly or yearly auto-renewing subscription.',
    },
    'Unlimited tasks': {
      'tr': 'Sınırsız görev',
      'es': 'Tareas ilimitadas',
      'de': 'Unbegrenzte Aufgaben',
      'en': 'Unlimited tasks',
    },
    'No ads': {
      'tr': 'Reklamsız',
      'es': 'Sin anuncios',
      'de': 'Keine Werbung',
      'en': 'No ads',
    },
    'AI tasks': {
      'tr': 'Yapay zeka görevleri',
      'es': 'Tareas con IA',
      'de': 'KI-Aufgaben',
      'en': 'AI tasks',
    },
    'Restore purchases': {
      'tr': 'Satın alımları geri yükle',
      'es': 'Restaurar compras',
      'de': 'Käufe wiederherstellen',
      'en': 'Restore purchases',
    },
    'Cancel anytime in Google Play > Payments & subscriptions.': {
      'tr':
          'İstediğin zaman Google Play > Ödemeler ve abonelikler kısmından iptal et.',
      'es': 'Cancela cuando quieras en Google Play > Pagos y suscripciones.',
      'de': 'Jederzeit in Google Play > Zahlungen und Abos kündbar.',
      'en': 'Cancel anytime in Google Play > Payments & subscriptions.',
    },
    'By subscribing, you authorize recurring charges based on the plan you choose. Any trial or intro offer is shown before purchase confirmation.': {
      'tr':
          'Abone olarak seçtiğin plana göre yinelenen ücretleri onaylamış olursun. Varsa deneme veya tanıtım teklifi satın alma onayından önce gösterilir.',
      'es':
          'Al suscribirte, autorizas cobros recurrentes según el plan que elijas. Cualquier prueba u oferta se mostrará antes de confirmar la compra.',
      'de':
          'Mit dem Abo autorisierst du wiederkehrende Zahlungen gemäß dem gewählten Plan. Eine Probe- oder Einführungsaktion wird vor dem Kauf angezeigt.',
      'en':
          'By subscribing, you authorize recurring charges based on the plan you choose. Any trial or intro offer is shown before purchase confirmation.',
    },
    'Billed yearly, auto-renews every year.': {
      'tr': 'Yıllık faturalandırılır, her yıl otomatik yenilenir.',
      'es': 'Se cobra anualmente y se renueva cada año.',
      'de': 'Jährliche Abrechnung, verlängert sich jedes Jahr automatisch.',
      'en': 'Billed yearly, auto-renews every year.',
    },
    'Billed monthly, auto-renews every month.': {
      'tr': 'Aylık faturalandırılır, her ay otomatik yenilenir.',
      'es': 'Se cobra mensualmente y se renueva cada mes.',
      'de': 'Monatliche Abrechnung, verlängert sich jeden Monat automatisch.',
      'en': 'Billed monthly, auto-renews every month.',
    },
    'Recurring subscription, auto-renews until canceled.': {
      'tr': 'Yinelenen abonelik, iptal edilene kadar otomatik yenilenir.',
      'es': 'Suscripción recurrente, se renueva hasta que se cancele.',
      'de':
          'Wiederkehrendes Abo, verlängert sich bis zur Kündigung automatisch.',
      'en': 'Recurring subscription, auto-renews until canceled.',
    },
    'Best value': {
      'tr': 'En iyi değer',
      'es': 'Mejor valor',
      'de': 'Bestes Angebot',
      'en': 'Best value',
    },
    'Boost center': {
      'tr': 'Destek merkezi',
      'es': 'Centro de impulso',
      'de': 'Boost-Zentrale',
      'en': 'Boost center',
    },
    'If you want a little extra support today.': {
      'tr': 'Bugün biraz ekstra desteğe ihtiyacın varsa.',
      'es': 'Si hoy quieres un poco de apoyo extra.',
      'de': 'Falls du heute etwas extra Unterstützung brauchst.',
      'en': 'If you want a little extra support today.',
    },
    'Long-term support': {
      'tr': 'Uzun vadeli destek',
      'es': 'Apoyo a largo plazo',
      'de': 'Langfristige Unterstützung',
      'en': 'Long-term support',
    },
    'Today boosts': {
      'tr': 'Bugünkü destekler',
      'es': 'Impulsos de hoy',
      'de': 'Heutige Boosts',
      'en': 'Today boosts',
    },
    'Short unlocks for now': {
      'tr': 'Şimdilik kısa açılımlar',
      'es': 'Desbloqueos cortos por ahora',
      'de': 'Kurzzeitige Freischaltungen',
      'en': 'Short unlocks for now',
    },
    '30 min Premium': {
      'tr': '30 dk Premium',
      'es': '30 min Premium',
      'de': '30 Min Premium',
      'en': '30 min Premium',
    },
    'Temporary premium access.': {
      'tr': 'Geçici premium erişim.',
      'es': 'Acceso premium temporal.',
      'de': 'Vorübergehender Premium-Zugang.',
      'en': 'Temporary premium access.',
    },
    'Active now': {
      'tr': 'Şimdi aktif',
      'es': 'Activo ahora',
      'de': 'Jetzt aktiv',
      'en': 'Active now',
    },
    'Preparing ad...': {
      'tr': 'Reklam hazırlanıyor...',
      'es': 'Preparando anuncio...',
      'de': 'Werbung wird vorbereitet...',
      'en': 'Preparing ad...',
    },
    'Unlock by watching a short ad': {
      'tr': 'Kısa bir reklam izleyerek aç',
      'es': 'Desbloquea viendo un anuncio corto',
      'de': 'Durch kurzes Ansehen einer Werbung freischalten',
      'en': 'Unlock by watching a short ad',
    },
    'No ads for 1 day': {
      'tr': '1 gün reklamsız',
      'es': 'Sin anuncios por 1 día',
      'de': '1 Tag ohne Werbung',
      'en': 'No ads for 1 day',
    },
    'Ad-free until tomorrow.': {
      'tr': 'Yarına kadar reklamsız.',
      'es': 'Sin anuncios hasta mañana.',
      'de': 'Werbefrei bis morgen.',
      'en': 'Ad-free until tomorrow.',
    },
    'Need a little help today?': {
      'tr': 'Bugün biraz desteğe ihtiyacın var mı?',
      'es': '¿Necesitas un poco de ayuda hoy?',
      'de': 'Brauchst du heute etwas Hilfe?',
      'en': 'Need a little help today?',
    },
    'Optional support tools': {
      'tr': 'İsteğe bağlı destek araçları',
      'es': 'Herramientas opcionales de apoyo',
      'de': 'Optionale Unterstützung',
      'en': 'Optional support tools',
    },
    'Get one extra task': {
      'tr': '1 ekstra görev al',
      'es': 'Obtén una tarea extra',
      'de': 'Eine Extra-Aufgabe holen',
      'en': 'Get one extra task',
    },
    'Recover streak': {
      'tr': 'Seriyi kurtar',
      'es': 'Recuperar racha',
      'de': 'Serie retten',
      'en': 'Recover streak',
    },
    'Premium plan': {
      'tr': 'Premium plan',
      'es': 'Plan Premium',
      'de': 'Premium-Plan',
      'en': 'Premium plan',
    },
    'Auto-renewing monthly/yearly subscription.': {
      'tr': 'Aylık/yıllık otomatik yenilenen abonelik.',
      'es': 'Suscripción mensual/anual con renovación automática.',
      'de': 'Monatliches/jährliches Abo mit automatischer Verlängerung.',
      'en': 'Auto-renewing monthly/yearly subscription.',
    },
    'Manage': {
      'tr': 'Yönet',
      'es': 'Gestionar',
      'de': 'Verwalten',
      'en': 'Manage',
    },
    'See plans': {
      'tr': 'Planları gör',
      'es': 'Ver planes',
      'de': 'Pläne ansehen',
      'en': 'See plans',
    },
    "Let's reset your day.": {
      'tr': 'Gününü yeniden dengeleyelim.',
      'es': 'Reiniciemos tu día.',
      'de': 'Lass uns deinen Tag neu ausrichten.',
      'en': "Let's reset your day.",
    },
    "Pick what you need. We'll handle the rest.": {
      'tr': 'Neye ihtiyacın olduğunu seç. Kalanını biz hallederiz.',
      'es': 'Elige lo que necesitas. Nosotros nos encargamos del resto.',
      'de': 'Wähle, was du brauchst. Den Rest übernehmen wir.',
      'en': "Pick what you need. We'll handle the rest.",
    },
    'Close': {'tr': 'Kapat', 'es': 'Cerrar', 'de': 'Schließen', 'en': 'Close'},
    'Feeling stressed': {
      'tr': 'Stresli misin',
      'es': '¿Te sientes estresado?',
      'de': 'Fühlst du dich gestresst?',
      'en': 'Feeling stressed',
    },
    'Slow down. 2 minutes is enough.': {
      'tr': 'Yavaşla. 2 dakika yeter.',
      'es': 'Baja el ritmo. 2 minutos bastan.',
      'de': 'Langsamer. 2 Minuten reichen.',
      'en': 'Slow down. 2 minutes is enough.',
    },
    '2-minute breathing reset': {
      'tr': '2 dakikalık nefes reseti',
      'es': 'Reinicio de respiración de 2 minutos',
      'de': '2-Minuten-Atemreset',
      'en': '2-minute breathing reset',
    },
    'Low energy': {
      'tr': 'Enerji düşük',
      'es': 'Baja energía',
      'de': 'Wenig Energie',
      'en': 'Low energy',
    },
    "Let's wake your brain up.": {
      'tr': 'Zihnini biraz uyandıralım.',
      'es': 'Vamos a despertar tu mente.',
      'de': 'Lass uns dein Gehirn aufwecken.',
      'en': "Let's wake your brain up.",
    },
    '2-minute energy reset': {
      'tr': '2 dakikalık enerji reseti',
      'es': 'Reinicio de energía de 2 minutos',
      'de': '2-Minuten-Energiereset',
      'en': '2-minute energy reset',
    },
    'Need focus': {
      'tr': 'Odağa ihtiyacın var',
      'es': 'Necesitas enfoque',
      'de': 'Brauchst du Fokus',
      'en': 'Need focus',
    },
    'One small win. Ready?': {
      'tr': 'Bir küçük kazanım. Hazır mısın?',
      'es': 'Una pequeña victoria. ¿Listo?',
      'de': 'Ein kleiner Erfolg. Bereit?',
      'en': 'One small win. Ready?',
    },
    '2-minute focus reset': {
      'tr': '2 dakikalık odak reseti',
      'es': 'Reinicio de foco de 2 minutos',
      'de': '2-Minuten-Fokusreset',
      'en': '2-minute focus reset',
    },
    'Maybe later': {
      'tr': 'Belki sonra',
      'es': 'Quizá después',
      'de': 'Vielleicht später',
      'en': 'Maybe later',
    },
    'Start with one spark.': {
      'tr': 'Bir spark ile başla.',
      'es': 'Empieza con un spark.',
      'de': 'Starte mit einem Spark.',
      'en': 'Start with one spark.',
    },
    'Pick a pace that feels sustainable.': {
      'tr': 'Sürdürülebilir gelen bir tempo seç.',
      'es': 'Elige un ritmo que se sienta sostenible.',
      'de': 'Wähle ein Tempo, das nachhaltig wirkt.',
      'en': 'Pick a pace that feels sustainable.',
    },
    'A light week. Keep it easy.': {
      'tr': 'Hafif bir hafta. Rahat tut.',
      'es': 'Una semana ligera. Mantenlo fácil.',
      'de': 'Eine leichte Woche. Halte es locker.',
      'en': 'A light week. Keep it easy.',
    },
    '{count} sparks planned': {
      'tr': '{count} spark planlandı',
      'es': '{count} sparks planificados',
      'de': '{count} Sparks geplant',
      'en': '{count} sparks planned',
    },
    'Perfect balance': {
      'tr': 'Mükemmel denge',
      'es': 'Equilibrio perfecto',
      'de': 'Perfekte Balance',
      'en': 'Perfect balance',
    },
    'Steady momentum': {
      'tr': 'Dengeli momentum',
      'es': 'Impulso constante',
      'de': 'Stetiges Momentum',
      'en': 'Steady momentum',
    },
    'Strong week ahead': {
      'tr': 'Güçlü bir hafta geliyor',
      'es': 'Se viene una semana fuerte',
      'de': 'Eine starke Woche steht bevor',
      'en': 'Strong week ahead',
    },
    'Ambitious week. Pace yourself.': {
      'tr': 'İddialı bir hafta. Temponu koru.',
      'es': 'Semana ambiciosa. Dosifícate.',
      'de': 'Ambitionierte Woche. Pace dich.',
      'en': 'Ambitious week. Pace yourself.',
    },
    'Plan Your Week': {
      'tr': 'Haftanı planla',
      'es': 'Planifica tu semana',
      'de': 'Plane deine Woche',
      'en': 'Plan Your Week',
    },
    'Set your goals for this week': {
      'tr': 'Bu hafta için hedeflerini belirle',
      'es': 'Define tus objetivos para esta semana',
      'de': 'Setze deine Ziele für diese Woche',
      'en': 'Set your goals for this week',
    },
    'Not now': {
      'tr': 'Şimdi değil',
      'es': 'Ahora no',
      'de': 'Jetzt nicht',
      'en': 'Not now',
    },
    'Start this week': {
      'tr': 'Bu haftaya başla',
      'es': 'Empieza esta semana',
      'de': 'Starte diese Woche',
      'en': 'Start this week',
    },
    'Light': {'tr': 'Hafif', 'es': 'Ligero', 'de': 'Leicht', 'en': 'Light'},
    'Stronger': {
      'tr': 'Daha güçlü',
      'es': 'Más fuerte',
      'de': 'Stärker',
      'en': 'Stronger',
    },
    'Enter a task title.': {
      'tr': 'Bir görev başlığı gir.',
      'es': 'Introduce un título de tarea.',
      'de': 'Gib einen Aufgabentitel ein.',
      'en': 'Enter a task title.',
    },
    'Create a task': {
      'tr': 'Bir görev oluştur',
      'es': 'Crear una tarea',
      'de': 'Eine Aufgabe erstellen',
      'en': 'Create a task',
    },
    'Small wins -> Big change.': {
      'tr': 'Küçük kazanımlar -> Büyük değişim.',
      'es': 'Pequeñas victorias -> Gran cambio.',
      'de': 'Kleine Siege -> Große Veränderung.',
      'en': 'Small wins -> Big change.',
    },
    'What do you want to improve today?': {
      'tr': 'Bugün neyi iyileştirmek istiyorsun?',
      'es': '¿Qué quieres mejorar hoy?',
      'de': 'Was möchtest du heute verbessern?',
      'en': 'What do you want to improve today?',
    },
    'How challenging?': {
      'tr': 'Ne kadar zor?',
      'es': '¿Qué tan desafiante?',
      'de': 'Wie anspruchsvoll?',
      'en': 'How challenging?',
    },
    'Chill': {'tr': 'Rahat', 'es': 'Suave', 'de': 'Locker', 'en': 'Chill'},
    'Focus': {'tr': 'Odak', 'es': 'Enfoque', 'de': 'Fokus', 'en': 'Focus'},
    'Beast': {'tr': 'Güçlü', 'es': 'Bestia', 'de': 'Beast', 'en': 'Beast'},
    'Task Packs': {
      'tr': 'Görev paketleri',
      'es': 'Paquetes de tareas',
      'de': 'Aufgabenpakete',
      'en': 'Task Packs',
    },
    'Focus, Sleep, Stress packs in one tap.': {
      'tr': 'Odak, uyku ve stres paketleri tek dokunuşta.',
      'es': 'Paquetes de enfoque, sueño y estrés en un toque.',
      'de': 'Fokus-, Schlaf- und Stresspakete mit einem Tippen.',
      'en': 'Focus, Sleep, Stress packs in one tap.',
    },
    'Focus Pack': {
      'tr': 'Odak paketi',
      'es': 'Paquete de enfoque',
      'de': 'Fokuspaket',
      'en': 'Focus Pack',
    },
    'Sleep Pack': {
      'tr': 'Uyku paketi',
      'es': 'Paquete de sueño',
      'de': 'Schlafpaket',
      'en': 'Sleep Pack',
    },
    'Stress Pack': {
      'tr': 'Stres paketi',
      'es': 'Paquete de estrés',
      'de': 'Stresspaket',
      'en': 'Stress Pack',
    },
    'Creator Packs': {
      'tr': 'Üretici paketleri',
      'es': 'Paquetes de creadores',
      'de': 'Creator-Pakete',
      'en': 'Creator Packs',
    },
    'Discover, rate, and save creator-made packs.': {
      'tr': 'Üretici paketlerini keşfet, puanla ve kaydet.',
      'es': 'Descubre, puntúa y guarda paquetes creados por otros.',
      'de': 'Entdecke, bewerte und speichere Creator-Pakete.',
      'en': 'Discover, rate, and save creator-made packs.',
    },
    'Popular': {
      'tr': 'Popüler',
      'es': 'Popular',
      'de': 'Beliebt',
      'en': 'Popular',
    },
    'New': {'tr': 'Yeni', 'es': 'Nuevo', 'de': 'Neu', 'en': 'New'},
    'For you': {
      'tr': 'Senin için',
      'es': 'Para ti',
      'de': 'Für dich',
      'en': 'For you',
    },
    'Try Premium': {
      'tr': 'Premium’u dene',
      'es': 'Prueba Premium',
      'de': 'Premium testen',
      'en': 'Try Premium',
    },
    'AI mood tasks are Premium only.': {
      'tr': 'Yapay zeka ruh hali görevleri yalnızca Premium’da.',
      'es': 'Las tareas de ánimo con IA son solo para Premium.',
      'de': 'KI-Stimmungsaufgaben sind nur für Premium verfügbar.',
      'en': 'AI mood tasks are Premium only.',
    },
    'Example sparks': {
      'tr': 'Örnek sparks',
      'es': 'Sparks de ejemplo',
      'de': 'Beispiel-Sparks',
      'en': 'Example sparks',
    },
    'How long will it take?': {
      'tr': 'Ne kadar sürecek?',
      'es': '¿Cuánto tardará?',
      'de': 'Wie lange dauert es?',
      'en': 'How long will it take?',
    },
    'Add': {'tr': 'Ekle', 'es': 'Añadir', 'de': 'Hinzufügen', 'en': 'Add'},
    'Your rating': {
      'tr': 'Puanın',
      'es': 'Tu valoración',
      'de': 'Deine Bewertung',
      'en': 'Your rating',
    },
    'saved': {
      'tr': 'kayıt',
      'es': 'guardados',
      'de': 'gespeichert',
      'en': 'saved',
    },
    'NEW': {'tr': 'YENİ', 'es': 'NUEVO', 'de': 'NEU', 'en': 'NEW'},
    'Referral reward unlocked: +1 extra spark slot and 1 day premium boost.': {
      'tr':
          'Davet ödülü açıldı: +1 ekstra spark slotu ve 1 gün premium desteği.',
      'es':
          'Recompensa por invitación desbloqueada: +1 espacio extra de spark y 1 día premium.',
      'de':
          'Empfehlungsbelohnung freigeschaltet: +1 Extra-Spark-Slot und 1 Tag Premium.',
      'en':
          'Referral reward unlocked: +1 extra spark slot and 1 day premium boost.',
    },
    'Tap to open': {
      'tr': 'Açmak için dokun',
      'es': 'Toca para abrir',
      'de': 'Zum Öffnen tippen',
      'en': 'Tap to open',
    },
    'Retry': {
      'tr': 'Tekrar dene',
      'es': 'Reintentar',
      'de': 'Erneut versuchen',
      'en': 'Retry',
    },
    'Saving...': {
      'tr': 'Kaydediliyor...',
      'es': 'Guardando...',
      'de': 'Wird gespeichert...',
      'en': 'Saving...',
    },
    'Could not save your setup. Please try again.': {
      'tr': 'Kurulum bilgilerin kaydedilemedi. Lütfen tekrar dene.',
      'es': 'No se pudo guardar tu configuración. Inténtalo de nuevo.',
      'de':
          'Deine Einrichtung konnte nicht gespeichert werden. Bitte versuche es erneut.',
      'en': 'Could not save your setup. Please try again.',
    },
    'Copy': {'tr': 'Kopyala', 'es': 'Copiar', 'de': 'Kopieren', 'en': 'Copy'},
    'Invite used: {code}': {
      'tr': 'Kullanılan davet: {code}',
      'es': 'Invitación usada: {code}',
      'de': 'Verwendeter Code: {code}',
      'en': 'Invite used: {code}',
    },
    'Enter invite code': {
      'tr': 'Davet kodunu gir',
      'es': 'Introduce el código de invitación',
      'de': 'Einladungscode eingeben',
      'en': 'Enter invite code',
    },
    'Claim': {'tr': 'Al', 'es': 'Canjear', 'de': 'Einlösen', 'en': 'Claim'},
    'Profile': {
      'tr': 'Profil',
      'es': 'Perfil',
      'de': 'Profil',
      'en': 'Profile',
    },
    'XP to Level {level}': {
      'tr': 'Seviye {level} için XP',
      'es': 'XP para nivel {level}',
      'de': 'XP bis Level {level}',
      'en': 'XP to Level {level}',
    },
    '{xp} XP remaining to level {level}': {
      'tr': 'Seviye {level} için {xp} XP kaldı',
      'es': 'Faltan {xp} XP para el nivel {level}',
      'de': 'Noch {xp} XP bis Level {level}',
      'en': '{xp} XP remaining to level {level}',
    },
    'Best streak': {
      'tr': 'En iyi seri',
      'es': 'Mejor racha',
      'de': 'Längste Serie',
      'en': 'Best streak',
    },
    'Total sparks': {
      'tr': 'Toplam spark',
      'es': 'Sparks totales',
      'de': 'Sparks insgesamt',
      'en': 'Total sparks',
    },
    'Complete 1 spark to move your weekly plan forward.': {
      'tr': 'Haftalık planını ilerletmek için 1 spark tamamla.',
      'es': 'Completa 1 spark para avanzar tu plan semanal.',
      'de': 'Schließe 1 Spark ab, um deinen Wochenplan voranzubringen.',
      'en': 'Complete 1 spark to move your weekly plan forward.',
    },
    'Light your first spark today.': {
      'tr': 'Bugün ilk kıvılcımını yak.',
      'es': 'Enciende hoy tu primer spark.',
      'de': 'Entfache heute deinen ersten Spark.',
      'en': 'Light your first spark today.',
    },
    'Do one more spark today to keep momentum.': {
      'tr': 'Momentumu korumak için bugün bir spark daha yap.',
      'es': 'Haz un spark más hoy para mantener el impulso.',
      'de': 'Mache heute noch einen Spark, um das Momentum zu halten.',
      'en': 'Do one more spark today to keep momentum.',
    },
    'Your journey just started.': {
      'tr': 'Yolculuğun yeni başladı.',
      'es': 'Tu camino acaba de empezar.',
      'de': 'Deine Reise hat gerade erst begonnen.',
      'en': 'Your journey just started.',
    },
    'Unlock first badge': {
      'tr': 'İlk rozeti aç',
      'es': 'Desbloquea la primera insignia',
      'de': 'Erstes Abzeichen freischalten',
      'en': 'Unlock first badge',
    },
    'Quick actions': {
      'tr': 'Hızlı aksiyonlar',
      'es': 'Acciones rápidas',
      'de': 'Schnellaktionen',
      'en': 'Quick actions',
    },
    'Add a custom task': {
      'tr': 'Özel görev ekle',
      'es': 'Añadir tarea personalizada',
      'de': 'Eigene Aufgabe hinzufügen',
      'en': 'Add a custom task',
    },
    'Personalize your list': {
      'tr': 'Listenini kişiselleştir',
      'es': 'Personaliza tu lista',
      'de': 'Personalisiere deine Liste',
      'en': 'Personalize your list',
    },
    'Premium active': {
      'tr': 'Premium aktif',
      'es': 'Premium activo',
      'de': 'Premium aktiv',
      'en': 'Premium active',
    },
    'Unlock perks': {
      'tr': 'Avantajları aç',
      'es': 'Desbloquear ventajas',
      'de': 'Vorteile freischalten',
      'en': 'Unlock perks',
    },
    'Boosts & no-ads': {
      'tr': 'Destekler ve reklamsız',
      'es': 'Impulsos y sin anuncios',
      'de': 'Boosts & keine Werbung',
      'en': 'Boosts & no-ads',
    },
    'Daily progress': {
      'tr': 'Günlük ilerleme',
      'es': 'Progreso diario',
      'de': 'Täglicher Fortschritt',
      'en': 'Daily progress',
    },
    'Hard': {'tr': 'Zor', 'es': 'Difícil', 'de': 'Schwer', 'en': 'Hard'},
    'Medium': {'tr': 'Orta', 'es': 'Medio', 'de': 'Mittel', 'en': 'Medium'},
    'Easy': {'tr': 'Kolay', 'es': 'Fácil', 'de': 'Leicht', 'en': 'Easy'},
    'Start your spark': {
      'tr': 'Sparkını başlat',
      'es': 'Inicia tu spark',
      'de': 'Starte deinen Spark',
      'en': 'Start your spark',
    },
    "That's it.": {
      'tr': 'Bu kadar.',
      'es': 'Eso es todo.',
      'de': 'Das ist alles.',
      'en': "That's it.",
    },
    'Ready when you are.': {
      'tr': 'Hazır olduğunda buradayım.',
      'es': 'Listo cuando tú lo estés.',
      'de': 'Bereit, wenn du es bist.',
      'en': 'Ready when you are.',
    },
    'Completed today': {
      'tr': 'Bugün tamamlandı',
      'es': 'Completado hoy',
      'de': 'Heute abgeschlossen',
      'en': 'Completed today',
    },
    'Ready to finish': {
      'tr': 'Bitirmeye hazır',
      'es': 'Listo para terminar',
      'de': 'Bereit zum Abschließen',
      'en': 'Ready to finish',
    },
    'Premium': {
      'tr': 'Premium',
      'es': 'Premium',
      'de': 'Premium',
      'en': 'Premium',
    },
    'Cancel timer': {
      'tr': 'Zamanlayıcıyı iptal et',
      'es': 'Cancelar temporizador',
      'de': 'Timer abbrechen',
      'en': 'Cancel timer',
    },
    'Mark complete': {
      'tr': 'Tamamlandı işaretle',
      'es': 'Marcar como completado',
      'de': 'Als erledigt markieren',
      'en': 'Mark complete',
    },
    'Start': {'tr': 'Başla', 'es': 'Empezar', 'de': 'Start', 'en': 'Start'},
    'minutes': {
      'tr': 'dakika',
      'es': 'minutos',
      'de': 'Minuten',
      'en': 'minutes',
    },
    'min': {'tr': 'dk', 'es': 'min', 'de': 'Min', 'en': 'min'},
    'seconds': {
      'tr': 'saniye',
      'es': 'segundos',
      'de': 'Sekunden',
      'en': 'seconds',
    },
    'Saved to your packs.': {
      'tr': 'Paketlerine kaydedildi.',
      'es': 'Guardado en tus paquetes.',
      'de': 'Zu deinen Paketen gespeichert.',
      'en': 'Saved to your packs.',
    },
    'Removed from saved.': {
      'tr': 'Kayıtlardan kaldırıldı.',
      'es': 'Eliminado de guardados.',
      'de': 'Aus Gespeichert entfernt.',
      'en': 'Removed from saved.',
    },
    'Rating saved.': {
      'tr': 'Puan kaydedildi.',
      'es': 'Valoración guardada.',
      'de': 'Bewertung gespeichert.',
      'en': 'Rating saved.',
    },
    'Rate us': {
      'tr': 'Bizi puanla',
      'es': 'Valóranos',
      'de': 'Bewerte uns',
      'en': 'Rate us',
    },
    'Help Sparkio grow with a quick review.': {
      'tr': 'Kısa bir değerlendirme ile Sparkio\'nun büyümesine destek ol.',
      'es': 'Ayuda a que Sparkio crezca con una reseña rápida.',
      'de': 'Hilf Sparkio mit einer kurzen Bewertung zu wachsen.',
      'en': 'Help Sparkio grow with a quick review.',
    },
    'Unable to open rating right now.': {
      'tr': 'Puanlama şu anda açılamıyor.',
      'es': 'No se puede abrir la valoración ahora mismo.',
      'de': 'Bewertung kann gerade nicht geöffnet werden.',
      'en': 'Unable to open rating right now.',
    },
    'Invites': {
      'tr': 'Davetler',
      'es': 'Invitaciones',
      'de': 'Einladungen',
      'en': 'Invites',
    },
    'Extra sparks': {
      'tr': 'Ekstra sparklar',
      'es': 'Sparks extra',
      'de': 'Extra-Sparks',
      'en': 'Extra sparks',
    },
    'Mastery track active': {
      'tr': 'Ustalık yolu aktif',
      'es': 'Ruta de dominio activa',
      'de': 'Meisterschaftspfad aktiv',
      'en': 'Mastery track active',
    },
    "Today's rhythm": {
      'tr': 'Bugünün ritmi',
      'es': 'Ritmo de hoy',
      'de': 'Heutiger Rhythmus',
      'en': "Today's rhythm",
    },
    'Now': {'tr': 'Şimdi', 'es': 'Ahora', 'de': 'Jetzt', 'en': 'Now'},
    'Done': {'tr': 'Bitti', 'es': 'Hecho', 'de': 'Erledigt', 'en': 'Done'},
    'Later': {'tr': 'Sonra', 'es': 'Después', 'de': 'Später', 'en': 'Later'},
    'Start small.': {
      'tr': 'Küçük başla.',
      'es': 'Empieza pequeño.',
      'de': 'Starte klein.',
      'en': 'Start small.',
    },
    'Optional - no pressure.': {
      'tr': 'Opsiyonel - baskı yok.',
      'es': 'Opcional - sin presión.',
      'de': 'Optional - kein Druck.',
      'en': 'Optional - no pressure.',
    },
    '{count} optional': {
      'tr': '{count} opsiyonel',
      'es': '{count} opcionales',
      'de': '{count} optional',
      'en': '{count} optional',
    },
    'Edit': {'tr': 'Düzenle', 'es': 'Editar', 'de': 'Bearbeiten', 'en': 'Edit'},
    'Choose avatar': {
      'tr': 'Avatar seç',
      'es': 'Elegir avatar',
      'de': 'Avatar wählen',
      'en': 'Choose avatar',
    },
    'Take photo': {
      'tr': 'Foto çek',
      'es': 'Tomar foto',
      'de': 'Foto aufnehmen',
      'en': 'Take photo',
    },
    'Gallery': {
      'tr': 'Galeri',
      'es': 'Galería',
      'de': 'Galerie',
      'en': 'Gallery',
    },
    'Remove avatar': {
      'tr': 'Avatarı kaldır',
      'es': 'Quitar avatar',
      'de': 'Avatar entfernen',
      'en': 'Remove avatar',
    },
    'Done button': {'tr': 'Tamam', 'es': 'Hecho', 'de': 'Fertig', 'en': 'Done'},
    'Cancel': {
      'tr': 'Vazgeç',
      'es': 'Cancelar',
      'de': 'Abbrechen',
      'en': 'Cancel',
    },
    'Save': {'tr': 'Kaydet', 'es': 'Guardar', 'de': 'Speichern', 'en': 'Save'},
    'Enter your first name': {
      'tr': 'Adını gir',
      'es': 'Ingresa tu nombre',
      'de': 'Gib deinen Vornamen ein',
      'en': 'Enter your first name',
    },
    'Please enter your name': {
      'tr': 'Lütfen adını gir',
      'es': 'Ingresa tu nombre',
      'de': 'Bitte gib deinen Namen ein',
      'en': 'Please enter your name',
    },
    'Name is too short': {
      'tr': 'İsim çok kısa',
      'es': 'El nombre es demasiado corto',
      'de': 'Der Name ist zu kurz',
      'en': 'Name is too short',
    },
    'Invite code copied.': {
      'tr': 'Davet kodu kopyalandı.',
      'es': 'Código de invitación copiado.',
      'de': 'Einladungscode kopiert.',
      'en': 'Invite code copied.',
    },
    'Enter an invite code.': {
      'tr': 'Bir davet kodu gir.',
      'es': 'Ingresa un código de invitación.',
      'de': 'Gib einen Einladungscode ein.',
      'en': 'Enter an invite code.',
    },
    'You cannot use your own invite code.': {
      'tr': 'Kendi davet kodunu kullanamazsın.',
      'es': 'No puedes usar tu propio código de invitación.',
      'de': 'Du kannst deinen eigenen Einladungscode nicht verwenden.',
      'en': 'You cannot use your own invite code.',
    },
    'Unable to claim invite code.': {
      'tr': 'Davet kodu kullanılamadı.',
      'es': 'No se pudo canjear el código de invitación.',
      'de': 'Der Einladungscode konnte nicht eingelöst werden.',
      'en': 'Unable to claim invite code.',
    },
    'You already used an invite code.': {
      'tr': 'Bu davet kodunu zaten kullandın.',
      'es': 'Ya usaste un código de invitación.',
      'de': 'Du hast bereits einen Einladungscode verwendet.',
      'en': 'You already used an invite code.',
    },
    'Invite code is invalid.': {
      'tr': 'Davet kodu geçersiz.',
      'es': 'El código de invitación no es válido.',
      'de': 'Der Einladungscode ist ungültig.',
      'en': 'Invite code is invalid.',
    },
    'Enter a valid invite code.': {
      'tr': 'Geçerli bir davet kodu gir.',
      'es': 'Ingresa un código de invitación válido.',
      'de': 'Gib einen gültigen Einladungscode ein.',
      'en': 'Enter a valid invite code.',
    },
    'Unable to claim invite right now.': {
      'tr': 'Davet şu anda kullanılamıyor.',
      'es': 'No se puede canjear la invitación ahora mismo.',
      'de': 'Die Einladung kann gerade nicht eingelöst werden.',
      'en': 'Unable to claim invite right now.',
    },
    'Morning intention': {
      'tr': 'Sabah niyeti',
      'es': 'Intención de la mañana',
      'de': 'Morgenabsicht',
      'en': 'Morning intention',
    },
    'What is one tiny intention for today?': {
      'tr': 'Bugün için tek küçük niyetin ne?',
      'es': '¿Cuál es una pequeña intención para hoy?',
      'de': 'Was ist eine kleine Absicht für heute?',
      'en': 'What is one tiny intention for today?',
    },
    'e.g. Show up for one 2-min spark': {
      'tr': 'ör. 2 dakikalık bir spark için ortaya çık',
      'es': 'p. ej. preséntate para un spark de 2 min',
      'de': 'z. B. für einen 2-Minuten-Spark auftauchen',
      'en': 'e.g. Show up for one 2-min spark',
    },
    'Intention saved for today.': {
      'tr': 'Bugünkü niyet kaydedildi.',
      'es': 'La intención de hoy se guardó.',
      'de': 'Die Absicht für heute wurde gespeichert.',
      'en': 'Intention saved for today.',
    },
    'Evening mini review': {
      'tr': 'Akşam mini değerlendirme',
      'es': 'Mini revisión de la tarde',
      'de': 'Mini-Abendcheck',
      'en': 'Evening mini review',
    },
    'You showed up with {count} sparks today.': {
      'tr': 'Bugün {count} spark ile ortaya çıktın.',
      'es': 'Hoy apareciste con {count} sparks.',
      'de': 'Heute warst du mit {count} Sparks da.',
      'en': 'You showed up with {count} sparks today.',
    },
    'Top focus today: {category}': {
      'tr': 'Bugünün ana odağı: {category}',
      'es': 'Enfoque principal de hoy: {category}',
      'de': 'Hauptfokus heute: {category}',
      'en': 'Top focus today: {category}',
    },
    'Weekly progress: {done}/{total}': {
      'tr': 'Haftalık ilerleme: {done}/{total}',
      'es': 'Progreso semanal: {done}/{total}',
      'de': 'Wochenfortschritt: {done}/{total}',
      'en': 'Weekly progress: {done}/{total}',
    },
    'Focus Badge': {
      'tr': 'Odak Rozeti',
      'es': 'Insignia de Enfoque',
      'de': 'Fokus-Abzeichen',
      'en': 'Focus Badge',
    },
    'Spark Starter Badge': {
      'tr': 'İlk Spark Rozeti',
      'es': 'Insignia Primer Spark',
      'de': 'Erster-Spark-Abzeichen',
      'en': 'Spark Starter Badge',
    },
    'Growth Badge': {
      'tr': 'Gelişim Rozeti',
      'es': 'Insignia de Crecimiento',
      'de': 'Wachstums-Abzeichen',
      'en': 'Growth Badge',
    },
    'Momentum Badge': {
      'tr': 'Momentum Rozeti',
      'es': 'Insignia de Impulso',
      'de': 'Momentum-Abzeichen',
      'en': 'Momentum Badge',
    },
    'No plan': {
      'tr': 'Plan yok',
      'es': 'Sin plan',
      'de': 'Kein Plan',
      'en': 'No plan',
    },
    'Week just started': {
      'tr': 'Hafta yeni başladı',
      'es': 'La semana acaba de empezar',
      'de': 'Die Woche hat gerade begonnen',
      'en': 'Week just started',
    },
    'Back to today': {
      'tr': 'Bugüne dön',
      'es': 'Volver a hoy',
      'de': 'Zurück zu heute',
      'en': 'Back to today',
    },
    'Last 7 days': {
      'tr': 'Son 7 gün',
      'es': 'Últimos 7 días',
      'de': 'Letzte 7 Tage',
      'en': 'Last 7 days',
    },
    'Best streak: {count}': {
      'tr': 'En iyi seri: {count}',
      'es': 'Mejor racha: {count}',
      'de': 'Beste Serie: {count}',
      'en': 'Best streak: {count}',
    },
    'Best streak: {count} {dayLabel}': {
      'tr': 'En iyi seri: {count} {dayLabel}',
      'es': 'Mejor racha: {count} {dayLabel}',
      'de': 'Beste Serie: {count} {dayLabel}',
      'en': 'Best streak: {count} {dayLabel}',
    },
    'Total sparks: {count}': {
      'tr': 'Toplam spark: {count}',
      'es': 'Sparks totales: {count}',
      'de': 'Gesamt-Sparks: {count}',
      'en': 'Total sparks: {count}',
    },
    'Consistency: {count}%': {
      'tr': 'Tutarlılık: %{count}',
      'es': 'Constancia: {count}%',
      'de': 'Konstanz: {count}%',
      'en': 'Consistency: {count}%',
    },
    'You showed up today.': {
      'tr': 'Bugün geldin.',
      'es': 'Hoy apareciste.',
      'de': 'Du warst heute da.',
      'en': 'You showed up today.',
    },
    'You showed up yesterday.': {
      'tr': 'Dün geldin.',
      'es': 'Apareciste ayer.',
      'de': 'Du warst gestern da.',
      'en': 'You showed up yesterday.',
    },
    'Tasks that work best': {
      'tr': 'En iyi çalışan görevler',
      'es': 'Tareas que mejor funcionan',
      'de': 'Aufgaben, die am besten funktionieren',
      'en': 'Tasks that work best',
    },
    'We will suggest your best tasks once you complete more sparks.': {
      'tr': 'Daha fazla spark tamamladığında en iyi görevlerini önereceğiz.',
      'es': 'Te sugeriremos tus mejores tareas cuando completes más sparks.',
      'de':
          'Wir schlagen dir deine besten Aufgaben vor, sobald du mehr Sparks abschließt.',
      'en': 'We will suggest your best tasks once you complete more sparks.',
    },
    'Based on completed sparks only.': {
      'tr': 'Yalnızca tamamlanan sparklara göre.',
      'es': 'Basado solo en sparks completados.',
      'de': 'Basiert nur auf abgeschlossenen Sparks.',
      'en': 'Based on completed sparks only.',
    },
    'Mon': {'tr': 'Pzt', 'es': 'Lun', 'de': 'Mo', 'en': 'Mon'},
    'Tue': {'tr': 'Sal', 'es': 'Mar', 'de': 'Di', 'en': 'Tue'},
    'Wed': {'tr': 'Çar', 'es': 'Mié', 'de': 'Mi', 'en': 'Wed'},
    'Thu': {'tr': 'Per', 'es': 'Jue', 'de': 'Do', 'en': 'Thu'},
    'Fri': {'tr': 'Cum', 'es': 'Vie', 'de': 'Fr', 'en': 'Fri'},
    'Sat': {'tr': 'Cmt', 'es': 'Sáb', 'de': 'Sa', 'en': 'Sat'},
    'Sun': {'tr': 'Paz', 'es': 'Dom', 'de': 'So', 'en': 'Sun'},
    'day': {'tr': 'gün', 'es': 'día', 'de': 'Tag', 'en': 'day'},
    'days': {'tr': 'gün', 'es': 'días', 'de': 'Tage', 'en': 'days'},
    'Low': {'tr': 'Düşük', 'es': 'Bajo', 'de': 'Niedrig', 'en': 'Low'},
    'High': {'tr': 'Yüksek', 'es': 'Alto', 'de': 'Hoch', 'en': 'High'},
    'Other': {'tr': 'Diğer', 'es': 'Otro', 'de': 'Andere', 'en': 'Other'},
    'Move a little, feel better.': {
      'tr': 'Biraz hareket et, daha iyi hisset.',
      'es': 'Muévete un poco, siéntete mejor.',
      'de': 'Beweg dich ein wenig, fühl dich besser.',
      'en': 'Move a little, feel better.',
    },
    'Clear your head with small resets.': {
      'tr': 'Küçük resetlerle zihnini aç.',
      'es': 'Despeja tu mente con pequeños reinicios.',
      'de': 'Mach deinen Kopf mit kleinen Resets frei.',
      'en': 'Clear your head with small resets.',
    },
    'Make room for one small improvement.': {
      'tr': 'Küçük bir gelişim için yer aç.',
      'es': 'Haz espacio para una pequeña mejora.',
      'de': 'Schaffe Raum für eine kleine Verbesserung.',
      'en': 'Make room for one small improvement.',
    },
    'Protect your calm moments this week.': {
      'tr': 'Bu hafta sakin anlarını koru.',
      'es': 'Protege tus momentos de calma esta semana.',
      'de': 'Schütze diese Woche deine ruhigen Momente.',
      'en': 'Protect your calm moments this week.',
    },
    'Support your energy and wellbeing.': {
      'tr': 'Enerjini ve iyi oluşunu destekle.',
      'es': 'Apoya tu energía y bienestar.',
      'de': 'Unterstütze deine Energie und dein Wohlbefinden.',
      'en': 'Support your energy and wellbeing.',
    },
    'slot': {'tr': 'slot', 'es': 'slot', 'de': 'Slot', 'en': 'slot'},
    'slots': {'tr': 'slot', 'es': 'slots', 'de': 'Slots', 'en': 'slots'},
    '{title} ready now': {
      'tr': '{title} şimdi hazır',
      'es': '{title} listo ahora',
      'de': '{title} jetzt bereit',
      'en': '{title} ready now',
    },
    '{title} in {count} {unit}': {
      'tr': '{title} için {count} {unit} kaldı',
      'es': '{title} en {count} {unit}',
      'de': '{title} in {count} {unit}',
      'en': '{title} in {count} {unit}',
    },
    'Camera permission is denied. Check app permissions.': {
      'tr': 'Kamera izni reddedildi. Uygulama izinlerini kontrol et.',
      'es': 'El permiso de cámara fue denegado. Revisa los permisos.',
      'de': 'Kamerazugriff verweigert. Prüfe die App-Berechtigungen.',
      'en': 'Camera permission is denied. Check app permissions.',
    },
    'Camera is not available on this device.': {
      'tr': 'Bu cihazda kamera kullanılamıyor.',
      'es': 'La cámara no está disponible en este dispositivo.',
      'de': 'Auf diesem Gerät ist keine Kamera verfügbar.',
      'en': 'Camera is not available on this device.',
    },
    'Photo library permission is denied.': {
      'tr': 'Fotoğraf arşivi izni reddedildi.',
      'es': 'El permiso de la galería fue denegado.',
      'de': 'Zugriff auf die Fotomediathek verweigert.',
      'en': 'Photo library permission is denied.',
    },
    'Unable to open gallery right now.': {
      'tr': 'Galeri şu anda açılamıyor.',
      'es': 'No se puede abrir la galería ahora mismo.',
      'de': 'Galerie kann gerade nicht geöffnet werden.',
      'en': 'Unable to open gallery right now.',
    },
    'Unable to open camera right now.': {
      'tr': 'Kamera şu anda açılamıyor.',
      'es': 'No se puede abrir la cámara ahora mismo.',
      'de': 'Kamera kann gerade nicht geöffnet werden.',
      'en': 'Unable to open camera right now.',
    },
    'Next builds consistency': {
      'tr': 'Sıradaki adım tutarlılık kurar',
      'es': 'Lo siguiente construye constancia',
      'de': 'Der nächste Schritt baut Konstanz auf',
      'en': 'Next builds consistency',
    },
    '{duration} done': {
      'tr': '{duration} tamamlandı',
      'es': '{duration} completados',
      'de': '{duration} erledigt',
      'en': '{duration} done',
    },
    'minute': {'tr': 'dakika', 'es': 'minuto', 'de': 'Minute', 'en': 'minute'},
    'Good morning': {
      'tr': 'Günaydın',
      'es': 'Buenos días',
      'de': 'Guten Morgen',
      'en': 'Good morning',
    },
    'Good afternoon': {
      'tr': 'Tünaydın',
      'es': 'Buenas tardes',
      'de': 'Guten Tag',
      'en': 'Good afternoon',
    },
    'Good evening': {
      'tr': 'İyi akşamlar',
      'es': 'Buenas noches',
      'de': 'Guten Abend',
      'en': 'Good evening',
    },
    'Store not available.': {
      'tr': 'Mağaza kullanılamıyor.',
      'es': 'La tienda no está disponible.',
      'de': 'Store ist nicht verfügbar.',
      'en': 'Store not available.',
    },
    'Purchase error.': {
      'tr': 'Satın alma hatası.',
      'es': 'Error de compra.',
      'de': 'Kauffehler.',
      'en': 'Purchase error.',
    },
    'Unable to load products.': {
      'tr': 'Ürünler yüklenemedi.',
      'es': 'No se pudieron cargar los productos.',
      'de': 'Produkte konnten nicht geladen werden.',
      'en': 'Unable to load products.',
    },
    'No products found.': {
      'tr': 'Ürün bulunamadı.',
      'es': 'No se encontraron productos.',
      'de': 'Keine Produkte gefunden.',
      'en': 'No products found.',
    },
    'Purchase pending...': {
      'tr': 'Satın alma bekleniyor...',
      'es': 'Compra pendiente...',
      'de': 'Kauf ausstehend...',
      'en': 'Purchase pending...',
    },
    'Purchase failed.': {
      'tr': 'Satın alma başarısız oldu.',
      'es': 'La compra falló.',
      'de': 'Kauf fehlgeschlagen.',
      'en': 'Purchase failed.',
    },
    'Premium active.': {
      'tr': 'Premium aktif.',
      'es': 'Premium activo.',
      'de': 'Premium aktiv.',
      'en': 'Premium active.',
    },
    'Purchase invalid.': {
      'tr': 'Satın alma geçersiz.',
      'es': 'Compra no válida.',
      'de': 'Kauf ungültig.',
      'en': 'Purchase invalid.',
    },
    'Active Timer': {
      'tr': 'Aktif zamanlayıcı',
      'es': 'Temporizador activo',
      'de': 'Aktiver Timer',
      'en': 'Active Timer',
    },
    'Time is up!': {
      'tr': 'Süre doldu!',
      'es': '¡Se acabó el tiempo!',
      'de': 'Die Zeit ist um!',
      'en': 'Time is up!',
    },
    'DONE': {'tr': 'BİTTİ', 'es': 'HECHO', 'de': 'FERTIG', 'en': 'DONE'},
    'LIVE': {'tr': 'CANLI', 'es': 'ACTIVO', 'de': 'LIVE', 'en': 'LIVE'},
    'Ready to mark as completed.': {
      'tr': 'Tamamlandı olarak işaretlemeye hazır.',
      'es': 'Listo para marcar como completado.',
      'de': 'Bereit zum Abschließen.',
      'en': 'Ready to mark as completed.',
    },
    'Keep focus - {count} sec left': {
      'tr': 'Odakta kal - {count} sn kaldı',
      'es': 'Mantén el foco: quedan {count} s',
      'de': 'Bleib fokussiert - noch {count} Sek.',
      'en': 'Keep focus - {count} sec left',
    },
    'Progress': {
      'tr': 'İlerleme',
      'es': 'Progreso',
      'de': 'Fortschritt',
      'en': 'Progress',
    },
    'Complete': {
      'tr': 'Tamamla',
      'es': 'Completar',
      'de': 'Abschließen',
      'en': 'Complete',
    },
    "Today's tiny wins": {
      'tr': 'Bugünün küçük kazanımları',
      'es': 'Pequeñas victorias de hoy',
      'de': 'Kleine Erfolge heute',
      'en': "Today's tiny wins",
    },
    'No sparks yet. Your first one starts the story.': {
      'tr': 'Henüz spark yok. Hikâye ilk spark ile başlar.',
      'es': 'Aún no hay sparks. El primero empieza la historia.',
      'de': 'Noch keine Sparks. Der erste beginnt die Geschichte.',
      'en': 'No sparks yet. Your first one starts the story.',
    },
    'Weekly arc': {
      'tr': 'Haftalık yay',
      'es': 'Arco semanal',
      'de': 'Wochenbogen',
      'en': 'Weekly arc',
    },
    "This week you're training consistency.": {
      'tr': 'Bu hafta tutarlılığı çalıştırıyorsun.',
      'es': 'Esta semana estás entrenando constancia.',
      'de': 'Diese Woche trainierst du Konstanz.',
      'en': "This week you're training consistency.",
    },
    '{done} of {total} sparks done.': {
      'tr': '{total} sparkın {done} kadarı tamamlandı.',
      'es': '{done} de {total} sparks completados.',
      'de': '{done} von {total} Sparks erledigt.',
      'en': '{done} of {total} sparks done.',
    },
    'Set a weekly spark target to start your arc.': {
      'tr': 'Yayını başlatmak için haftalık spark hedefi belirle.',
      'es': 'Define un objetivo semanal de sparks para empezar tu arco.',
      'de': 'Setze ein Wochenziel für Sparks, um deinen Bogen zu starten.',
      'en': 'Set a weekly spark target to start your arc.',
    },
    'Set one tiny intention for today before your first spark.': {
      'tr': 'İlk sparkından önce bugün için tek bir küçük niyet belirle.',
      'es': 'Define una pequeña intención para hoy antes de tu primer spark.',
      'de': 'Setze vor deinem ersten Spark eine kleine Intention für heute.',
      'en': 'Set one tiny intention for today before your first spark.',
    },
    'Set intention': {
      'tr': 'Niyet belirle',
      'es': 'Definir intención',
      'de': 'Intention setzen',
      'en': 'Set intention',
    },
    'Weekly closing': {
      'tr': 'Hafta kapanışı',
      'es': 'Cierre semanal',
      'de': 'Wochenabschluss',
      'en': 'Weekly closing',
    },
    '{count} sparks • Top category {category}': {
      'tr': '{count} spark • En üst kategori {category}',
      'es': '{count} sparks • Categoría principal {category}',
      'de': '{count} Sparks • Top-Kategorie {category}',
      'en': '{count} sparks • Top category {category}',
    },
    'Close week': {
      'tr': 'Haftayı kapat',
      'es': 'Cerrar semana',
      'de': 'Woche abschließen',
      'en': 'Close week',
    },
    'Timer finished': {
      'tr': 'Sayaç bitti',
      'es': 'Temporizador terminado',
      'de': 'Timer beendet',
      'en': 'Timer finished',
    },
    'Mark "{title}" as done.': {
      'tr': '"{title}" görevini tamamlandı olarak işaretle.',
      'es': 'Marca "{title}" como completado.',
      'de': 'Markiere "{title}" als erledigt.',
      'en': 'Mark "{title}" as done.',
    },
    'Mark done': {
      'tr': 'Tamamlandı işaretle',
      'es': 'Marcar como hecho',
      'de': 'Als erledigt markieren',
      'en': 'Mark done',
    },
    'Challenge day is open': {
      'tr': 'Challenge günü açık',
      'es': 'El día del reto está abierto',
      'de': 'Der Challenge-Tag ist offen',
      'en': 'Challenge day is open',
    },
    '{title}: one spark logs today automatically.': {
      'tr': '{title}: bugün bir spark otomatik olarak kaydolur.',
      'es': '{title}: un spark registra hoy automáticamente.',
      'de': '{title}: Ein Spark wird heute automatisch erfasst.',
      'en': '{title}: one spark logs today automatically.',
    },
    'Start spark': {
      'tr': 'Spark başlat',
      'es': 'Iniciar spark',
      'de': 'Spark starten',
      'en': 'Start spark',
    },
    'Protect your streak': {
      'tr': 'Serini koru',
      'es': 'Protege tu racha',
      'de': 'Schütze deine Serie',
      'en': 'Protect your streak',
    },
    'One quick spark keeps your rhythm alive today.': {
      'tr': 'Bugün tek bir hızlı spark ritmini canlı tutar.',
      'es': 'Un spark rápido mantiene tu ritmo vivo hoy.',
      'de': 'Ein schneller Spark hält deinen Rhythmus heute lebendig.',
      'en': 'One quick spark keeps your rhythm alive today.',
    },
    'Keep streak': {
      'tr': 'Seriyi koru',
      'es': 'Mantener racha',
      'de': 'Serie halten',
      'en': 'Keep streak',
    },
    'Start with one tiny spark': {
      'tr': 'Tek bir küçük spark ile başla',
      'es': 'Empieza con un pequeño spark',
      'de': 'Starte mit einem kleinen Spark',
      'en': 'Start with one tiny spark',
    },
    '60 seconds is enough to build momentum.': {
      'tr': 'Momentum kurmak için 60 saniye yeter.',
      'es': '60 segundos bastan para crear impulso.',
      'de': '60 Sekunden reichen aus, um Momentum aufzubauen.',
      'en': '60 seconds is enough to build momentum.',
    },
    'Start now': {
      'tr': 'Şimdi başla',
      'es': 'Empieza ahora',
      'de': 'Jetzt starten',
      'en': 'Start now',
    },
    'Today': {'tr': 'Bugün', 'es': 'Hoy', 'de': 'Heute', 'en': 'Today'},
    'Weekly plan needs {count} more': {
      'tr': 'Haftalık plan için {count} tane daha gerekiyor',
      'es': 'El plan semanal necesita {count} más',
      'de': 'Der Wochenplan braucht noch {count}',
      'en': 'Weekly plan needs {count} more',
    },
    '{dayLabel} is a good time to catch up.': {
      'tr': '{dayLabel} toparlamak için iyi bir zaman.',
      'es': '{dayLabel} es un buen momento para ponerte al día.',
      'de': '{dayLabel} ist ein guter Zeitpunkt, um aufzuholen.',
      'en': '{dayLabel} is a good time to catch up.',
    },
    'Open plan': {
      'tr': 'Planı aç',
      'es': 'Abrir plan',
      'de': 'Plan öffnen',
      'en': 'Open plan',
    },
    'Momentum is active': {
      'tr': 'Momentum aktif',
      'es': 'El impulso está activo',
      'de': 'Momentum ist aktiv',
      'en': 'Momentum is active',
    },
    'One more micro spark makes today stick.': {
      'tr': 'Bir mikro spark daha bugünü sağlamlaştırır.',
      'es': 'Un micro spark más hace que el día se mantenga.',
      'de': 'Ein weiterer Mikro-Spark lässt den Tag besser sitzen.',
      'en': 'One more micro spark makes today stick.',
    },
    'Do one more': {
      'tr': 'Bir tane daha yap',
      'es': 'Haz uno más',
      'de': 'Noch einen machen',
      'en': 'Do one more',
    },
    'Challenges': {
      'tr': 'Challengelar',
      'es': 'Retos',
      'de': 'Challenges',
      'en': 'Challenges',
    },
    'Tap a challenge to start it.': {
      'tr': 'Başlatmak için bir meydan okumaya dokun.',
      'es': 'Toca un reto para iniciarlo.',
      'de': 'Tippe auf eine Challenge, um sie zu starten.',
      'en': 'Tap a challenge to start it.',
    },
    'Start {title}': {
      'tr': '{title} başlat',
      'es': 'Iniciar {title}',
      'de': '{title} starten',
      'en': 'Start {title}',
    },
    'Pick one and start today.': {
      'tr': 'Birini seç ve bugün başla.',
      'es': 'Elige uno y empieza hoy.',
      'de': 'Wähle einen aus und starte heute.',
      'en': 'Pick one and start today.',
    },
    '{title} - {done}/{total} days': {
      'tr': '{title} - {done}/{total} gün',
      'es': '{title} - {done}/{total} días',
      'de': '{title} - {done}/{total} Tage',
      'en': '{title} - {done}/{total} days',
    },
    'Advanced': {
      'tr': 'İleri',
      'es': 'Avanzado',
      'de': 'Fortgeschritten',
      'en': 'Advanced',
    },
    'Starter': {
      'tr': 'Başlangıç',
      'es': 'Inicial',
      'de': 'Starter',
      'en': 'Starter',
    },
    '{count} days': {
      'tr': '{count} gün',
      'es': '{count} días',
      'de': '{count} Tage',
      'en': '{count} days',
    },
    'Goal {count}/day': {
      'tr': 'Hedef {count}/gün',
      'es': 'Meta {count}/día',
      'de': 'Ziel {count}/Tag',
      'en': 'Goal {count}/day',
    },
    'Active': {'tr': 'Aktif', 'es': 'Activo', 'de': 'Aktiv', 'en': 'Active'},
    'No active challenge': {
      'tr': 'Aktif challenge yok',
      'es': 'No hay reto activo',
      'de': 'Keine aktive Challenge',
      'en': 'No active challenge',
    },
    'Start one today and keep your streak moving.': {
      'tr': 'Bugün bir tane başlat ve serini hareket halinde tut.',
      'es': 'Empieza uno hoy y mantén tu racha en movimiento.',
      'de': 'Starte heute eine und halte deine Serie in Bewegung.',
      'en': 'Start one today and keep your streak moving.',
    },
    'Start one today': {
      'tr': 'Bugün bir tane başlat',
      'es': 'Empieza uno hoy',
      'de': 'Heute eine starten',
      'en': 'Start one today',
    },
    '{done}/{total} days completed': {
      'tr': '{done}/{total} gün tamamlandı',
      'es': '{done}/{total} días completados',
      'de': '{done}/{total} Tage abgeschlossen',
      'en': '{done}/{total} days completed',
    },
    'Start today spark': {
      'tr': 'Bugünün sparkını başlat',
      'es': 'Inicia el spark de hoy',
      'de': 'Heutigen Spark starten',
      'en': 'Start today spark',
    },
    'Active challenge removed.': {
      'tr': 'Aktif challenge kaldırıldı.',
      'es': 'Se eliminó el reto activo.',
      'de': 'Aktive Challenge entfernt.',
      'en': 'Active challenge removed.',
    },
    'Remove': {
      'tr': 'Kaldır',
      'es': 'Quitar',
      'de': 'Entfernen',
      'en': 'Remove',
    },
    '{title} is already active.': {
      'tr': '{title} zaten aktif.',
      'es': '{title} ya está activo.',
      'de': '{title} ist bereits aktiv.',
      'en': '{title} is already active.',
    },
    '{title} challenge started.': {
      'tr': '{title} challenge başladı.',
      'es': 'El reto {title} ha comenzado.',
      'de': 'Challenge {title} wurde gestartet.',
      'en': '{title} challenge started.',
    },
    '{title} completed': {
      'tr': '{title} tamamlandı',
      'es': '{title} completado',
      'de': '{title} abgeschlossen',
      'en': '{title} completed',
    },
    'Great consistency. You completed {done}/{total} days.': {
      'tr': 'Harika tutarlılık. {done}/{total} günü tamamladın.',
      'es': 'Gran constancia. Completaste {done}/{total} días.',
      'de': 'Starke Konstanz. Du hast {done}/{total} Tage abgeschlossen.',
      'en': 'Great consistency. You completed {done}/{total} days.',
    },
    'Nice': {'tr': 'Harika', 'es': 'Bien', 'de': 'Stark', 'en': 'Nice'},
    '{title}: {done}/{total} days logged.': {
      'tr': '{title}: {done}/{total} gün kaydedildi.',
      'es': '{title}: {done}/{total} días registrados.',
      'de': '{title}: {done}/{total} Tage erfasst.',
      'en': '{title}: {done}/{total} days logged.',
    },
    'Focus Reset': {
      'tr': 'Odak Sıfırlama',
      'es': 'Reinicio de enfoque',
      'de': 'Fokus-Reset',
      'en': 'Focus Reset',
    },
    'Run one distraction-free spark each day to regain focus.': {
      'tr':
          'Odağını geri kazanmak için her gün dikkat dağıtmayan bir spark yap.',
      'es':
          'Haz un spark sin distracciones cada día para recuperar el enfoque.',
      'de':
          'Führe jeden Tag einen ablenkungsfreien Spark aus, um den Fokus zurückzugewinnen.',
      'en': 'Run one distraction-free spark each day to regain focus.',
    },
    'Sleep Week': {
      'tr': 'Uyku Haftası',
      'es': 'Semana del sueño',
      'de': 'Schlafwoche',
      'en': 'Sleep Week',
    },
    'Close each day with one short sleep-friendly spark.': {
      'tr': 'Her günü uyku dostu kısa bir spark ile kapat.',
      'es': 'Cierra cada día con un spark corto y apto para el sueño.',
      'de': 'Beende jeden Tag mit einem kurzen, schlaffreundlichen Spark.',
      'en': 'Close each day with one short sleep-friendly spark.',
    },
    'Stress Offload': {
      'tr': 'Stresi Boşalt',
      'es': 'Descarga de estrés',
      'de': 'Stress abbauen',
      'en': 'Stress Offload',
    },
    'Use one daily spark to downshift stress and reset calmly.': {
      'tr':
          'Stresi azaltmak ve sakin şekilde resetlemek için günde bir spark kullan.',
      'es': 'Usa un spark diario para bajar el estrés y reiniciarte con calma.',
      'de':
          'Nutze täglich einen Spark, um Stress herunterzufahren und ruhig neu zu starten.',
      'en': 'Use one daily spark to downshift stress and reset calmly.',
    },
    '7-Day Reset': {
      'tr': '7 Günlük Reset',
      'es': 'Reinicio de 7 días',
      'de': '7-Tage-Reset',
      'en': '7-Day Reset',
    },
    'Do at least one spark every day for 7 days.': {
      'tr': '7 gün boyunca her gün en az bir spark yap.',
      'es': 'Haz al menos un spark cada día durante 7 días.',
      'de': 'Mache 7 Tage lang jeden Tag mindestens einen Spark.',
      'en': 'Do at least one spark every day for 7 days.',
    },
    '14-Day Momentum': {
      'tr': '14 Günlük Momentum',
      'es': 'Impulso de 14 días',
      'de': '14-Tage-Momentum',
      'en': '14-Day Momentum',
    },
    'Build consistency with one daily spark for 14 days.': {
      'tr': '14 gün boyunca günde bir spark ile tutarlılık oluştur.',
      'es': 'Construye constancia con un spark diario durante 14 días.',
      'de': 'Baue mit einem täglichen Spark über 14 Tage Konstanz auf.',
      'en': 'Build consistency with one daily spark for 14 days.',
    },
    'by {creator} - {description}': {
      'tr': '{creator} tarafından - {description}',
      'es': 'Por {creator} - {description}',
      'de': 'Von {creator} - {description}',
      'en': 'by {creator} - {description}',
    },
    'Focus Flow': {
      'tr': 'Odak Akışı',
      'es': 'Flujo de enfoque',
      'de': 'Fokusfluss',
      'en': 'Focus Flow',
    },
    'Creator-curated pack for deep work blocks.': {
      'tr': 'Derin çalışma blokları için üretici seçkisi paket.',
      'es': 'Paquete curado por creadores para bloques de trabajo profundo.',
      'de': 'Von Creatorn kuratiertes Paket für Deep-Work-Blöcke.',
      'en': 'Creator-curated pack for deep work blocks.',
    },
    'Set one clear focus outcome': {
      'tr': 'Tek bir net odak sonucu belirle',
      'es': 'Define un resultado de enfoque claro',
      'de': 'Lege ein klares Fokusziel fest',
      'en': 'Set one clear focus outcome',
    },
    'Write your top focus target': {
      'tr': 'En önemli odak hedefini yaz',
      'es': 'Escribe tu objetivo principal de enfoque',
      'de': 'Schreibe dein wichtigstes Fokusziel auf',
      'en': 'Write your top focus target',
    },
    'Run a 5-minute deep focus sprint': {
      'tr': '5 dakikalık derin odak sprinti yap',
      'es': 'Haz un sprint de enfoque profundo de 5 minutos',
      'de': 'Mache einen 5-minütigen Tiefenfokus-Sprint',
      'en': 'Run a 5-minute deep focus sprint',
    },
    'Clear distractions for 2 minutes': {
      'tr': '2 dakika dikkat dağıtıcıları temizle',
      'es': 'Elimina distracciones durante 2 minutos',
      'de': 'Beseitige 2 Minuten lang Ablenkungen',
      'en': 'Clear distractions for 2 minutes',
    },
    'Do a 12-minute deep work sprint': {
      'tr': '12 dakikalık derin çalışma sprinti yap',
      'es': 'Haz un sprint de trabajo profundo de 12 minutos',
      'de': 'Mache einen 12-minütigen Deep-Work-Sprint',
      'en': 'Do a 12-minute deep work sprint',
    },
    'Write one distraction to avoid': {
      'tr': 'Kaçınacağın bir dikkat dağıtıcı yaz',
      'es': 'Escribe una distracción que evitarás',
      'de': 'Schreibe eine Ablenkung auf, die du vermeiden willst',
      'en': 'Write one distraction to avoid',
    },
    'Sleep Reset': {
      'tr': 'Uyku Reset',
      'es': 'Reinicio del sueño',
      'de': 'Schlaf-Reset',
      'en': 'Sleep Reset',
    },
    'Simple evening wind-down steps from a creator routine.': {
      'tr': 'Bir üretici rutininden gelen basit akşam sakinleşme adımları.',
      'es': 'Pasos simples de desconexión nocturna de una rutina de creador.',
      'de': 'Einfache Abend-Runterfahr-Schritte aus einer Creator-Routine.',
      'en': 'Simple evening wind-down steps from a creator routine.',
    },
    'Dim lights and reduce noise for 5 minutes': {
      'tr': 'Işıkları kıs ve 5 dakika gürültüyü azalt',
      'es': 'Atenúa las luces y reduce el ruido durante 5 minutos',
      'de': 'Dimme das Licht und reduziere 5 Minuten lang Geräusche',
      'en': 'Dim lights and reduce noise for 5 minutes',
    },
    'Write tomorrow first task': {
      'tr': 'Yarının ilk görevini yaz',
      'es': 'Escribe la primera tarea de mañana',
      'de': 'Schreibe die erste Aufgabe für morgen auf',
      'en': 'Write tomorrow first task',
    },
    'No phone and breathe for 4 minutes': {
      'tr': 'Telefon yok, 4 dakika nefes al',
      'es': 'Sin teléfono y respira durante 4 minutos',
      'de': 'Kein Handy und 4 Minuten atmen',
      'en': 'No phone and breathe for 4 minutes',
    },
    'No screens for the next 10 minutes': {
      'tr': 'Önümüzdeki 10 dakika ekran yok',
      'es': 'Sin pantallas durante los próximos 10 minutos',
      'de': 'Für die nächsten 10 Minuten keine Bildschirme',
      'en': 'No screens for the next 10 minutes',
    },
    'Do 4-7-8 breathing for 3 minutes': {
      'tr': '3 dakika 4-7-8 nefesi yap',
      'es': 'Haz respiración 4-7-8 durante 3 minutos',
      'de': 'Mache 3 Minuten lang 4-7-8-Atmung',
      'en': 'Do 4-7-8 breathing for 3 minutes',
    },
    'Prepare tomorrow with 2 bullet points': {
      'tr': 'Yarını 2 maddeyle hazırla',
      'es': 'Prepara mañana con 2 puntos',
      'de': 'Bereite morgen mit 2 Stichpunkten vor',
      'en': 'Prepare tomorrow with 2 bullet points',
    },
    'Box breathe for 2 minutes': {
      'tr': '2 dakika kutu nefesi yap',
      'es': 'Haz respiración en caja durante 2 minutos',
      'de': 'Mache 2 Minuten Box-Atmung',
      'en': 'Box breathe for 2 minutes',
    },
    'Release shoulder tension for 90 seconds': {
      'tr': '90 saniye omuz gerginliğini bırak',
      'es': 'Libera la tensión de los hombros durante 90 segundos',
      'de': 'Löse 90 Sekunden lang Schulterspannung',
      'en': 'Release shoulder tension for 90 seconds',
    },
    'Write one thing you can control': {
      'tr': 'Kontrol edebileceğin bir şeyi yaz',
      'es': 'Escribe una cosa que puedas controlar',
      'de': 'Schreibe eine Sache auf, die du kontrollieren kannst',
      'en': 'Write one thing you can control',
    },
    'Quick body + breath routine to downshift stress.': {
      'tr': 'Stresi düşürmek için hızlı beden + nefes rutini.',
      'es': 'Rutina rápida de cuerpo y respiración para bajar el estrés.',
      'de': 'Schnelle Körper- und Atemroutine, um Stress herunterzufahren.',
      'en': 'Quick body + breath routine to downshift stress.',
    },
    'Slow exhale breathing for 2 minutes': {
      'tr': '2 dakika yavaş veriş nefesi yap',
      'es': 'Haz respiración con exhalación lenta durante 2 minutos',
      'de': 'Atme 2 Minuten lang mit langsamer Ausatmung',
      'en': 'Slow exhale breathing for 2 minutes',
    },
    'Neck and shoulder release for 3 minutes': {
      'tr': '3 dakika boyun ve omuz gevşetme yap',
      'es': 'Haz una liberación de cuello y hombros durante 3 minutos',
      'de': 'Mache 3 Minuten Nacken- und Schulterlockerung',
      'en': 'Neck and shoulder release for 3 minutes',
    },
    'Note one pressure you can postpone': {
      'tr': 'Erteleyebileceğin bir baskıyı not et',
      'es': 'Anota una presión que puedas posponer',
      'de': 'Notiere einen Druck, den du verschieben kannst',
      'en': 'Note one pressure you can postpone',
    },
    'Morning Reset': {
      'tr': 'Sabah Reset',
      'es': 'Reinicio matutino',
      'de': 'Morgen-Reset',
      'en': 'Morning Reset',
    },
    'A low-friction start to regain momentum in under 10 minutes.': {
      'tr':
          '10 dakikadan kısa sürede momentumu geri kazanmak için sürtünmesiz başlangıç.',
      'es':
          'Un comienzo de baja fricción para recuperar el impulso en menos de 10 minutos.',
      'de':
          'Ein reibungsarmer Start, um in unter 10 Minuten wieder Momentum zu gewinnen.',
      'en': 'A low-friction start to regain momentum in under 10 minutes.',
    },
    'Open curtains and take 5 deep breaths': {
      'tr': 'Perdeleri aç ve 5 derin nefes al',
      'es': 'Abre las cortinas y toma 5 respiraciones profundas',
      'de': 'Öffne die Vorhänge und nimm 5 tiefe Atemzüge',
      'en': 'Open curtains and take 5 deep breaths',
    },
    'Write one tiny win target for today': {
      'tr': 'Bugün için küçük bir kazanım hedefi yaz',
      'es': 'Escribe un pequeño objetivo de victoria para hoy',
      'de': 'Schreibe ein kleines Erfolgsziel für heute auf',
      'en': 'Write one tiny win target for today',
    },
    'Do a 4-minute start sprint on your top task': {
      'tr': 'En önemli görevinde 4 dakikalık başlangıç sprinti yap',
      'es': 'Haz un sprint inicial de 4 minutos en tu tarea principal',
      'de':
          'Mache einen 4-minütigen Start-Sprint bei deiner wichtigsten Aufgabe',
      'en': 'Do a 4-minute start sprint on your top task',
    },
    'Walk Boost': {
      'tr': 'Yürüyüş Boost',
      'es': 'Impulso de caminata',
      'de': 'Geh-Boost',
      'en': 'Walk Boost',
    },
    'Body-first micro routine to break mental fog quickly.': {
      'tr': 'Zihinsel sisi hızlıca dağıtmak için beden odaklı mikro rutin.',
      'es':
          'Micro rutina centrada en el cuerpo para romper rápidamente la niebla mental.',
      'de':
          'Körperfokussierte Mikroroutine, um mentalen Nebel schnell zu lösen.',
      'en': 'Body-first micro routine to break mental fog quickly.',
    },
    'Walk for 4 minutes without your phone': {
      'tr': 'Telefon olmadan 4 dakika yürü',
      'es': 'Camina 4 minutos sin tu teléfono',
      'de': 'Gehe 4 Minuten ohne dein Handy',
      'en': 'Walk for 4 minutes without your phone',
    },
    'Drink water and relax jaw tension': {
      'tr': 'Su iç ve çene gerginliğini gevşet',
      'es': 'Bebe agua y relaja la tensión de la mandíbula',
      'de': 'Trink Wasser und löse die Kieferspannung',
      'en': 'Drink water and relax jaw tension',
    },
    'Take 90-second long exhales': {
      'tr': '90 saniye uzun verişler yap',
      'es': 'Haz exhalaciones largas durante 90 segundos',
      'de': 'Mache 90 Sekunden lange Ausatmungen',
      'en': 'Take 90-second long exhales',
    },
    'Evening Shutdown': {
      'tr': 'Akşam Kapanışı',
      'es': 'Cierre nocturno',
      'de': 'Abendabschluss',
      'en': 'Evening Shutdown',
    },
    'Close the day with light planning and calm transition.': {
      'tr': 'Günü hafif planlama ve sakin geçişle kapat.',
      'es':
          'Cierra el día con planificación ligera y una transición tranquila.',
      'de': 'Beende den Tag mit leichter Planung und ruhigem Übergang.',
      'en': 'Close the day with light planning and calm transition.',
    },
    'Write tomorrow top priority in one line': {
      'tr': 'Yarının en önemli işini tek satırda yaz',
      'es': 'Escribe la prioridad principal de mañana en una línea',
      'de': 'Schreibe die wichtigste Aufgabe für morgen in einer Zeile auf',
      'en': 'Write tomorrow top priority in one line',
    },
    'Do gentle neck release for 2 minutes': {
      'tr': '2 dakika nazik boyun gevşetme yap',
      'es': 'Haz una suave liberación de cuello durante 2 minutos',
      'de': 'Mache 2 Minuten sanfte Nackenlockerung',
      'en': 'Do gentle neck release for 2 minutes',
    },
    'Sit quietly with slow breathing for 3 minutes': {
      'tr': '3 dakika yavaş nefesle sessizce otur',
      'es': 'Siéntate en silencio con respiración lenta durante 3 minutos',
      'de': 'Sitze 3 Minuten ruhig mit langsamer Atmung',
      'en': 'Sit quietly with slow breathing for 3 minutes',
    },
  };

  String categoryBadgeLabel(String category) {
    switch (_code) {
      case 'tr':
        switch (category) {
          case 'health':
            return 'SAĞLIK';
          case 'growth':
            return 'GELİŞİM';
          case 'body':
            return 'VÜCUT';
          case 'calm':
            return 'SAKİN';
          case 'mind':
          default:
            return 'ZİHİN';
        }
      case 'es':
        switch (category) {
          case 'health':
            return 'SALUD';
          case 'growth':
            return 'CRECER';
          case 'body':
            return 'CUERPO';
          case 'calm':
            return 'CALMA';
          case 'mind':
          default:
            return 'MENTE';
        }
      case 'de':
        switch (category) {
          case 'health':
            return 'GESUND';
          case 'growth':
            return 'WACHSTUM';
          case 'body':
            return 'KÖRPER';
          case 'calm':
            return 'RUHE';
          case 'mind':
          default:
            return 'GEIST';
        }
      default:
        switch (category) {
          case 'health':
            return 'HEALTH';
          case 'growth':
            return 'GROWTH';
          case 'body':
            return 'BODY';
          case 'calm':
            return 'CALM';
          case 'mind':
          default:
            return 'MIND';
        }
    }
  }

  // Onboarding Strings
  String get onboardingGoalTitle {
    switch (_code) {
      case 'tr':
        return 'Sparkio\'ya seni ne getirdi?';
      case 'es':
        return '¿Qué te trae a Sparkio?';
      case 'de':
        return 'Was führt dich zu Sparkio?';
      default:
        return 'What brings you to Sparkio?';
    }
  }

  String get onboardingGoalSubtitle {
    switch (_code) {
      case 'tr':
        return 'İlk görev önerin, mümkünse seçtiğin hedefe uygun olur.';
      case 'es':
        return 'La primera tarea sugerida se adaptará a tu objetivo, si es posible.';
      case 'de':
        return 'Dein erster Aufgabenvorschlag passt nach Möglichkeit zu deinem Ziel.';
      default:
        return 'Your first task suggestion will match your goal when possible.';
    }
  }

  String get goalConsistency {
    switch (_code) {
      case 'tr':
        return 'Tutarlılık Kur';
      case 'es':
        return 'Crear constancia';
      case 'de':
        return 'Konstanz aufbauen';
      default:
        return 'Build Consistency';
    }
  }

  String get goalBurnout {
    switch (_code) {
      case 'tr':
        return 'Tükenmişliği Azalt';
      case 'es':
        return 'Reducir agotamiento';
      case 'de':
        return 'Burnout reduzieren';
      default:
        return 'Reduce Burnout';
    }
  }

  String get goalFocus {
    switch (_code) {
      case 'tr':
        return 'Derin Odaklanma';
      case 'es':
        return 'Enfoque profundo';
      case 'de':
        return 'Tiefer Fokus';
      default:
        return 'Deep Focus';
    }
  }

  String get onboardingNameTitle {
    switch (_code) {
      case 'tr':
        return 'Her harika yolculuk bir isimle başlar.';
      case 'es':
        return 'Todo gran viaje comienza con un nombre.';
      case 'de':
        return 'Jede große Reise beginnt mit einem Namen.';
      default:
        return 'Every great journey starts with a name.';
    }
  }

  String get onboardingNameSubtitle {
    switch (_code) {
      case 'tr':
        return 'Bu adı selamlamalarda kullanacağız.';
      case 'es':
        return 'Usaremos tu nombre para saludarte.';
      case 'de':
        return 'Mit diesem Namen begrüßen wir dich.';
      default:
        return 'We’ll use it to greet you.';
    }
  }

  String get onboardingNameHint {
    switch (_code) {
      case 'tr':
        return 'Senin adın';
      case 'es':
        return 'Tu nombre';
      case 'de':
        return 'Dein Name';
      default:
        return 'Your name';
    }
  }

  String get beginJourney {
    switch (_code) {
      case 'tr':
        return 'Yolculuğuma Başla';
      case 'es':
        return 'Comenzar mi viaje';
      case 'de':
        return 'Meine Reise beginnen';
      default:
        return 'Begin My Journey';
    }
  }

  String get onboardingContinue {
    switch (_code) {
      case 'tr':
        return 'Devam et';
      case 'es':
        return 'Continuar';
      case 'de':
        return 'Weiter';
      default:
        return 'Continue';
    }
  }

  String get generatingAnalyzing {
    switch (_code) {
      case 'tr':
        return 'Hedeflerin analiz ediliyor...';
      case 'es':
        return 'Analizando tus objetivos...';
      case 'de':
        return 'Deine Ziele analysieren...';
      default:
        return 'Analyzing your goals...';
    }
  }

  String get generatingCalibrating {
    switch (_code) {
      case 'tr':
        return 'Adaptif motor kalibre ediliyor...';
      case 'es':
        return 'Calibrando motor adaptativo...';
      case 'de':
        return 'Adaptive Engine kalibrieren...';
      default:
        return 'Calibrating adaptive engine...';
    }
  }

  String get generatingBuilding {
    switch (_code) {
      case 'tr':
        return 'Kişiselleştirilmiş rutinin inşa ediliyor...';
      case 'es':
        return 'Construyendo tu rutina personalizada...';
      case 'de':
        return 'Deine personalisierte Routine aufbauen...';
      default:
        return 'Building your personalized routine...';
    }
  }

  String get generatingReady {
    switch (_code) {
      case 'tr':
        return 'Hazır.';
      case 'es':
        return 'Listo.';
      case 'de':
        return 'Bereit.';
      default:
        return 'Ready.';
    }
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (item) => item.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
