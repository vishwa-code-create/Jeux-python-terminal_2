import random
from typing import List
from enemy import Enemy
from consumable import Consumable
from equipable import Equipable
from db_sqlite import get_monsters_for_vague, get_monster_dropables


class Vague:
    def __init__(self) -> None:
        self.vague_actuelle: int = 1
        self.monsters: List[Enemy] = []

    def PickEnemies(self, vague: "Vague") -> None:
        """Génère 3 ennemis adaptés à la difficulté de la vague depuis SQLite."""
        difficulte = vague.GetDifficulty()
        self.monsters.clear()
        monstres_dispo = get_monsters_for_vague(vague.vague_actuelle)
        
        for _ in range(3):
            data = random.choice(monstres_dispo)
            loots = []
            for drop in get_monster_dropables(data["id"]):
                stats = {
                    "hp": drop["stat_hp"] or 0,
                    "attack": drop["stat_attack"] or 0,
                    "defense": drop["stat_defense"] or 0,
                }
                if drop["consumable"]:
                    loots.append(Consumable(drop["name"], drop["description"] or "", int(drop["drop_rate"] * 100), drop["rarity_name"], stats))
                else:
                    loots.append(Equipable(drop["name"], drop["description"] or "", int(drop["drop_rate"] * 100), drop["rarity_name"], drop["item_type"], stats))

            ennemi = Enemy(
                name=data["name"],
                maxHp=data["hp"] + difficulte * 10,
                attack=data["attack"] + difficulte * 2,
                defense=data["defense"],
                dropables=loots,
            )
            self.monsters.append(ennemi)

    def PlayVague(self) -> None:
        """Déroule le combat de la vague tant que des monstres sont en vie."""
        print(f"--- Début de la vague {self.vague_actuelle} ---")
        
        while any(monster.IsAlive() for monster in self.monsters):
            for monster in self.monsters:
                if monster.IsAlive():
                    monster.PlayTurn()
            break  

        print(f"Vague {self.vague_actuelle} terminée !")
        self.vague_actuelle += 1

    def GetDifficulty(self) -> int:
        """Calcule et renvoie le niveau de difficulté selon le numéro de la vague."""
        return self.vague_actuelle
