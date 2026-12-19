/// Lo que puede llevar el personaje. Precio 0: gratis desde el principio.
class Cosmetic {
  const Cosmetic(this.id, this.slot, this.label, this.price, [this.color = 0]);
  final String id, label;
  final Slot slot;
  final int price;
  final int color;
}

enum Slot {
  hair,
  hairColor,
  skin,
  eyes,
  beard,
  detail,
  top,
  outfit,
  bottom,
  shoes,
  accessory,
  pet,
}

const slotLabels = {
  Slot.hair: 'Peinado',
  Slot.hairColor: 'Color de pelo',
  Slot.skin: 'Piel',
  Slot.eyes: 'Ojos',
  Slot.beard: 'Barba',
  Slot.detail: 'Detalles',
  Slot.top: 'Parte de arriba',
  Slot.outfit: 'Color',
  Slot.bottom: 'Pantalón',
  Slot.shoes: 'Zapatillas',
  Slot.accessory: 'Accesorios',
  Slot.pet: 'Mascota',
};

/// El primero de cada hueco es el que se lleva por defecto.
const cosmetics = [
  Cosmetic('short', Slot.hair, 'Corto', 0),
  Cosmetic('long', Slot.hair, 'Melena', 0),
  Cosmetic('bun', Slot.hair, 'Moño', 0),
  Cosmetic('spiky', Slot.hair, 'De punta', 0),
  Cosmetic('fade', Slot.hair, 'Degradado', 0),
  Cosmetic('curtain', Slot.hair, 'Cortinilla', 0),
  Cosmetic('curly', Slot.hair, 'Rizos', 0),
  Cosmetic('mullet', Slot.hair, 'Mullet', 0),
  Cosmetic('braids', Slot.hair, 'Trenzas', 0),
  Cosmetic('ponytail', Slot.hair, 'Coleta', 0),
  Cosmetic('buzz', Slot.hair, 'Rapado', 0),
  Cosmetic('dark', Slot.hairColor, 'Oscuro', 0, 0xFF2A1B3D),
  Cosmetic('brown', Slot.hairColor, 'Castaño', 0, 0xFF6B4226),
  Cosmetic('blond', Slot.hairColor, 'Rubio', 0, 0xFFE3B857),
  Cosmetic('red', Slot.hairColor, 'Pelirrojo', 0, 0xFFB5481F),
  Cosmetic('pink', Slot.hairColor, 'Rosa', 60, 0xFFFF6FAE),
  Cosmetic('skin1', Slot.skin, 'Clara', 0, 0xFFF9D8BD),
  Cosmetic('skin2', Slot.skin, 'Media', 0, 0xFFF0C29B),
  Cosmetic('skin3', Slot.skin, 'Morena', 0, 0xFFC68A5E),
  Cosmetic('skin4', Slot.skin, 'Oscura', 0, 0xFF8A5636),
  Cosmetic('eyes_dark', Slot.eyes, 'Oscuros', 0, 0xFF1C1410),
  Cosmetic('eyes_brown', Slot.eyes, 'Miel', 0, 0xFF9A5B22),
  Cosmetic('eyes_blue', Slot.eyes, 'Azules', 0, 0xFF2F7FD1),
  Cosmetic('eyes_green', Slot.eyes, 'Verdes', 0, 0xFF2E9E63),
  Cosmetic('eyes_grey', Slot.eyes, 'Grises', 0, 0xFF6F8190),
  Cosmetic('nobeard', Slot.beard, 'Sin barba', 0),
  Cosmetic('stubble', Slot.beard, 'De tres días', 0),
  Cosmetic('mustache', Slot.beard, 'Bigote', 0),
  Cosmetic('goatee', Slot.beard, 'Perilla', 0),
  Cosmetic('fullbeard', Slot.beard, 'Completa', 0),
  Cosmetic('clean', Slot.detail, 'Nada', 0),
  Cosmetic('freckles', Slot.detail, 'Pecas', 0),
  Cosmetic('blush', Slot.detail, 'Colorete', 0),
  Cosmetic('mole', Slot.detail, 'Lunar', 0),
  Cosmetic('tee', Slot.top, 'Camiseta', 0),
  Cosmetic('hoodie', Slot.top, 'Sudadera oversize', 0),
  Cosmetic('jersey', Slot.top, 'Camiseta de fútbol', 90),
  Cosmetic('tracksuit', Slot.top, 'Chándal', 100),
  Cosmetic('bomber', Slot.top, 'Bomber', 140),
  Cosmetic('denim', Slot.top, 'Cazadora vaquera', 150),
  Cosmetic('puffer', Slot.top, 'Plumífero', 220),
  Cosmetic('violet', Slot.outfit, 'Violeta', 0, 0xFF5B16E8),
  Cosmetic('emerald', Slot.outfit, 'Esmeralda', 80, 0xFF0F8F6A),
  Cosmetic('crimson', Slot.outfit, 'Carmesí', 80, 0xFFC02247),
  Cosmetic('onyx', Slot.outfit, 'Ónix', 150, 0xFF1D1D24),
  Cosmetic('gold', Slot.outfit, 'Oro', 400, 0xFFC99A2E),
  Cosmetic('jogger', Slot.bottom, 'Jogger', 0),
  Cosmetic('jeans', Slot.bottom, 'Vaqueros anchos', 0),
  Cosmetic('cargo', Slot.bottom, 'Cargo', 110),
  Cosmetic('shorts', Slot.bottom, 'Bermudas', 60),
  Cosmetic('basic', Slot.shoes, 'Básicas', 0),
  Cosmetic('retro', Slot.shoes, 'Retro', 90),
  Cosmetic('chunky', Slot.shoes, 'Chunky', 150),
  Cosmetic('boots', Slot.shoes, 'Botas', 130),
  Cosmetic('noaccessory', Slot.accessory, 'Nada', 0),
  Cosmetic('glasses', Slot.accessory, 'Gafas', 60),
  Cosmetic('cap', Slot.accessory, 'Gorra', 90),
  Cosmetic('phones', Slot.accessory, 'Cascos', 120),
  Cosmetic('shades', Slot.accessory, 'Gafas de sol', 200),
  Cosmetic('beanie', Slot.accessory, 'Gorro', 80),
  Cosmetic('bucket', Slot.accessory, 'Bucket', 100),
  Cosmetic('chain', Slot.accessory, 'Cadena', 140),
  Cosmetic('nopet', Slot.pet, 'Ninguna', 0),
  Cosmetic('cat', Slot.pet, 'Gato', 250),
  Cosmetic('dog', Slot.pet, 'Perro', 250),
  Cosmetic('spirit', Slot.pet, 'Espíritu', 500),
];

Cosmetic? cosmeticById(String id) =>
    cosmetics.where((c) => c.id == id).firstOrNull;

/// Lo que lleva puesto ahora mismo.
class Look {
  const Look([this.worn = const {}]);
  final Map<String, String> worn;
  Cosmetic of(Slot slot) =>
      cosmeticById(worn[slot.name] ?? '') ??
      cosmetics.firstWhere((c) => c.slot == slot);
  Look wear(Cosmetic c) => Look({...worn, c.slot.name: c.id});
}

enum Rarity { common, rare, epic, legendary }

class ChestPrize {
  const ChestPrize(this.coins, this.rarity, {this.item, this.bonus = 0});
  final int coins;
  final Rarity rarity;
  final Cosmetic? item;

  /// Porcentaje extra por la racha, ya incluido en [coins].
  final int bonus;
}
