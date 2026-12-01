import sqlite3
from typing import List, Dict, Any

DB_PATH = "db.db"


def get_connection() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row  # Permet d'accéder aux colonnes par leur nom
    return conn


def init_db() -> None:
    """Exécute init.sql pour créer les tables et insérer les données de départ."""
    conn = get_connection()
    with open("init.sql", "r", encoding="utf-8") as f:
        conn.executescript(f.read())
    conn.commit()
    conn.close()



# Lecture des donées du jeu

def get_all_characters() -> List[Dict[str, Any]]:
    conn = get_connection()
    rows = conn.execute("SELECT * FROM characters").fetchall()
    conn.close()
    return [dict(row) for row in rows]


def get_monsters_for_vague(num_vague: int) -> List[Dict[str, Any]]:
    """Récupère les monstres prévus pour le numéro de vague actuel."""
    conn = get_connection()
    rows = conn.execute(
        """
        SELECT m.*
        FROM monsters m
        JOIN vague_monsters vm ON m.id = vm.monster_id
        JOIN vagues v ON vm.vague_id = v.id
        WHERE ? BETWEEN v.start_number AND v.end_number
        """,
        (num_vague,),
    ).fetchall()
    conn.close()
    return [dict(row) for row in rows]


def get_monster_dropables(monster_id: int) -> List[Dict[str, Any]]:
    """Récupère les objets que ce monstre peut lâcher avec leur taux de drop."""
    conn = get_connection()
    rows = conn.execute(
        """
        SELECT i.*, r.drop_rate, r.name AS rarity_name
        FROM items i
        JOIN monster_dropables md ON i.id = md.item_id
        JOIN rarities r ON i.rarity_id = r.id
        WHERE md.monster_id = ?
        """,
        (monster_id,),
    ).fetchall()
    conn.close()
    return [dict(row) for row in rows]



# Scores et leaderboard

def save_score(player_name: str, score: int) -> None:
    conn = get_connection()
    conn.execute(
        "INSERT INTO score (player_name, score) VALUES (?, ?)",
        (player_name, score),
    )
    conn.commit()
    conn.close()


def get_top_scores(limit: int = 10) -> List[Dict[str, Any]]:
    conn = get_connection()
    rows = conn.execute(
        "SELECT player_name, score FROM score ORDER BY score DESC LIMIT ?",
        (limit,),
    ).fetchall()
    conn.close()
    return [dict(row) for row in rows]



# sauvegarde de la partie

def save_game(player_name: str, score: int, vague_actuelle: int) -> int:
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO saves (player_name, score, vague_actuelle) VALUES (?, ?, ?)",
        (player_name, score, vague_actuelle),
    )
    save_id = cursor.lastrowid
    conn.commit()
    conn.close()
    return save_id


def get_all_saves() -> List[Dict[str, Any]]:
    conn = get_connection()
    rows = conn.execute("SELECT * FROM saves").fetchall()
    conn.close()
    return [dict(row) for row in rows]


if __name__ == "__main__":
    init_db()
    print("Base SQLite db.db initialisée !")
    print("Héros disponibles :", get_all_characters())
    print("Monstres vague 1 :", get_monsters_for_vague(1))
