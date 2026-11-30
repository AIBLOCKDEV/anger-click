// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Anger Click';

  @override
  String get appTagline =>
      'Registra tus episodios de ira para mejorar tu autocontrol';

  @override
  String get actionExportCsv => 'Exportar CSV';

  @override
  String get actionFullHistory => 'Historial completo';

  @override
  String get actionSettings => 'Ajustes';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionSkip => 'Omitir';

  @override
  String get actionPrevious => 'Anterior';

  @override
  String get actionNext => 'Siguiente';

  @override
  String get actionGetStarted => 'Comenzar';

  @override
  String get actionUnderstand => 'Entendido';

  @override
  String get currentStatusTitle => 'Estado actual';

  @override
  String get clickWhenAngry => 'Pulsa cuando sientas ira';

  @override
  String episodesTodayLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodios hoy',
      one: 'episodio hoy',
    );
    return '$_temp0';
  }

  @override
  String get zenModeButton => 'Modo Zen';

  @override
  String get yourProgressTitle => 'Tu progreso';

  @override
  String dailyLimitLabel(int goal) {
    return 'Meta diaria ($goal)';
  }

  @override
  String get statusCooldownActive =>
      'Pausa protectora recomendada — prueba un respiro guiado.';

  @override
  String get statusDangerZone =>
      'Tensión alta hoy — haz una pausa antes de reaccionar.';

  @override
  String get statusOverLimit =>
      'Superaste tu meta diaria. Sé amable contigo hoy.';

  @override
  String get statusReachedLimit =>
      'Alcanzaste tu meta diaria. Busca un momento de calma.';

  @override
  String get statusApproachingLimit =>
      'Te acercas a tu meta diaria. Respira profundo un momento.';

  @override
  String get statusNormalDay =>
      'Un mal momento no define tu día — tómalo con calma.';

  @override
  String get statusZeroToday =>
      '¡Excelente! Hoy no registraste episodios de ira.';

  @override
  String get statThisWeek => 'esta semana';

  @override
  String get statThisMonth => 'este mes';

  @override
  String get statThisYear => 'este año';

  @override
  String get statDayStreak => 'días en racha';

  @override
  String levelLabel(int level) {
    return 'Nivel $level';
  }

  @override
  String xpProgressLabel(int xp, int nextXp) {
    return '$xp / $nextXp XP';
  }

  @override
  String get trendsTitle => 'Tendencias';

  @override
  String get timeframeDaily => 'Diario';

  @override
  String get timeframeWeekly => 'Semanal';

  @override
  String get timeframeMonthly => 'Mensual';

  @override
  String get timeframeYearly => 'Anual';

  @override
  String get topTriggersTitle => 'Tus detonantes principales';

  @override
  String get noTriggerDataYet => 'Aún no hay detonantes';

  @override
  String get noChartDataYet => 'Sin datos en este período';

  @override
  String get recentHistoryTitle => 'Historial reciente';

  @override
  String get seeAllHistory => 'Ver todo';

  @override
  String get noRecordsYet => 'Aún no hay registros';

  @override
  String get getCoachAdviceTooltip => 'Consejo del Coach';

  @override
  String get gratitudeTitle => 'Diario de gratitud';

  @override
  String get yesterdayGratitudeLabel => 'Ayer agradeciste por:';

  @override
  String get todayGratitudePrompt => '¿Qué agradeces hoy?';

  @override
  String get gratitudeHint => 'Escribe algo positivo...';

  @override
  String get saveTodayEntry => 'Guardar entrada de hoy';

  @override
  String get updateTodayEntry => 'Actualizar entrada de hoy';

  @override
  String get gratitudeSavedSnack => '¡Gratitud guardada!';

  @override
  String get viewPastGratitude => 'Ver anteriores';

  @override
  String get noPastGratitude => 'Aún no tienes entradas anteriores.';

  @override
  String get recordEpisodeTitle => 'Registrar episodio';

  @override
  String get editEpisodeTitle => 'Editar episodio';

  @override
  String get intensityLabel => 'Intensidad (1-10)';

  @override
  String get notesOptionalLabel => 'Notas (opcional, solo en tu teléfono)';

  @override
  String get notesHint => '¿Qué detonó tu molestia? ¿Cómo lo manejaste?';

  @override
  String get triggersLabel => 'Detonantes';

  @override
  String get addCustomTriggerHint => 'Agregar detonante propio';

  @override
  String get triggerWork => 'Trabajo';

  @override
  String get triggerFamily => 'Familia';

  @override
  String get triggerTraffic => 'Tráfico';

  @override
  String get triggerMoney => 'Dinero';

  @override
  String get triggerHealth => 'Salud';

  @override
  String get triggerSleep => 'Sueño';

  @override
  String get triggerSocial => 'Social';

  @override
  String get triggerOther => 'Otro';

  @override
  String get highIntensitySnack =>
      'Respira un momento: tu bienestar va primero.';

  @override
  String get viewCoachAction => 'Coach';

  @override
  String get intensityTenTitle => '¡Nivel 10!';

  @override
  String get intensityTenSubtitle =>
      'Respira profundo. Aquí tienes un respiro rápido.';

  @override
  String get intensityTenSmileFallback => '¡Sonríe y respira!';

  @override
  String get intensityTenActionCoach => 'Ver consejo del Coach';

  @override
  String get intensityTenActionZen => 'Abrir Modo Zen';

  @override
  String get intensityTenGotIt => 'Entendido';

  @override
  String get cooldownTitle => 'Pausa protectora';

  @override
  String cooldownBody(int count, int goal) {
    return 'Registraste $count episodios hoy (por encima de tu meta de $goal). Tomarte 60 segundos para respirar ayuda a regular el sistema nervioso.';
  }

  @override
  String get cooldownOpenZen => 'Hacer pausa de respiración';

  @override
  String get cooldownLogAnyway => 'Registrar de todos modos';

  @override
  String get zenPatternBox => 'Cuadrada 4-4-4-4';

  @override
  String get zenPatternCalm => 'Calma 4-4-6';

  @override
  String get zenPatternDeep => 'Profunda 4-7-8';

  @override
  String get zenInhale => 'Inhala...';

  @override
  String get zenHold => 'Mantén...';

  @override
  String get zenExhale => 'Exhala...';

  @override
  String zenCyclesCompleted(int count) {
    return '$count ciclos completados';
  }

  @override
  String get coachTitle => 'Coach en tu dispositivo';

  @override
  String get coachSubtitle => 'Análisis privado de patrones • motor local \$0';

  @override
  String get coachPatternLabel => 'Patrón observado';

  @override
  String get coachActionLabel => 'Siguiente paso sugerido';

  @override
  String get coachTryZen => 'Iniciar respiración sugerida';

  @override
  String get insightTitle => 'Análisis de tus últimos 7 episodios';

  @override
  String get insightDismiss => 'Entendido';

  @override
  String get onboardingWelcome => '¡Bienvenido a Anger Click!';

  @override
  String get onboardingStep1Title => 'Registra tus episodios';

  @override
  String get onboardingStep1Desc =>
      'Pulsa el botón central cuando suba la molestia. Añade detonantes y notas privadas para entender tus patrones.';

  @override
  String get onboardingStep2Title => 'Visualiza tu progreso';

  @override
  String get onboardingStep2Desc =>
      'Consulta tendencias diarias, semanales, mensuales y anuales, cuida tu racha bajo tu meta y sube de nivel.';

  @override
  String get onboardingStep3Title => 'Regula y agradece';

  @override
  String get onboardingStep3Desc =>
      'Usa el Modo Zen guiado, el coach local inteligente y el diario de gratitud para recuperar la calma.';

  @override
  String get onboardingStep4Title => 'Tu privacidad va primero';

  @override
  String get onboardingStep4Desc =>
      'Tus notas y gratitud jamás salen de tu teléfono. Si lo deseas, puedes compartir estadísticas anónimas (sin nombres ni textos) para entrenar futuras mejoras de autocontrol.';

  @override
  String get telemetryOptInSwitch => 'Compartir estadísticas anónimas';

  @override
  String get telemetryOptInSubtitle =>
      'Sin nombres, notas ni diarios. Puedes cambiarlo en Ajustes.';

  @override
  String get upgradeConsentTitle => 'Analítica con privacidad total';

  @override
  String get upgradeConsentBody =>
      'Anger Click ahora permite aportar estadísticas anónimas opcionales (intensidad, hora, detonantes genéricos y sesiones Zen) para análisis e IA futura. Tus notas privadas, gratitud e identidad NUNCA salen de tu teléfono.';

  @override
  String get upgradeConsentAccept => 'Sí, compartir anónimamente';

  @override
  String get upgradeConsentDecline => 'Ahora no';

  @override
  String get resetModalTitle => '¿Borrar todos los datos?';

  @override
  String get resetModalBody =>
      'Esto eliminará permanentemente tu historial local, gratitud, rachas y XP. No se puede deshacer.';

  @override
  String get resetDeleteCloudCheckbox =>
      'Eliminar también mis eventos anónimos en la nube';

  @override
  String get resetConfirm => 'Sí, borrar todo';

  @override
  String get resetCompletedSnack =>
      'Todos los datos locales fueron eliminados.';

  @override
  String get fullHistoryTitle => 'Historial completo';

  @override
  String get filterAllTriggers => 'Todos los detonantes';

  @override
  String filterMinIntensity(int min) {
    return 'Intensidad mín: $min+';
  }

  @override
  String get confirmDeleteEpisodeTitle => '¿Eliminar episodio?';

  @override
  String get confirmDeleteEpisodeBody =>
      'Se quitará este registro de tu historial local y se actualizarán tus métricas.';

  @override
  String get episodeDeletedSnack => 'Episodio eliminado';

  @override
  String get episodeUpdatedSnack => 'Episodio actualizado';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionGoals => 'Metas y detonantes';

  @override
  String get settingsDailyGoal => 'Meta diaria de episodios';

  @override
  String get settingsDailyGoalSubtitle =>
      'Se usa para rachas, XP y alertas de pausa protectora';

  @override
  String get settingsCustomTriggers => 'Detonantes propios (solo locales)';

  @override
  String get settingsCustomTriggersSubtitle =>
      'Se envían como código genérico \'custom\' si activas estadísticas anónimas';

  @override
  String get settingsSectionAppearance => 'Idioma y apariencia';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLangSystem => 'Sistema';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsLangEs => 'Español';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsSectionPrivacy => 'Privacidad y dataset anónimo IA';

  @override
  String get settingsTelemetryToggle => 'Compartir datos de uso anónimos';

  @override
  String get settingsTelemetrySubtitle =>
      'Solo envía intensidad, hora, detonantes genéricos y ciclos Zen bajo un ID aleatorio.';

  @override
  String settingsPendingQueue(int count) {
    return '$count eventos anónimos pendientes por sincronizar';
  }

  @override
  String get settingsRotateCohort => 'Rotar ID anónimo';

  @override
  String get settingsRotateCohortSubtitle =>
      'Genera un nuevo ID aleatorio para desvincular eventos futuros de los anteriores.';

  @override
  String get settingsRotateCohortDone => 'ID anónimo rotado.';

  @override
  String get settingsDeleteCloud => 'Eliminar datos anónimos en la nube';

  @override
  String get settingsDeleteCloudSubtitle =>
      'Solicita borrar todos los eventos asociados a tu ID anónimo actual.';

  @override
  String get settingsDeleteCloudDone =>
      'Solicitud de borrado en la nube registrada.';

  @override
  String get settingsSectionBackup => 'Portabilidad de datos';

  @override
  String get settingsExportCsv => 'Exportar episodios (CSV)';

  @override
  String get settingsExportJson => 'Exportar respaldo completo (JSON)';

  @override
  String get settingsRestoreJson => 'Restaurar respaldo (JSON)';

  @override
  String get settingsRestoreConfirmTitle => '¿Reemplazar datos locales?';

  @override
  String get settingsRestoreConfirmBody =>
      'Restaurar un respaldo reemplaza tus episodios, gratitud, sesiones Zen y rachas actuales.';

  @override
  String get settingsRestoreSuccess => 'Respaldo restaurado correctamente.';

  @override
  String get settingsRestoreError =>
      'No se pudo restaurar: formato de archivo inválido.';

  @override
  String get settingsExportSuccess => 'Exportación lista.';

  @override
  String get settingsExportFailed => 'No se pudo completar la exportación.';

  @override
  String get weekdayMon => 'Lun';

  @override
  String get weekdayTue => 'Mar';

  @override
  String get weekdayWed => 'Mié';

  @override
  String get weekdayThu => 'Jue';

  @override
  String get weekdayFri => 'Vie';

  @override
  String get weekdaySat => 'Sáb';

  @override
  String get weekdaySun => 'Dom';

  @override
  String get monthJan => 'Ene';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Abr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Ago';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dic';
}
