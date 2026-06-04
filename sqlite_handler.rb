require "sqlite3"

class SQLiteHandler < Handler
  DB_PATH = "lifetrack.db"

  def initialize
    @db = SQLite3::Database.new(DB_PATH)
    @db.execute <<~SQL
      CREATE TABLE IF NOT EXISTS events (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        type        TEXT    NOT NULL,
        description TEXT    NOT NULL,
        duration    INTEGER NOT NULL,
        timestamp   TEXT    NOT NULL
      )
    SQL
  end

  def handle(event)
    @db.execute(
      "INSERT INTO events (type, description, duration, timestamp) VALUES (?, ?, ?, ?)",
      [event.type.to_s, event.description, event.duration, event.timestamp.to_s]
    )
  end

  def past_events
    @db.execute("SELECT type, description, duration, timestamp FROM events ORDER BY id")
  end
end
