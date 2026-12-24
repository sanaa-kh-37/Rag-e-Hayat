// The rules for data sent by the app. Anything else gets a 400 error.
import { z } from 'zod';

const today = () => new Date().toLocaleDateString('en-CA');

const text = (label, max) =>
  z.string({ error: `${label} is required.` }).trim()
    .min(1, `${label} is required.`)
    .max(max, `${label} must be ${max} characters or fewer.`);
const choice = (label, values) => z.enum(values, { error: `${label} must be one of: ${values.join(', ')}.` });
const flag = (label) => z.boolean({ error: `${label} must be true or false.` });
const pastDate = (label) =>
  z.iso.date({ error: `${label} must be a valid date.` })
    .refine((d) => d >= '1900-01-01' && d <= today(), `${label} can't be in the future.`);

const bloodGroup = choice('Blood group', ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']);
const urgency = choice('Urgency', ['Critical', 'Urgent', 'Normal']);
const units = z.int({ error: 'Units must be a whole number.' })
  .min(1, 'Units must be at least 1.').max(6, 'Units must be 6 or fewer.');
const note = z.string({ error: 'Note must be text.' }).trim().max(300, 'Note must be 300 characters or fewer.');
const neededBy = z.iso.datetime({ offset: true, error: 'Choose when the blood is needed.' })
  .refine((d) => new Date(d) > new Date(), 'Needed-by time must be in the future.')
  .transform((d) => new Date(d).toISOString());

const hasFields = [(body) => Object.keys(body).length > 0, 'Send at least one field to update.'];

export const profileRules = z.object({
  phone: z.string({ error: 'Mobile number is required.' })
    .regex(/^3\d{9}$/, 'Enter a 10-digit mobile number starting with 3.'),
  name: text('Full name', 80),
  area: text('Area', 120),
  gender: choice('Gender', ['Woman', 'Man', 'Other']),
  bloodGroup,
  dateOfBirth: pastDate('Date of birth'),
  lastDonation: pastDate('Last donation').nullable(),
  language: choice('Language', ['English', 'Urdu', 'Roman Urdu']),
  available: flag('Available'),
  locationAllowed: flag('Location access'),
  requestAlerts: flag('Request alerts'),
  donationAlerts: flag('Donation alerts'),
}).partial().refine(...hasFields);

export const newRequestRules = z.object({
  patient: text('Patient name', 80),
  bloodGroup,
  units,
  hospitalId: z.int({ error: 'Select a hospital.' }),
  urgency,
  neededBy,
  note: note.default(''),
});

export const editRequestRules = z.object({
  patient: text('Patient name', 80),
  units,
  urgency,
  neededBy,
  note,
  status: choice('Status', ['completed', 'closed']),
}).partial().refine(...hasFields);

export const replyRules = z.object({ reply: choice('Reply', ['accepted', 'declined', 'none']) });
export const donationRules = z.object({ requestId: z.int({ error: 'Request is required.' }) });

/** Express middleware: checks req.body, or answers 400 with a clear message. */
export const validate = (rules) => (req, res, next) => {
  const result = rules.safeParse(req.body ?? {});
  if (!result.success) {
    const errors = {};
    for (const issue of result.error.issues) errors[issue.path[0] ?? 'body'] ??= issue.message;
    return res.status(400).json({ message: Object.values(errors)[0], errors });
  }
  req.body = result.data;
  next();
};
