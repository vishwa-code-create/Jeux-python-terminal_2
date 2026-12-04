
-- 1. CReation des tables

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
	ON UPDATE NO ACTION ON DELETE NO ACTION
);


-- 2 insersion complete des données

INSERT OR IGNORE INTO "rarities" ("id", "name", "drop_rate") VALUES
(1, 'commune', 0.7),
(2, 'rare', 0.25),
(3, 'épique', 0.04),
(4, 'légendaire', 0.01);

INSERT OR IGNORE INTO "items" ("id", "name", "description", "item_type", "consumable", "rarity_id", "stat_hp", "stat_attack", "stat_defense") VALUES
(1, 'Potion de soin', 'Rend 50 PV', 'consommable', 1, 1, 50, NULL, NULL),
(2, 'Épée en fer rouillée', '+5 ATK', 'arme', 0, 1, NULL, 5, NULL),
(3, 'Bouclier en bois', '+3 DEF', 'armure', 0, 1, NULL, NULL, 3),
(4, 'Anneau magique', '+10 ATK, +5 DEF', 'accessoire', 0, 2, NULL, 10, 5),
(5, 'Bouclier en acier', '+10 DEF', 'armure', 0, 2, NULL, NULL, 10),
(6, 'Arc long', '+12 ATK', 'arme', 0, 2, NULL, 12, NULL),
(7, 'Dague empoisonnée', '+20 ATK', 'arme', 0, 3, NULL, 20, NULL),
(8, 'Bouclier en mithril', '+20 DEF', 'armure', 0, 3, NULL, NULL, 20),
(9, 'Excalibur', '+150 ATK, -50 DEF', 'arme', 0, 4, NULL, 150, -50),
(10, 'Cape d''invisibilité', '+20 DEF', 'armure', 0, 3, NULL, NULL, 20),
(11, 'Bottes de vitesse', '+5 DEF, +5 ATK', 'armure', 0, 2, NULL, 5, 5),
(12, 'Lame Vorpaline', '+200 ATK, -500 DEF', 'arme', 0, 4, NULL, 200, -500),
(13, 'Grande potion de soin', 'Rend 150 PV', 'consommable', 1, 2, 150, NULL, NULL),
(14, 'Élixir de force', '+10 ATK', 'consommable', 1, 2, NULL, 10, NULL),
(15, 'Hache de guerre', '+15 ATK', 'arme', 0, 2, NULL, 15, NULL),
(16, 'Casque en fer', '+4 DEF', 'armure', 0, 1, NULL, NULL, 4),
(17, 'Amulette du dragon', '+15 ATK, +15 DEF', 'accessoire', 0, 3, NULL, 15, 15),
(18, 'Bâton de l''archimage', '+120 ATK, +50 PV', 'arme', 0, 4, 50, 120, NULL);

INSERT OR IGNORE INTO "characters" ("id", "name", "hp", "defense", "attack") VALUES
(1, 'Guerrier', 100, 10, 15),
(2, 'Mage', 80, 5, 20),
(3, 'Archer', 90, 7, 18),
(4, 'Voleur', 85, 8, 22),
(5, 'Paladin', 110, 12, 14),
(6, 'Sorcier', 70, 3, 25),
(7, 'Chevalier', 120, 15, 17),
(8, 'Moine', 95, 9, 19),
(9, 'Berserker', 105, 6, 23),
(10, 'Chasseur', 100, 11, 16),
(11, 'Druide', 90, 8, 18),
(12, 'Nécromancien', 75, 4, 24),
(13, 'Barde', 85, 6, 15),
(14, 'Samouraï', 100, 10, 21),
(15, 'Templier', 115, 14, 16);

INSERT OR IGNORE INTO "monsters" ("id", "name", "hp", "defense", "attack") VALUES
(1, 'Goblin', 50, 5, 10),
(2, 'Orc', 120, 8, 20),
(3, 'Dragon', 300, 20, 35),
(4, 'Zombie', 70, 6, 12),
(5, 'Troll', 200, 15, 25),
(6, 'Spectre', 100, 10, 18),
(7, 'Golem', 250, 25, 30),
(8, 'Vampire', 150, 12, 22),
(9, 'Loup-Garou', 180, 18, 28),
(10, 'Squelette', 90, 7, 15),
(11, 'Araignée géante', 80, 6, 14),
(12, 'Minotaure', 220, 16, 27),
(13, 'Liche', 200, 14, 32),
(14, 'Hydre', 280, 19, 33),
(15, 'Gargouille', 160, 22, 20);

