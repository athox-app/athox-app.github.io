/// Lecciones de tres minutos con una pregunta al final.
class Lesson {
  const Lesson(
    this.id,
    this.title,
    this.body,
    this.question,
    this.options,
    this.right,
  );
  final String id, title, body, question;
  final List<String> options;
  final int right;
}

const lessons = [
  Lesson(
    'money',
    'Guarda antes de gastar',
    'Cuando te llegue dinero, aparta primero una parte, aunque sea el 10 %. Lo que queda es para gastar.\n\nAntes de una compra que no esperabas, espera un día. Muchas veces las ganas se pasan.',
    '¿Cuándo conviene apartar el ahorro?',
    ['Al final, con lo que sobre', 'Nada más recibirlo', 'Solo si sobra mucho'],
    1,
  ),
  Lesson(
    'no',
    'Decir que no',
    'Puedes negarte sin dar mil explicaciones: «No, gracias, no me apetece».\n\nSi insisten, repite lo mismo con calma. Quien te aprecia lo respetará.',
    'Si siguen insistiendo, ¿qué haces?',
    ['Ceder para no quedar mal', 'Repetirlo con calma', 'Insultar'],
    1,
  ),
  Lesson(
    'anger',
    'Cuando te enfadas',
    'El enfado sube muy rápido y baja en unos minutos si no lo alimentas. Aléjate, bebe agua y respira.\n\nHabla después, contando lo que sentiste, sin atacar.',
    '¿Cuál es mejor?',
    [
      '«Eres un egoísta»',
      '«Me ha molestado que no me avisaras»',
      'No volver a hablarle',
    ],
    1,
  ),
  Lesson(
    'talk',
    'Hablar en público',
    'Los nervios son normales. Prepara solo tres ideas y la primera frase de memoria.\n\nHabla más despacio de lo que crees y mira a una persona amable.',
    '¿Qué ayuda más?',
    [
      'Memorizar todo palabra por palabra',
      'Tres ideas claras y ensayar',
      'Improvisar',
    ],
    1,
  ),
  Lesson(
    'phone',
    'Tu móvil y tú',
    'Las apps están hechas para que sigas mirando. No es que te falte voluntad.\n\nQuita avisos, deja el móvil fuera del cuarto al dormir y pon un rato fijo para redes.',
    '¿Dónde mejor dejar el móvil por la noche?',
    ['Bajo la almohada', 'Fuera del cuarto', 'En la cama, en silencio'],
    1,
  ),
  Lesson(
    'scam',
    'No caigas en estafas',
    'Desconfía de las prisas, los premios y quien pide contraseñas o códigos. Nadie legítimo te los pide por mensaje.\n\nAnte la duda, no toques el enlace y pregunta.',
    'Te piden el código que te acaba de llegar. ¿Qué haces?',
    ['Darlo si parece del banco', 'No darlo nunca', 'Darlo si es un amigo'],
    1,
  ),
  Lesson(
    'listen',
    'Escuchar de verdad',
    'Deja el móvil, mira a la persona y no prepares tu respuesta mientras habla.\n\nPregunta «¿quieres consejo o solo contarlo?». Cambia mucho la conversación.',
    '¿Qué es escuchar bien?',
    [
      'Dar consejo enseguida',
      'Atender y preguntar qué necesita',
      'Contar algo tuyo parecido',
    ],
    1,
  ),
  Lesson(
    'habit',
    'Cómo se crea un hábito',
    'Hazlo tan pequeño que no puedas decir que no y pégalo a algo que ya haces: «después de lavarme los dientes, leo una página».\n\nSi fallas un día, sigue al siguiente.',
    'Fallas un día. ¿Qué haces?',
    ['Empezar de cero el mes que viene', 'Seguir al día siguiente', 'Dejarlo'],
    1,
  ),
];
