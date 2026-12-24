import cors from 'cors';
import express from 'express';
import { db } from './database.js';
import { verifyFirebaseToken } from './firebase.js';
import {
  donationRules, editRequestRules, newRequestRules, profileRules, replyRules, validate,
} from './validation.js';

const PORT = 3000;
const COOLDOWN_DAYS = 90;

const app = express();
app.use(cors());
app.use(express.json());

// ---------- Helpers ----------

const get = (sql, ...values) => db.prepare(sql).get(...values);
const all = (sql, ...values) => db.prepare(sql).all(...values);
const run = (sql, ...values) => db.prepare(sql).run(...values);

const today = () => new Date().toLocaleDateString('en-CA'); // 2026-12-22
const code = (prefix, id) => `${prefix}-${String(id).padStart(4, '0')}`;
const fail = (res, status, message) => res.status(status).json({ message });

// Which patients each donor blood group can help
const CAN_GIVE_TO = {
  'O-': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
  'O+': ['O+', 'A+', 'B+', 'AB+'],
  'A-': ['A-', 'A+', 'AB-', 'AB+'],
  'A+': ['A+', 'AB+'],
  'B-': ['B-', 'B+', 'AB-', 'AB+'],
  'B+': ['B+', 'AB+'],
  'AB-': ['AB-', 'AB+'],
  'AB+': ['AB+'],
};
const canDonate = (donor, patient) => (CAN_GIVE_TO[donor] ?? []).includes(patient);

function inCooldown(user) {
  if (!user.last_donation) return false;
  const days = (new Date(today()) - new Date(user.last_donation)) / (24 * 60 * 60 * 1000);
  return days < COOLDOWN_DAYS;
}

const profileComplete = (u) => Boolean(u.phone && u.name && u.area && u.gender && u.blood_group && u.date_of_birth);

const acceptedCount = (requestId) =>
  get(`SELECT COUNT(*) AS n FROM responses WHERE request_id = ? AND reply IN ('accepted', 'donated')`, requestId).n;

const closeExpiredRequests = () =>
  run(`UPDATE requests SET status = 'closed' WHERE status = 'active' AND needed_by <= ?`, new Date().toISOString());

// Turns a database row into the JSON the Flutter app uses
const userJson = (u) => ({
  id: u.id,
  email: u.email,
  phone: u.phone,
  name: u.name,
  area: u.area,
  gender: u.gender,
  bloodGroup: u.blood_group,
  dateOfBirth: u.date_of_birth,
  lastDonation: u.last_donation,
  language: u.language,
  available: u.available === 1,
  locationAllowed: u.location_allowed === 1,
  requestAlerts: u.request_alerts === 1,
  donationAlerts: u.donation_alerts === 1,
  profileComplete: profileComplete(u),
});

const hospitalJson = (h) => ({
  id: h.id,
  name: h.name,
  area: h.area,
  distanceKm: h.distance_km,
  phone: h.phone,
});

const donationJson = (d) => ({
  id: d.id,
  certificateId: code('RH-CERT', d.id),
  hospitalName: d.hospital_name,
  bloodGroup: d.blood_group,
  units: d.units,
  date: d.date,
});

function requestJson(r, user) {
  const hospital = get('SELECT * FROM hospitals WHERE id = ?', r.hospital_id);
  const donors = all(
    `SELECT users.* FROM responses JOIN users ON users.id = responses.donor_id
     WHERE request_id = ? AND reply IN ('accepted', 'donated')`,
    r.id,
  );
  const matching = all('SELECT * FROM users WHERE id != ? AND available = 1', r.requester_id)
    .filter((u) => canDonate(u.blood_group, r.blood_group) && !inCooldown(u));
  const mine = get('SELECT reply FROM responses WHERE request_id = ? AND donor_id = ?', r.id, user.id);

  // The search widens every 10 minutes: 3 km, 7 km, then the whole region
  const minutes = (Date.now() - new Date(r.created_at)) / 60000;
  const searchStep = r.urgency === 'Critical' ? 2 : Math.min(2, Math.floor(minutes / 10));

  return {
    id: r.id,
    code: code('RH', r.id),
    patient: r.patient,
    bloodGroup: r.blood_group,
    units: r.units,
    hospital: hospitalJson(hospital),
    urgency: r.urgency,
    neededBy: r.needed_by,
    note: r.note,
    verified: r.verified === 1,
    status: r.status,
    searchStep,
    notified: matching.length,
    reply: mine?.reply ?? 'none',
    // Only the person who made the request can see who accepted
    donors: r.requester_id !== user.id ? [] : donors.map((d) => ({
      name: d.name,
      bloodGroup: d.blood_group,
      distanceKm: hospital.distance_km,
    })),
  };
}

// ---------- Login check ----------

