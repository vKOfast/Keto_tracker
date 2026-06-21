// Modelo para almacenar los mensajes de notificación según la racha
class NotificationMessage {
  // Lista de todos los mensajes disponibles
  static const List<String> allMessages = [
    '🥓 El queso preguntó por ti. Dice que ya ni lo visitas.',
    '🥑 Tu aguacate está preocupado. Lleva horas sin verte.',
    '🍳 Los huevos están listos. Tú aparentemente no.',
    '🥩 Las proteínas están trabajando. ¿Y tú?',
    '🏋️ Tu rutina te extraña más que tu ex.',
    '💪 Tus músculos siguen esperando instrucciones.',
    '🔥 La racha está viva... por ahora.',
    '😴 La caminata al refrigerador no cuenta como cardio.',
    '🍔 La hamburguesa ya celebró tu ausencia.',
    '🍟 Hoy ganaron las papitas.',
    '🌮 Tu progreso pidió vacaciones sin autorización.',
    '⚖️ La báscula sigue esperando su momento de fama.',
    '🥲 Tus ejercicios preguntaron si te cambiaste de gimnasio.',
    '😅 El sofá reportó actividad sospechosa: sigues ahí.',
    '🍗 El pollo ya hizo más esfuerzo que tú hoy.',
    '🥚 Los huevos están decepcionados, pero aún creen en ti.',
    '🏃 Tu versión fitness sigue esperando su oportunidad.',
    '🔥 No rompas la racha por culpa de cinco minutos de flojera.',
    '🍕 La pizza está ganando esta batalla.',
    '😎 Un entrenamiento hoy evita muchas excusas mañana.',
    '🥓 El tocino hizo su parte. Ahora te toca a ti.',
    '💀 Tu rutina está entrando en estado crítico.',
    '📈 El progreso no se construye viendo videos de motivación.',
    '😏 Nadie se puso en forma por accidente.',
    '🏆 Tu yo del futuro está observando tus decisiones.',
    '🍩 La dona ya está calentando para entrar al partido.',
    '🥩 Tu dieta keto está preguntando dónde te metiste.',
    '😬 La racha está a una excusa de desaparecer.',
    '🚨 Se detectó una peligrosa falta de sentadillas.',
    '🏋️ El gimnasio no puede hacer las repeticiones por ti.',
    '🥲 Hasta la app pensó que la habías abandonado.',
    '📅 Hoy todavía cuenta. Mañana ya veremos.',
    '🔥 Cada día suma. Cada excusa también.',
    '🍔 La comida chatarra está organizando una fiesta en tu honor.',
    '💪 Tus bíceps enviaron una solicitud de atención urgente.',
    '🥑 El aguacate sigue creyendo en ti. No lo decepciones.',
    '⚡ Cinco minutos de ejercicio son mejores que cero.',
    '😴 Tu cama ya tuvo suficiente protagonismo por hoy.',
    '🎯 Un registro hoy mantiene viva la misión.',
    '🔥 Tu racha está en tus manos. Literalmente.',
  ];

  // Mensajes para racha > 3 días
  static const List<String> streakGreat = [
    '🔥 Llevas varios días seguidos. No arruines una buena historia.',
    '🔥 Tu racha está creciendo. Sigue así.',
    '🔥 Hoy puede ser otro día de victoria.',
  ];

  // Mensajes para racha > 7 días
  static const List<String> streakEpic = [
    '🏆 Ya llegaste más lejos que la mayoría.',
    '🏆 Tu disciplina empieza a dar resultados.',
    '🏆 Lo difícil ya no es empezar, es detenerte.',
  ];

  // Mensajes para racha = 0
  static const List<String> streakBroken = [
    '🍔 La hamburguesa tomó el control.',
    '🍟 Hoy no fue el mejor día, mañana sí puede serlo.',
    '🥲 La racha cayó, pero la misión continúa.',
  ];

  // Seleccionar un mensaje según la racha actual
  static String selectMessageByStreak(int streak) {
    if (streak == 0) {
      return streakBroken[streak % streakBroken.length];
    } else if (streak > 7) {
      return streakEpic[streak % streakEpic.length];
    } else if (streak > 3) {
      return streakGreat[streak % streakGreat.length];
    } else {
      return allMessages[streak % allMessages.length];
    }
  }

  // Obtener un mensaje aleatorio evitando repetir el anterior
  static String getRandomMessage(String? lastMessage) {
    String randomMessage;
    do {
      randomMessage =
          allMessages[(DateTime.now().microsecond) % allMessages.length];
    } while (randomMessage == lastMessage && allMessages.length > 1);
    return randomMessage;
  }
}
