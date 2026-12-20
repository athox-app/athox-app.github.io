/// Muebles de la habitación. Cada uno quita parte del desorden.
class Furniture {
  const Furniture(this.id, this.label, this.price);
  final String id, label;
  final int price;
}

const furniture = [
  Furniture('room_bed', 'Cama hecha', 30),
  Furniture('room_rug', 'Alfombra', 50),
  Furniture('room_plant', 'Planta', 60),
  Furniture('room_poster', 'Póster', 60),
  Furniture('room_lamp', 'Lámpara', 80),
  Furniture('room_window', 'Ventanal', 120),
  Furniture('room_desk', 'Escritorio', 150),
  Furniture('room_lights', 'Guirnalda', 90),
  Furniture('room_guitar', 'Guitarra', 180),
  Furniture('room_shelf', 'Vitrina de trofeos', 220),
  Furniture('room_console', 'Zona gaming', 260),
  Furniture('room_aquarium', 'Acuario', 350),
];

class Challenge {
  const Challenge(this.id, this.title, this.rule, this.badge);
  final String id, title, rule, badge;
  static const days = 30;
}

const challengeCatalog = [
  Challenge(
    'mornings',
    'Mañanas sin redes',
    'No abrir redes la primera hora del día.',
    'Amanecer limpio',
  ),
  Challenge(
    'move',
    'Muévete cada día',
    'Al menos 20 minutos de movimiento.',
    'Imparable',
  ),
  Challenge('read', 'Lectura diaria', 'Leer algo cada día.', 'Mente de acero'),
  Challenge(
    'sleep',
    'Dormir a tu hora',
    'En la cama antes de las 12.',
    'Señor del sueño',
  ),
];
