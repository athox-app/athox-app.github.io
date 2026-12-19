/// Lo que puede llevar el personaje. Precio 0: gratis desde el principio.
class Cosmetic {
  const Cosmetic(this.id, this.slot, this.label, this.price, [this.color = 0]);
  final String id, label;
  final Slot slot;
  final int price;
  final int color;
}

enum Slot { hair, hairColor, skin, outfit, accessory, pet }

const slotLabels = {
  Slot.hair: 'Peinado',
  Slot.hairColor: 'Color de pelo',
  Slot.skin: 'Piel',
  Slot.outfit: 'Ropa',
  Slot.accessory: 'Accesorios',
  Slot.pet: 'Mascota',
};

/// El primero de cada hueco es el que se lleva por defecto.
const cosmetics = [
  Cosmetic('short', Slot.hair, 'Corto', 0),
  Cosmetic('long', Slot.hair, 'Melena', 0),
  Cosmetic('bun', Slot.hair, 'Moño', 0),
  Cosmetic('spiky', Slot.hair, 'De punta', 0),
  Cosmetic('dark', Slot.hairColor, 'Oscuro', 0, 0xFF2A1B3D),
  Cosmetic('brown', Slot.hairColor, 'Castaño', 0, 0xFF6B4226),
  Cosmetic('blond', Slot.hairColor, 'Rubio', 0, 0xFFE3B857),
  Cosmetic('red', Slot.hairColor, 'Pelirrojo', 0, 0xFFB5481F),
  Cosmetic('pink', Slot.hairColor, 'Rosa', 60, 0xFFFF6FAE),
  Cosmetic('skin1', Slot.skin, 'Clara', 0, 0xFFF9D8BD),
  Cosmetic('skin2', Slot.skin, 'Media', 0, 0xFFF0C29B),
  Cosmetic('skin3', Slot.skin, 'Morena', 0, 0xFFC68A5E),
  Cosmetic('skin4', Slot.skin, 'Oscura', 0, 0xFF8A5636),
  Cosmetic('violet', Slot.outfit, 'Violeta', 0, 0xFF5B16E8),
  Cosmetic('emerald', Slot.outfit, 'Esmeralda', 80, 0xFF0F8F6A),
  Cosmetic('crimson', Slot.outfit, 'Carmesí', 80, 0xFFC02247),
  Cosmetic('onyx', Slot.outfit, 'Ónix', 150, 0xFF1D1D24),
  Cosmetic('gold', Slot.outfit, 'Oro', 400, 0xFFC99A2E),
  Cosmetic('noaccessory', Slot.accessory, 'Nada', 0),
  Cosmetic('glasses', Slot.accessory, 'Gafas', 60),
  Cosmetic('cap', Slot.accessory, 'Gorra', 90),
  Cosmetic('phones', Slot.accessory, 'Cascos', 120),
  Cosmetic('shades', Slot.accessory, 'Gafas de sol', 200),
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