// Register and login happen in Firebase. The app then sends its Firebase token
// with every request in the header: Authorization: Bearer <token>
app.use(async (req, res, next) => {
  const token = (req.headers.authorization ?? '').replace('Bearer ', '');
  if (!token) return fail(res, 401, 'Please log in first.');

  let account;
  try {
    account = await verifyFirebaseToken(token);
  } catch (err) {
    // ERR_JWT and ERR_JWS mean a bad token. Anything else means Google's keys couldn't be loaded.
    if (/^ERR_(JWT|JWS|JWKS_NO)/.test(err.code ?? '')) {
      return fail(res, 401, 'Your session has expired. Please log in again.');
    }
    console.error('Could not check the login:', err.message);
    return fail(res, 503, 'The server could not check your login. Make sure it has internet access.');
  }

  // The first request after registering creates the user in our database
  run('INSERT OR IGNORE INTO users (firebase_uid, email) VALUES (?, ?)', account.uid, account.email);
  req.user = get('SELECT * FROM users WHERE firebase_uid = ?', account.uid);
  closeExpiredRequests();
  next();
});

// ---------- Profile ----------

app.get('/users/me', (req, res) => {
  res.json(userJson(req.user));
});

app.patch('/users/me', validate(profileRules), (req, res) => {
  const u = { ...userJson(req.user), ...req.body };
  run(
    `UPDATE users SET phone = ?, name = ?, area = ?, gender = ?, blood_group = ?, date_of_birth = ?,
       last_donation = ?, language = ?, available = ?, location_allowed = ?, request_alerts = ?,
       donation_alerts = ? WHERE id = ?`,
    u.phone, u.name, u.area, u.gender, u.bloodGroup, u.dateOfBirth,
    u.lastDonation, u.language, Number(u.available), Number(u.locationAllowed), Number(u.requestAlerts),
    Number(u.donationAlerts), req.user.id,
  );
  res.json(userJson(get('SELECT * FROM users WHERE id = ?', req.user.id)));
});

app.delete('/users/me', (req, res) => {
  run('DELETE FROM users WHERE id = ?', req.user.id);
  res.json({ message: 'Account deleted.' });
});

// ---------- Hospitals ----------

app.get('/hospitals', (req, res) => {
  res.json(all('SELECT * FROM hospitals').map(hospitalJson));
});

// ---------- Blood requests ----------

const findRequest = (id) => get('SELECT * FROM requests WHERE id = ?', id);
const findMyRequest = (req) =>
  get('SELECT * FROM requests WHERE id = ? AND requester_id = ?', req.params.id, req.user.id);

