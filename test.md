# Fingerprint Login Feature – Testing Guide

This document describes how to manually exercise the fingerprint enable/disable flow both via the Flutter web frontend and directly using Postman against the backend API.

---
## 1. Preparations
1. **Start the backend**
   ```bash
   cd backend
   npm install       # first time only
   node server.js
   ```
   The server listens on `http://localhost:5000` by default (see `backend/.env`).

2. **Run the Flutter app**
   - For web: `flutter run -d chrome` from the root of the project.
   - For mobile/emulator use the appropriate device ID.

> **Note:** Some biometric functionality is only available on physical devices; the emulator will usually return failures.

3. **Postman setup (optional)**
   - Create a new collection named `FingerprintAuth`.
   - Add a variable `baseUrl` set to `http://localhost:5000/api`.
   - After registering/logging in you will copy the returned JWT into an `authToken` variable for subsequent private calls.

---
## 2. Web / Flutter UI Tests
1. **Register a new user** (via the registration screen). Provide name, email and password.
2. **Log in** using the credentials; you should land on the home screen.
3. On the home screen you will see the biometric status card. It should read *Fingerprint Inactive*.
4. Tap **Enable Fingerprint**. The app will run local biometric authentication (use your device's sensor/emulator prompt).
   - On success you should briefly see a confirmation message then return to the home screen.
   - The status card will update to *Fingerprint Active* and the button will change to *Disable Fingerprint*.
5. **Log out** (bottom of home). You are returned to the login screen.
   > Note: logout no longer clears biometric tokens – the app remembers you enabled fingerprint even after signing out.
6. On login the **email field will be pre‑filled** with the address used for setup (if available), and a fingerprint‑labeled button appears directly beneath the main "Login" button even if the email wasn’t stored. Tap this button, verify with your fingerprint, and sign in without entering your password.
7. Tap the fingerprint button. The system biometric prompt appears; after successful scan you should be automatically logged in.
8. **Disable** fingerprint: from the home screen (after logging in again) press the *Disable Fingerprint* button.
   - A snackbar should confirm the operation.
   - Status card reverts to *Fingerprint Inactive*.
9. Log out and verify that the fingerprint card no longer appears on the login screen and the email field is cleared.

> If using a browser, the fingerprint steps may not work due to lack of device sensors; results may simply be simulated by returning `false` from `LocalAuthentication`.

---
## 3. Testing with Postman
Below are the relevant API endpoints. Replace `{{baseUrl}}` with the collection variable, and set `Authorization: Bearer {{authToken}}` for protected routes.

### 3.1 Register new user
```
POST {{baseUrl}}/auth/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "test@example.com",
  "password": "secret123"
}
```
> Response includes `token` and `user` object.

### 3.2 Login (password)
```
POST {{baseUrl}}/auth/login
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "secret123"
}
```
> Save `token` from response into `{{authToken}}` variable.

### 3.3 Enable fingerprint (private)
```
POST {{baseUrl}}/fingerprint/enable
Authorization: Bearer {{authToken}}
```
> Response:
> ```json
> {
>   "success": true,
>   "fingerprintToken": "<hex string>",
>   "user": { ... }
> }
> ```
> Store the returned `fingerprintToken` and the user email somewhere safe; this simulates the secure storage on device.

### 3.4 Login with fingerprint
```
POST {{baseUrl}}/fingerprint/login
Content-Type: application/json

{
  "email": "test@example.com",
  "fingerprintToken": "<the token returned earlier>"
}
```
> Should return a new JWT token and user data. You can replace `{{authToken}}` with this new token to simulate subsequent normal requests.

### 3.5 Disable fingerprint (private)
```
POST {{baseUrl}}/fingerprint/disable
Authorization: Bearer {{authToken}}
```
> Sets `fingerprintEnabled` to `false` on the server. No fingerprint token is stored anymore.

### 3.6 Check status (private)
```
GET {{baseUrl}}/fingerprint/status
Authorization: Bearer {{authToken}}
```
> Returns `{ "success": true, "fingerprintEnabled": true/false, ... }`.

---
## 4. Notes
- The mobile app securely stores the `fingerprintToken` and user email using `flutter_secure_storage`.
  * Logging out only removes the normal auth token; biometric data persists so you can immediately use fingerprint login again on the next visit.
  * Disabling fingerprint clears the biometric data and the option disappears from the login screen.
- To test in a fresh state, either unregister the user via the database or clear storage (in the app use logout + manually clear secure storage).
- When running the backend on a remote host (e.g., Render), ensure the `baseUrl` in `auth_service.dart` reflects the deployed address; likewise update the Postman variable.

Happy testing! 🎯