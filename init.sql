CREATE TABLE IF NOT EXISTS "rarities" (
	"id" INTEGER NOT NULL,
	"name" TEXT NOT NULL,
	"drop_rate" REAL NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "items" (
	"id" INTEGER NOT NULL,
	"name" TEXT NOT NULL,
	"description" TEXT,
	"item_type" TEXT NOT NULL,
	"consumable" BOOLEAN NOT NULL,
	"rarity_id" INTEGER NOT NULL,
	"stat_hp" INTEGER,
	"stat_attack" INTEGER,
	"stat_defense" INTEGER,
	PRIMARY KEY("id"),
	FOREIGN KEY ("rarity_id") REFERENCES "rarities"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "characters" (
	"id" INTEGER NOT NULL,
	"name" TEXT NOT NULL,
	"hp" INTEGER NOT NULL,
	"attack" INTEGER NOT NULL,
	"defense" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "monsters" (
	"id" INTEGER NOT NULL,
	"name" TEXT NOT NULL,
	"hp" INTEGER NOT NULL,
	"attack" INTEGER NOT NULL,
	"defense" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "vagues" (
	"id" INTEGER NOT NULL,
	"start_number" INTEGER NOT NULL,
	"end_number" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "difficulty" (
	"id" INTEGER NOT NULL,
	"lap" INTEGER NOT NULL,
	"health_multiplier" REAL NOT NULL,
	"attack_multiplier" REAL NOT NULL,
	"defense_multiplie" REAL NOT NULL,
	"item_multiplie" REAL NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "monster_dropables" (
	"id" INTEGER NOT NULL,
	"monster_id" INTEGER NOT NULL,
	"item_id" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("monster_id") REFERENCES "monsters"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("item_id") REFERENCES "items"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "vague_monsters" (
	"id" INTEGER NOT NULL,
	"vague_id" INTEGER NOT NULL,
	"monster_id" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("vague_id") REFERENCES "vagues"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("monster_id") REFERENCES "monsters"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "score" (
	"id" INTEGER NOT NULL,
	"player_name" TEXT NOT NULL,
	"score" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "saves" (
	"id" INTEGER NOT NULL,
	"player_name" TEXT NOT NULL,
	"score" INTEGER NOT NULL,
	"vague_actuelle" INTEGER NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "save_characters" (
	"id" INTEGER NOT NULL,
	"save_id" INTEGER NOT NULL,
	"character_id" INTEGER NOT NULL,
	"hp" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("save_id") REFERENCES "saves"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("character_id") REFERENCES "characters"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "save_character_equipements" (
	"id" INTEGER NOT NULL,
	"save_character_id" INTEGER NOT NULL,
	"item_id" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("save_character_id") REFERENCES "save_characters"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("item_id") REFERENCES "items"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "save_monsters" (
	"id" INTEGER NOT NULL,
	"save_id" INTEGER NOT NULL,
	"monster_id" INTEGER NOT NULL,
	"name" TEXT NOT NULL,
	"hp" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("save_id") REFERENCES "saves"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("monster_id") REFERENCES "monsters"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "save_inventory" (
	"id" INTEGER NOT NULL,
	"save_id" INTEGER NOT NULL,
	"item_id" INTEGER NOT NULL,
	PRIMARY KEY("id"),
	FOREIGN KEY ("save_id") REFERENCES "saves"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("item_id") REFERENCES "items"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION,
	FOREIGN KEY ("item_id") REFERENCES "items"("id")
	ON UPDATE NO ACTION ON DELETE NO ACTION
);


-- 2. insersion des données de depart

INSERT OR IGNORE INTO "rarities" ("id", "name", "drop_rate") VALUES
(1, 'Commun', 0.6),
(2, 'Rare', 0.3),
(3, 'Épique', 0.1);

INSERT OR IGNORE INTO "items" ("id", "name", "description", "item_type", "consumable", "rarity_id", "stat_hp", "stat_attack", "stat_defense") VALUES
(1, 'Potion de soin', 'Rend 30 PV', 'consommable', 1, 1, 30, 0, 0),
(2, 'Grande potion', 'Rend 60 PV', 'consommable', 1, 2, 60, 0, 0),
(3, 'Épée en fer', 'Augmente l''attaque de 5', 'arme', 0, 1, 0, 5, 0),
(4, 'Bouclier en bois', 'Augmente la défense de 4', 'armure', 0, 1, 0, 0, 4),
(5, 'Excalibur', 'Épée légendaire (+15 ATK)', 'arme', 0, 3, 0, 15, 0);

INSERT OR IGNORE INTO "characters" ("id", "name", "hp", "attack", "defense") VALUES
(1, 'Guerrier', 120, 18, 10),
(2, 'Mage', 90, 25, 5),
(3, 'Archer', 100, 22, 7),
(4, 'Paladin', 140, 15, 14);

INSERT OR IGNORE INTO "monsters" ("id", "name", "hp", "attack", "defense") VALUES
(1, 'Gobelin', 60, 12, 4),
(2, 'Squelette', 75, 15, 6),
(3, 'Orc', 110, 20, 9),
(4, 'Dragon', 200, 30, 15);

INSERT OR IGNORE INTO "vagues" ("id", "start_number", "end_number") VALUES
(1, 1, 3),
(2, 4, 6),
(3, 7, 99);

INSERT OR IGNORE INTO "difficulty" ("id", "lap", "health_multiplier", "attack_multiplier", "defense_multiplie", "item_multiplie") VALUES
(1, 1, 1.0, 1.0, 1.0, 1.0),
(2, 2, 1.3, 1.2, 1.2, 1.1);

INSERT OR IGNORE INTO "monster_dropables" ("id", "monster_id", "item_id") VALUES
(1, 1, 1),
(2, 2, 3),
(3, 3, 4),
(4, 4, 5);

INSERT OR IGNORE INTO "vague_monsters" ("id", "vague_id", "monster_id") VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 2),
(4, 2, 3),
(5, 3, 3),
(6, 3, 4);
