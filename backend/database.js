// The database is one file, ragehayat.db. It is created on the first run.
// To start fresh, stop the server and delete that file.
import { DatabaseSync } from 'node:sqlite';
import { fileURLToPath } from 'node:url';

export const db = new DatabaseSync(fileURLToPath(new URL('ragehayat.db', import.meta.url)));

db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    firebase_uid TEXT UNIQUE NOT NULL, -- links this row to the Firebase account
    email TEXT,
    phone TEXT,
    name TEXT,
    area TEXT,
    gender TEXT,
    blood_group TEXT,
    date_of_birth TEXT,
    last_donation TEXT,
    language TEXT DEFAULT 'English',
    available INTEGER DEFAULT 1,
    location_allowed INTEGER DEFAULT 0,
    request_alerts INTEGER DEFAULT 1,
    donation_alerts INTEGER DEFAULT 1
  );

  CREATE TABLE IF NOT EXISTS hospitals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    area TEXT NOT NULL,
    distance_km REAL NOT NULL,
    phone TEXT DEFAULT ''
  );

  CREATE TABLE IF NOT EXISTS requests (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    requester_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    hospital_id INTEGER NOT NULL REFERENCES hospitals(id),
    patient TEXT NOT NULL,
    blood_group TEXT NOT NULL,
    units INTEGER NOT NULL,
    urgency TEXT NOT NULL,
    needed_by TEXT NOT NULL,
    note TEXT DEFAULT '',
    verified INTEGER DEFAULT 0,
    status TEXT DEFAULT 'active',      -- active, completed or closed
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS responses (
    request_id INTEGER NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
    donor_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    reply TEXT NOT NULL,               -- accepted, declined or donated
    PRIMARY KEY (request_id, donor_id)
  );

  CREATE TABLE IF NOT EXISTS donations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    donor_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    request_id INTEGER REFERENCES requests(id) ON DELETE SET NULL,
    hospital_name TEXT NOT NULL,
    blood_group TEXT NOT NULL,
    units INTEGER NOT NULL,
    date TEXT NOT NULL
  );
`);

// Sample hospitals, people and requests, added on the first run only
if (db.prepare('SELECT COUNT(*) AS n FROM hospitals').get().n === 0) {
  const hospital = db.prepare('INSERT INTO hospitals (name, area, distance_km) VALUES (?, ?, ?)');
  hospital.run('Ayub Teaching Hospital', 'Mandian', 2.4);
  hospital.run('District Headquarters Hospital', 'Abbottabad City', 3.7);
  hospital.run('Combined Military Hospital', 'Abbottabad Cantt', 4.1);

  const user = db.prepare('INSERT INTO users (firebase_uid, name, area, blood_group) VALUES (?, ?, ?, ?)');
  user.run('sample-1', 'Hamza Rafiq', 'Mandian, Abbottabad', 'B+');
  user.run('sample-2', 'Usman Tariq', 'Kehal, Abbottabad', 'O+');
  user.run('sample-3', 'Maryam Saeed', 'Cantt, Abbottabad', 'A-');

  const request = db.prepare(`
    INSERT INTO requests
      (id, requester_id, hospital_id, patient, blood_group, units, urgency, needed_by, verified, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, ?)`);
  const now = new Date().toISOString();
  const inDays = (days) => new Date(Date.now() + days * 24 * 60 * 60 * 1000).toISOString();
  request.run(245, 3, 3, 'Maryam S.', 'A-', 2, 'Normal', inDays(30), now);
  request.run(246, 2, 2, 'Usman T.', 'O+', 1, 'Normal', inDays(30), now);
  request.run(247, 1, 1, 'Hamza R.', 'B+', 2, 'Urgent', inDays(30), now);
}