app.post('/requests', validate(newRequestRules), (req, res) => {
  const b = req.body;
  if (!profileComplete(req.user)) return fail(res, 403, 'Complete your profile before requesting blood.');
  if (!get('SELECT id FROM hospitals WHERE id = ?', b.hospitalId)) return fail(res, 400, 'Select a hospital.');
  const duplicate = get(
    `SELECT id FROM requests WHERE requester_id = ? AND LOWER(patient) = LOWER(?) AND blood_group = ? AND status = 'active'`,
    req.user.id, b.patient, b.bloodGroup,
  );
  if (duplicate) return fail(res, 409, 'You already have an active request for this patient.');

  const result = run(
    `INSERT INTO requests
       (requester_id, hospital_id, patient, blood_group, units, urgency, needed_by, note, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    req.user.id, b.hospitalId, b.patient, b.bloodGroup, b.units, b.urgency, b.neededBy,
    b.note, new Date().toISOString(),
  );
  res.status(201).json(requestJson(findRequest(result.lastInsertRowid), req.user));
});

app.get('/requests/mine', (req, res) => {
  const rows = all('SELECT * FROM requests WHERE requester_id = ? ORDER BY id DESC', req.user.id);
  res.json(rows.map((r) => requestJson(r, req.user)));
});

// Active requests from other people that this user hasn't declined
app.get('/requests/nearby', (req, res) => {
  const rows = all(
    `SELECT requests.* FROM requests JOIN hospitals ON hospitals.id = requests.hospital_id
     WHERE requester_id != ? AND status = 'active' ORDER BY distance_km`,
    req.user.id,
  );
  const visible = rows
    .map((r) => requestJson(r, req.user))
    .filter((r) => r.reply === 'accepted' || (r.reply === 'none' && acceptedCount(r.id) < r.units));
  res.json(visible);
});

app.get('/requests/:id', (req, res) => {
  const request = findRequest(req.params.id);
  if (!request) return fail(res, 404, 'Request not found.');
  res.json(requestJson(request, req.user));
});

// Extend: { "neededBy": "..." }   Close: { "status": "closed" }
app.patch('/requests/:id', validate(editRequestRules), (req, res) => {
  const request = findMyRequest(req);
  if (!request) return fail(res, 404, 'Request not found.');
  if (request.status !== 'active') return fail(res, 409, 'This request is no longer active.');
  const b = req.body;
  if (b.units < acceptedCount(request.id)) return fail(res, 409, 'More donors than that have already accepted.');
  run(
    'UPDATE requests SET patient = ?, units = ?, urgency = ?, needed_by = ?, note = ?, status = ? WHERE id = ?',
    b.patient ?? request.patient, b.units ?? request.units, b.urgency ?? request.urgency,
    b.neededBy ?? request.needed_by, b.note ?? request.note, b.status ?? request.status, request.id,
  );
  res.json(requestJson(findRequest(request.id), req.user));
});

app.delete('/requests/:id', (req, res) => {
  const request = findMyRequest(req);
  if (!request) return fail(res, 404, 'Request not found.');
  if (request.status === 'active' && acceptedCount(request.id) > 0) {
    return fail(res, 409, 'A donor has accepted. Close the request before deleting it.');
  }
  run('DELETE FROM requests WHERE id = ?', request.id);
  res.json({ message: 'Request deleted.' });
});

// ---------- Donor replies and donations ----------

// { "reply": "accepted" }, "declined", or "none" to undo
app.put('/requests/:id/response', validate(replyRules), (req, res) => {
  const request = findRequest(req.params.id);
  if (!request) return fail(res, 404, 'Request not found.');
  const { reply } = req.body;
  const current = get('SELECT reply FROM responses WHERE request_id = ? AND donor_id = ?', request.id, req.user.id)?.reply;

  if (request.requester_id === req.user.id) return fail(res, 403, 'You can’t respond to your own request.');
  if (current === 'donated') return fail(res, 409, 'You have already donated for this request.');
  if (reply === 'accepted' && current !== 'accepted') {
    if (!profileComplete(req.user)) return fail(res, 403, 'Complete your profile first.');
    if (request.status !== 'active') return fail(res, 409, 'This request is no longer active.');
    if (acceptedCount(request.id) >= request.units) return fail(res, 409, 'Enough donors have already accepted.');
    if (!canDonate(req.user.blood_group, request.blood_group)) {
      return fail(res, 409, 'Your blood group doesn’t match this request.');
    }
    if (inCooldown(req.user)) return fail(res, 409, 'You donated recently. Please wait for your cooldown to end.');
  }

  if (reply === 'none') {
    run('DELETE FROM responses WHERE request_id = ? AND donor_id = ?', request.id, req.user.id);
  } else {
    run('INSERT OR REPLACE INTO responses (request_id, donor_id, reply) VALUES (?, ?, ?)', request.id, req.user.id, reply);
  }
  res.json(requestJson(request, req.user));
});

app.get('/donations', (req, res) => {
  res.json(all('SELECT * FROM donations WHERE donor_id = ? ORDER BY id DESC', req.user.id).map(donationJson));
});

// Saves the donation, starts the cooldown, and completes the request once all units are in
app.post('/donations', validate(donationRules), (req, res) => {
  const request = findRequest(req.body.requestId);
  if (!request) return fail(res, 404, 'Request not found.');
  const accepted = get(
    `SELECT 1 FROM responses WHERE request_id = ? AND donor_id = ? AND reply = 'accepted'`, request.id, req.user.id);
  if (!accepted) return fail(res, 409, 'Accept the request first.');

  const hospital = get('SELECT name FROM hospitals WHERE id = ?', request.hospital_id);
  const result = run(
    'INSERT INTO donations (donor_id, request_id, hospital_name, blood_group, units, date) VALUES (?, ?, ?, ?, 1, ?)',
    req.user.id, request.id, hospital.name, req.user.blood_group, today(),
  );
  run(`UPDATE responses SET reply = 'donated' WHERE request_id = ? AND donor_id = ?`, request.id, req.user.id);
  run('UPDATE users SET last_donation = ? WHERE id = ?', today(), req.user.id);

  const donated = get(`SELECT COUNT(*) AS n FROM responses WHERE request_id = ? AND reply = 'donated'`, request.id).n;
  if (donated >= request.units) run(`UPDATE requests SET status = 'completed' WHERE id = ?`, request.id);

  res.status(201).json(donationJson(get('SELECT * FROM donations WHERE id = ?', result.lastInsertRowid)));
});

// ---------- Errors ----------

app.use((req, res) => fail(res, 404, 'This address does not exist.'));

app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') return fail(res, 400, 'The request body is not valid JSON.');
  console.error(err);
  fail(res, 500, 'Something went wrong. Please try again.');
});

app.listen(PORT, () => console.log(`Rag-e-Hayat backend is running on http://localhost:${PORT}`));
