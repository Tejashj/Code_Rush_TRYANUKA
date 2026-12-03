import sqlite3

def main():
    db_name = "food_nutrition.db"
    conn = sqlite3.connect(db_name)
    cursor = conn.cursor()

    # Drop existing table to rebuild cleanly
    cursor.execute("DROP TABLE IF EXISTS macros")

    # Create macros table
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS macros (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            food_class TEXT NOT NULL UNIQUE,
            type TEXT NOT NULL, -- 'discrete' or 'amorphous'
            base_weight_g REAL NOT NULL, -- reference weight
            carbs_100g REAL NOT NULL,
            protein_100g REAL NOT NULL,
            fat_100g REAL NOT NULL
        )
    """)

    # Food data (per 100g values from IFCT / NIN references)
    # -------------------------------------------------------
    # Chapati:    discrete, ~40g per piece, 46g carbs, 8g protein, 3g fat per 100g
    # Lemon_Rice: amorphous, reference ~150g, 30g carbs, 4g protein, 5g fat per 100g
    # Dal:        amorphous, reference ~120g, 15g carbs, 7g protein, 4g fat per 100g
    # Dosa:       discrete, ~80g per piece, 28g carbs, 4g protein, 7g fat per 100g  (plain dosa)
    # Idli:       discrete, ~50g per piece, 28g carbs, 6g protein, 1g fat per 100g
    # Generic_Food: amorphous, reference ~100g, 20g carbs, 5g protein, 4g fat per 100g
    food_items = [
        ("Chapati",      "discrete",  40.0,  46.0,  8.0,  3.0),
        ("Lemon_Rice",   "amorphous", 150.0, 30.0,  4.0,  5.0),
        ("Dal",          "amorphous", 120.0, 15.0,  7.0,  4.0),
        ("Dosa",         "discrete",  80.0,  28.0,  4.0,  7.0),
        ("Idli",         "discrete",  50.0,  28.0,  6.0,  1.0),
        ("Generic_Food", "amorphous", 100.0, 20.0,  5.0,  4.0),
    ]

    for item in food_items:
        try:
            cursor.execute("""
                INSERT OR REPLACE INTO macros (food_class, type, base_weight_g, carbs_100g, protein_100g, fat_100g)
                VALUES (?, ?, ?, ?, ?, ?)
            """, item)
        except Exception as e:
            print(f"Error inserting {item[0]}: {e}")

    conn.commit()

    # Query to verify
    cursor.execute("SELECT * FROM macros")
    rows = cursor.fetchall()
    print("Database populated successfully. Table content:")
    for row in rows:
        print(row)

    conn.close()

if __name__ == "__main__":
    main()