INSERT OR IGNORE INTO "monster_dropables" ("id", "monster_id", "item_id") VALUES
(1, 1, 1), (2, 1, 2),
(3, 2, 2), (4, 2, 3),
(5, 3, 3), (6, 3, 9), (7, 3, 12),
(8, 4, 1), (9, 4, 3),
(10, 5, 2), (11, 5, 5),
(12, 6, 4), (13, 6, 10),
(14, 7, 5), (15, 7, 8),
(16, 8, 6), (17, 8, 7),
(18, 9, 7), (19, 9, 11),
(20, 10, 1), (21, 10, 2),
(22, 11, 1), (23, 11, 16),
(24, 12, 15), (25, 12, 13),
(26, 13, 14), (27, 13, 18),
(28, 14, 17), (29, 14, 9),
(30, 15, 5), (31, 15, 16);

INSERT OR IGNORE INTO "vagues" ("id", "start_number", "end_number") VALUES
(1, 1, 5),
(2, 6, 10),
(3, 11, 15),
(4, 16, 20),
(5, 21, 25),
(6, 26, 30);

INSERT OR IGNORE INTO "vague_monsters" ("id", "vague_id", "monster_id") VALUES
(1, 1, 1), (2, 1, 2),
(3, 2, 4), (4, 2, 10),
(5, 3, 5), (6, 3, 6),
(7, 4, 7), (8, 4, 8),
(9, 5, 9),
(10, 6, 3);

INSERT OR IGNORE INTO "difficulty" ("id", "lap", "health_multiplier", "attack_multiplier", "defense_multiplie", "item_multiplie") VALUES
(1, 1, 1.0, 1.0, 1.0, 1.0),
(2, 2, 1.2, 1.1, 1.1, 1.0),
(3, 3, 1.5, 1.3, 1.2, 1.0),
(4, 4, 1.8, 1.5, 1.35, 1.1),
(5, 5, 2.2, 1.8, 1.5, 1.2),
(6, 6, 2.7, 2.1, 1.7, 1.3),
(7, 7, 3.3, 2.5, 1.9, 1.4),
(8, 8, 4.0, 3.0, 2.2, 1.5),
(9, 9, 5.0, 3.6, 2.5, 1.6),
(10, 10, 6.0, 4.2, 2.8, 1.8);

INSERT OR IGNORE INTO "score" ("id", "player_name", "score") VALUES
(1, 'Player1', 100),
(2, 'Player2', 200),
(3, 'Player3', 150);

INSERT OR IGNORE INTO "saves" ("id", "player_name", "score", "vague_actuelle") VALUES
(1, 'Player1', 100, 1),
(2, 'Player2', 200, 1),
(3, 'Player3', 150, 1);

INSERT OR IGNORE INTO "save_characters" ("id", "save_id", "character_id", "hp") VALUES
(1, 1, 1, 100), (2, 1, 2, 80), (3, 1, 3, 90),
(4, 2, 5, 110), (5, 2, 6, 60), (6, 2, 4, 85),
(7, 3, 7, 120), (8, 3, 11, 90);

INSERT OR IGNORE INTO "save_character_equipements" ("id", "save_character_id", "item_id") VALUES
(1, 1, 2), (2, 1, 3),
(3, 2, 4),
(4, 3, 6),
(5, 4, 5),
(6, 5, 17),
(7, 6, 7),
(8, 7, 8), (9, 7, 16),
(10, 8, 11);

INSERT OR IGNORE INTO "save_monsters" ("id", "save_id", "monster_id", "name", "hp") VALUES
(1, 1, 1, 'Goblin', 50), (2, 1, 2, 'Orc', 120),
(3, 2, 5, 'Troll', 150), (4, 2, 6, 'Spectre', 100),
(5, 3, 4, 'Zombie', 70), (6, 3, 10, 'Squelette', 45);

INSERT OR IGNORE INTO "save_inventory" ("id", "save_id", "item_id") VALUES
(1, 1, 1), (2, 1, 1),
(3, 2, 13), (4, 2, 14),
(5, 3, 1);