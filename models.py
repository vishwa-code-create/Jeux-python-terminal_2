import sqlite3
from dataclasses import dataclass
from typing import Dict, List, Any, Optional, TYPE_CHECKING

if TYPE_CHECKING:
    from game_classes import Enemy, Equipable, Consumable


@dataclass
class CharacterDB:
    name: str
    hp: int
    defense: int
    attack: int

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "defense": self.defense,
            "attack": self.attack
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "CharacterDB":
        return cls(
            name=data["name"],
            hp=data["hp"],
            defense=data["defense"],
            attack=data["attack"]
        )

    @classmethod
    def find_by_name(cls, db: sqlite3.Connection, name: str) -> Optional["CharacterDB"]:
        row = db.execute("SELECT * FROM characters WHERE name = ?", (name,)).fetchone()
        return cls.from_dict(dict(row)) if row else None

    @classmethod
    def find_all(cls, db: sqlite3.Connection) -> List["CharacterDB"]:
        rows = db.execute("SELECT * FROM characters").fetchall()
        return [cls.from_dict(dict(row)) for row in rows]


@dataclass
class MonsterDB:
    name: str
    hp: int
    defense: int
    attack: int
    dropable: List["Item"]

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "defense": self.defense,
            "attack": self.attack,
            "dropable": [item.name for item in self.dropable]
        }

    @classmethod
    def from_dict(cls, db: sqlite3.Connection, data: Dict[str, Any]) -> "MonsterDB":
        drop_rows = db.execute(
            """
            SELECT i.name
            FROM items i
            JOIN monster_dropables md ON i.id = md.item_id
            WHERE md.monster_id = ?
            """,
            (data["id"],)
        ).fetchall()
        return cls(
            name=data["name"],
            hp=data["hp"],
            defense=data["defense"],
            attack=data["attack"],
            dropable=[Item.get_from_name(db, row["name"]) for row in drop_rows]
        )

    @classmethod
    def find_all(cls, db: sqlite3.Connection) -> List["MonsterDB"]:
        rows = db.execute("SELECT * FROM monsters").fetchall()
        return [cls.from_dict(db, dict(row)) for row in rows]

    @classmethod
    def find_by_name(cls, db: sqlite3.Connection, name: str) -> Optional["MonsterDB"]:
        row = db.execute("SELECT * FROM monsters WHERE name = ?", (name,)).fetchone()
        return cls.from_dict(db, dict(row)) if row else None

    def to_enemy(self, db: sqlite3.Connection, difficulty: "Difficulty") -> "Enemy":
        from game_classes import Enemy

        hp = int(self.hp * difficulty.health_multiplier)
        return Enemy(
            name=self.name,
            hp=hp,
            max_hp=hp,
            attack=int(self.attack * difficulty.attack_multiplier),
            defense=int(self.defense * difficulty.defense_multiplier),
            dropables=[item.to_game_item(db, difficulty.item_multiplier)
                       for item in self.dropable]
        )


@dataclass
class ScoreDB:
    player_name: str
    score: int

    def __dict__(self):
        return {
            "player_name": self.player_name,
            "score": self.score
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "ScoreDB":
        return cls(player_name=data["player_name"], score=data["score"])

    @classmethod
    def get_leaderboard(cls, db: sqlite3.Connection, limit: int = 10) -> List["ScoreDB"]:
        rows = db.execute(
            "SELECT player_name, score FROM score ORDER BY score DESC LIMIT ?",
            (limit,)
        ).fetchall()
        return [cls.from_dict(dict(row)) for row in rows]

    def save(self, db: sqlite3.Connection) -> None:
        db.execute(
            "INSERT INTO score (player_name, score) VALUES (?, ?)",
            (self.player_name, self.score)
        )
        db.commit()


@dataclass
class CharacterSaveDB:
    name: str
    hp: int
    equipement: List["Item"]

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp,
            "equipement": [item.name for item in self.equipement]
        }

    @classmethod
    def from_dict(cls, db: sqlite3.Connection, data: Dict[str, Any]) -> "CharacterSaveDB":
        equip_rows = db.execute(
            """
            SELECT i.name
            FROM items i
            JOIN save_character_equipements sce ON i.id = sce.item_id
            WHERE sce.save_character_id = ?
            """,
            (data["id"],)
        ).fetchall()
        return cls(
            name=data["name"],
            hp=data["hp"],
            equipement=[Item.get_from_name(db, row["name"]) for row in equip_rows]
        )


