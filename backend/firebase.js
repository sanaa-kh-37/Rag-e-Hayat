// Checks the login token that Firebase gives the Flutter app.
import { existsSync, readFileSync } from 'node:fs';
import { createRemoteJWKSet, jwtVerify } from 'jose';

// The project ID comes from the same file the Android app uses
const file = new URL('../android/app/google-services.json', import.meta.url);
if (!existsSync(file)) {
  console.error('google-services.json was not found. Download it from Firebase and put it in android/app.');
  process.exit(1);
}
const projectId = JSON.parse(readFileSync(file, 'utf8')).project_info.project_id;

// Google's public keys, used to prove that Firebase really issued the token
const googleKeys = createRemoteJWKSet(
  new URL('https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'),
);

/** Returns { uid, email }, or throws if the token is fake or expired. */
export async function verifyFirebaseToken(token) {
  const { payload } = await jwtVerify(token, googleKeys, {
    algorithms: ['RS256'],
    issuer: `https://securetoken.google.com/${projectId}`,
    audience: projectId,
    clockTolerance: 60,
    requiredClaims: ['sub', 'exp', 'iat'],
  });
  return { uid: payload.sub, email: payload.email ?? null };
}
