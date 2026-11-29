from typing import Dict
from item import Item
from entity import Entity


class Consumable(Item):
    def __init__(
        self,
        name: str,
        description: str,
        dropRate: int,
        rarity: str,
        stats: Dict[str, int] = None,
    ) -> None:
        # Appelle le constructeur de Item en fixant item_type à "consumable"
        super().__init__(name, description, dropRate, rarity, "consumable", stats)

    def Use(self, target: Entity) -> None:
        """Applique les effets du consommable sur la cible (ex: soin)."""
        if "hp" in self.stats:
            target.Heal(self.stats["hp"])
        elif "heal" in self.stats:
            target.Heal(self.stats["heal"])