@dataclass
class MonsterSaveDB:
    name: str
    hp: int

    def __dict__(self):
        return {
            "name": self.name,
            "hp": self.hp
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "MonsterSaveDB":
        return cls(name=data["name"], hp=data["hp"])


@dataclass
class SaveDB:
    player_name: str
    score: int
    equipe: List[CharacterSaveDB]
    monsters: List[MonsterSaveDB]
    inventaire: List["Item"]
    vague_actuelle: int = 1

    def __dict__(self):
        return {
            "player_name": self.player_name,
            "score": self.score,
            "vague_actuelle": self.vague_actuelle,
            "equipe": [char.__dict__() for char in self.equipe],
            "monsters": [mon.__dict__() for mon in self.monsters],
            "inventaire": [item.name for item in self.inventaire]
        }

    @classmethod
    def from_dict(cls, db: sqlite3.Connection, data: Dict[str, Any]) -> "SaveDB":
        save_id = data["id"]

        char_rows = db.execute(
            """
            SELECT sc.id, c.name, sc.hp
            FROM save_characters sc
            JOIN characters c ON sc.character_id = c.id
            WHERE sc.save_id = ?
            """,
            (save_id,)
        ).fetchall()

        mon_rows = db.execute(
            "SELECT name, hp FROM save_monsters WHERE save_id = ?",
            (save_id,)
        ).fetchall()

        inv_rows = db.execute(
            """
            SELECT i.name
            FROM items i
            JOIN save_inventory si ON i.id = si.item_id
            WHERE si.save_id = ?
            """,
            (save_id,)
        ).fetchall()

        return cls(
            player_name=data["player_name"],
            score=data.get("score", 0),
            vague_actuelle=data.get("vague_actuelle", 1),
            equipe=[CharacterSaveDB.from_dict(db, dict(row)) for row in char_rows],
            monsters=[MonsterSaveDB.from_dict(dict(row)) for row in mon_rows],
            inventaire=[Item.get_from_name(db, row["name"]) for row in inv_rows]
        )

    @classmethod
    def find_all(cls, db: sqlite3.Connection) -> List["SaveDB"]:
        rows = db.execute("SELECT * FROM saves ORDER BY player_name ASC").fetchall()
        return [cls.from_dict(db, dict(row)) for row in rows]

    @classmethod
    def find_by_player(cls, db: sqlite3.Connection, player_name: str) -> Optional["SaveDB"]:
        row = db.execute("SELECT * FROM saves WHERE player_name = ?", (player_name,)).fetchone()
        return cls.from_dict(db, dict(row)) if row else None

    def save(self, db: sqlite3.Connection) -> None:
        self.delete(db, self.player_name)

        cursor = db.cursor()
        cursor.execute(
            "INSERT INTO saves (player_name, score, vague_actuelle) VALUES (?, ?, ?)",
            (self.player_name, self.score, self.vague_actuelle)
        )
        save_id = cursor.lastrowid

        for char in self.equipe:
            char_row = db.execute("SELECT id FROM characters WHERE name = ?", (char.name,)).fetchone()
            if char_row:
                cursor.execute(
                    "INSERT INTO save_characters (save_id, character_id, hp) VALUES (?, ?, ?)",
                    (save_id, char_row["id"], char.hp)
                )
                save_char_id = cursor.lastrowid
                for eq in char.equipement:
                    item_row = db.execute("SELECT id FROM items WHERE name = ?", (eq.name,)).fetchone()
                    if item_row:
                        cursor.execute(
                            "INSERT INTO save_character_equipements (save_character_id, item_id) VALUES (?, ?)",
                            (save_char_id, item_row["id"])
                        )

        for mon in self.monsters:
            base_name = mon.name.split(" ")[0]
            mon_row = db.execute(
                "SELECT id FROM monsters WHERE name = ? OR name = ?",
                (mon.name, base_name)
            ).fetchone()
            if mon_row:
                cursor.execute(
                    "INSERT INTO save_monsters (save_id, monster_id, name, hp) VALUES (?, ?, ?, ?)",
                    (save_id, mon_row["id"], mon.name, mon.hp)
                )

        for item in self.inventaire:
            item_row = db.execute("SELECT id FROM items WHERE name = ?", (item.name,)).fetchone()
            if item_row:
                cursor.execute(
                    "INSERT INTO save_inventory (save_id, item_id) VALUES (?, ?)",
                    (save_id, item_row["id"])
                )

        db.commit()

    @classmethod
    def delete(cls, db: sqlite3.Connection, player_name: str) -> None:
        save_row = db.execute("SELECT id FROM saves WHERE player_name = ?", (player_name,)).fetchone()
        if save_row:
            save_id = save_row["id"]
            db.execute(
                """
                DELETE FROM save_character_equipements
                WHERE save_character_id IN (SELECT id FROM save_characters WHERE save_id = ?)
                """,
                (save_id,)
            )
            db.execute("DELETE FROM save_characters WHERE save_id = ?", (save_id,))
            db.execute("DELETE FROM save_monsters WHERE save_id = ?", (save_id,))
            db.execute("DELETE FROM save_inventory WHERE save_id = ?", (save_id,))
            db.execute("DELETE FROM saves WHERE id = ?", (save_id,))
            db.commit()


@dataclass
class Item:
    name: str
    item_type: str
    rarity: str
    effect: Dict[str, int]
    consumable: bool

    def __dict__(self):
        return {
            "name": self.name,
            "item_type": self.item_type,
            "rarity": self.rarity,
            "effect": self.effect,
            "consumable": self.consumable
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "Item":
        effect: Dict[str, int] = {}
        if data.get("stat_hp"):
            effect["hp"] = data["stat_hp"]
        if data.get("stat_attack"):
            effect["attack"] = data["stat_attack"]
        if data.get("stat_defense"):
            effect["defense"] = data["stat_defense"]

        return cls(
            name=data["name"],
            item_type=data["item_type"],
            rarity=data["rarity_name"],
            effect=effect,
            consumable=bool(data["consumable"])
        )

    @classmethod
    def get_drop_rate(cls, db: sqlite3.Connection, rarity: str) -> float:
        row = db.execute("SELECT drop_rate FROM rarities WHERE name = ?", (rarity,)).fetchone()
        if row is None:
            raise ValueError(f"Rareté inconnue : {rarity}")
        return float(row["drop_rate"])

    @classmethod
    def get_from_name(cls, db: sqlite3.Connection, name: str) -> "Item":
        row = db.execute(
            """
            SELECT i.*, r.name AS rarity_name
            FROM items i
            JOIN rarities r ON i.rarity_id = r.id
            WHERE i.name = ?
            """,
            (name,)
        ).fetchone()
        if row is None:
            raise ValueError(f"Item inconnu : {name}")
        return cls.from_dict(dict(row))

    def to_game_item(self, db: sqlite3.Connection, item_multiplier: float = 1.0) -> "Equipable | Consumable":
        from game_classes import Consumable, Equipable

        item_class = Consumable if self.consumable else Equipable
        drop_rate = min(1.0, Item.get_drop_rate(db, self.rarity) * item_multiplier)
        return item_class(
            name=self.name,
            item_type=self.item_type,
            stats=dict(self.effect),
            drop_rate=drop_rate,
            rarity=self.rarity
        )


@dataclass
class VagueDB:
    start_number: int
    end_number: int
    monsters: List[MonsterDB]

    def __dict__(self):
        return {
            "start_number": self.start_number,
            "end_number": self.end_number,
            "monsters": [mon.__dict__() for mon in self.monsters]
        }

    @classmethod
    def find_wave_number(cls, db: sqlite3.Connection, vague_actuelle: int) -> int:
        max_wave = cls._get_max_wave(db)
        return (vague_actuelle - 1) % max_wave + 1

    @classmethod
    def get_lap(cls, db: sqlite3.Connection, vague_actuelle: int) -> int:
        return (vague_actuelle - 1) // cls._get_max_wave(db) + 1

    @classmethod
    def get_wave(cls, db: sqlite3.Connection, vague_bornee: int) -> Dict[str, Any]:
        row = db.execute(
            "SELECT * FROM vagues WHERE start_number <= ? AND end_number >= ?",
            (vague_bornee, vague_bornee)
        ).fetchone()
        if row is None:
            raise ValueError(f"Aucune vague trouvée pour le numéro {vague_bornee}")
        return dict(row)

    @classmethod
    def get_enemies(cls, db: sqlite3.Connection, vague_bornee: int, lap: int) -> List["Enemy"]:
        wave = cls.get_wave(db, vague_bornee)
        difficulty = Difficulty.get_difficulty(db, lap)
        mon_rows = db.execute(
            """
            SELECT m.*
            FROM monsters m
            JOIN vague_monsters vm ON m.id = vm.monster_id
            WHERE vm.vague_id = ?
            """,
            (wave["id"],)
        ).fetchall()
        possible_monsters = [MonsterDB.from_dict(db, dict(row)) for row in mon_rows]
        return [mon.to_enemy(db, difficulty) for mon in possible_monsters]

    @classmethod
    def _get_max_wave(cls, db: sqlite3.Connection) -> int:
        row = db.execute("SELECT MAX(end_number) AS max_end FROM vagues").fetchone()
        if row is None or row["max_end"] is None:
            raise ValueError("Impossible de déterminer le nombre maximum de vagues")
        return int(row["max_end"])


@dataclass
class Difficulty:
    lap: int
    health_multiplier: float
    attack_multiplier: float
    defense_multiplier: float
    item_multiplier: float

    def __dict__(self):
        return {
            "lap": self.lap,
            "health_multiplier": self.health_multiplier,
            "attack_multiplier": self.attack_multiplier,
            "defense_multiplier": self.defense_multiplier,
            "item_multiplier": self.item_multiplier
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "Difficulty":
        return cls(
            lap=data["lap"],
            health_multiplier=data["health_multiplier"],
            attack_multiplier=data["attack_multiplier"],
            defense_multiplier=data["defense_multiplie"],
            item_multiplier=data["item_multiplie"]
        )

    @classmethod
    def get_difficulty(cls, db: sqlite3.Connection, lap: int) -> "Difficulty":
        row = db.execute("SELECT * FROM difficulty WHERE lap = ?", (lap,)).fetchone()
        if row is None:
            row = db.execute("SELECT * FROM difficulty ORDER BY lap DESC LIMIT 1").fetchone()
        if row is None:
            raise ValueError(f"Impossible de trouver la difficulté pour le LAP {lap}")
        return cls.from_dict(dict(row))


@dataclass
class Rarity:
    name: str
    drop_rate: float

    def __dict__(self):
        return {
            "name": self.name,
            "drop_rate": self.drop_rate
        }
