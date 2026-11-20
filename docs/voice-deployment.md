# Voice Form delivery and deployment

The personal-details Voice Form is a separate dashboard entry. The existing job
form and its transcript-based extraction remain available. The supplied n8n
workflow originally collected name, age, mobile, email and city; the updated export also requires address, district, state and PIN code. It is not a job questionnaire.

## Files and dependencies

- `apps/farmer_app/lib/features/voice/`: authenticated API adapter, conversation
  controller, PCM/WAV recorder and audio player, new screen.
- Existing farmer dashboard adds the Voice Form button. API constants accept
  API_BASE_URL. Android/iOS declare permissions. Dio no longer logs tokens or
  personal answers. Legacy voice service/dialog fixes request locking, cancellation,
  mounted checks, locale forwarding and invalid JSON handling; its endpoint is
  configured separately with VOICE_WEBHOOK_URL.
- Farmer pubspec/lock adds record 7.1.2 and audioplayers 6.8.1 (plus their platform
  dependencies). No backend package additions: requests and DRF already existed.
- `backend/voice/`: ownership and replay-receipt models/migration, input validator,
  gateway, tests. Existing settings and API routing register it.
- `n8n/voice-form.integrated.json`: importable derived workflow. Original user
  export is unchanged. `scripts/prepare_voice_workflow.py` reproduces this file;
  `scripts/test_voice_workflow.cjs` executes its Code nodes with provider fixtures.
- Missing declared farmer asset directories now have .gitkeep placeholders.

## n8n setup

1. Import `n8n/voice-form.integrated.json`. It is deliberately inactive.
2. Re-select the existing voice_form_sessions Data Table and Google Sheets
   credentials/document/sheet. Keep its existing columns: session_id (string),
   language (string), current_index (number), answers_json (string), status
   (string), submission_status (string), version (number). The existing export's
   table/document references are retained but must resolve in your n8n instance.
3. Reconnect Sarvam credentials for STT/TTS and the Gemini credential. No API key
   is embedded in Flutter or the generated workflow. Credential references from
   the supplied workflow are retained for these nodes.
4. Configure the Webhook's Header Auth credential: header name `X-Voice-Token`,
   value a newly generated secret. Use the same value in Django VOICE_N8N_TOKEN.
   Do not expose this credential to clients or retain an unauthenticated alternate
   webhook that can mutate these sessions.
5. Preserve executionTimeout=120 seconds. Django quarantines uncertain requests
   for 180 seconds. If the workflow execution limit is increased, adjust/test the
   quarantine accordingly. Configure worker/proxy request timeouts to allow the
   Django request's 110-second upstream wait (e.g. 150 seconds).
6. The imported webhook path matches the original export. Deactivate the old
   workflow before activating this replacement, or assign a distinct path and
   set Django to that production URL. Use `/webhook/`, not `/webhook-test/`.
7. Sheets columns remain Name, Age, Mobile, Email, City, Language, Timestamp,
   Session ID, Submission Status, Address, District, State, PIN Code. Only explicit confirmation reaches the existing
   lookup/append path. RAW cell format is preserved. No live Sheets data was written
   during this implementation.

The flow still depends on n8n/provider runtime behavior. Execute an end-to-end
staging session before production, including an ambiguous Sheets timeout. The
lookup+append pattern is not a transactional exactly-once guarantee across arbitrary
external failures; the gateway serializes access and avoids automatic replays.

## Django setup

Use the existing Python environment and backend requirements. Configure the
existing SECRET_KEY and DB_NAME/DB_USER/DB_PASSWORD/DB_HOST/DB_PORT variables plus:

```dotenv
VOICE_N8N_URL=https://YOUR_N8N_HOST/webhook/YOUR_PATH
VOICE_N8N_TOKEN=YOUR_SERVER_SIDE_HEADER_SECRET
```

Create `backend/logs/` for the existing file logger. From backend:

```powershell
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py check
```

Use MySQL/InnoDB for cross-worker row locking. The SQLite test suite verifies
behavior but does not establish MySQL concurrency behavior. Deploy Django behind
HTTPS with restricted hosts/CORS and DEBUG=False. Set a request-size limit suitable
for the 2 MB audio upload cap. Protect the API using existing JWT auth.

Request receipts contain response audio and personal details for recovery. Apply
your retention policy: purge voice ownership/receipt records after inactive
sessions expire (workflow inactivity expiry is 24 hours), and remove expired n8n
Data Table rows. Workflow execution-data persistence is disabled in this export;
also review instance-level logging/retention. Receipt cleanup is an operational
requirement; no recurring deletion has been scheduled for you.

## Flutter setup

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=https://YOUR_API_HOST/api/v1/
```

Use a reachable HTTPS backend address on physical devices. The old localhost
default remains for existing desktop development. The API URL must end in `/`.
Keep VOICE_N8N_TOKEN and provider keys out of dart-define.

For the legacy job-extraction feature only, supply
`--dart-define=VOICE_WEBHOOK_URL=https://YOUR_LEGACY_JOB_EXTRACTION_ENDPOINT`.
The supplied personal-details workflow is incompatible with the legacy transcript
job extractor, so do not point both features at that workflow.

On Windows, Flutter dependency resolution reported that native plugin builds
require Developer Mode/symlink support. Enable that in Windows Settings before
native builds. iOS builds and permission testing require macOS/Xcode and a device.
The recorder uses 16 kHz mono PCM16, ends after approximately 2.2 seconds of silence
after sustained speech (with a four-second minimum), fails after 15 seconds without speech, and caps an answer at 45 seconds.
The simple amplitude threshold needs validation on your target microphones and
farm environments. No on-device speech engine runs concurrently with this recorder.

## API contract

Authenticated `POST /api/v1/voice-form/`; `Authorization: Bearer <access token>`.
JSON for start/status/confirm/text answers; multipart/form-data for audio answers.

| Field | Meaning |
|---|---|
| action | start, answer, status, confirm |
| session_id | Client UUID created before start; Django binds it to the user |
| request_id | UUID per immutable attempt; same ID+content returns cached response |
| language | en-IN, hi-IN, mr-IN; n8n session language is authoritative after start |
| question_id | Required for answer/confirm; opaque version:index from response |
| audio | answer only: mono PCM16 16000 Hz WAV, 0.1–60 sec, max 2 MB |
| transcript | Alternative to audio for testing/accessibility, max 4000 chars |
| confirm | Required explicit boolean for confirm; false plus field edits that field |
| field | name, age, mobile, email or city when requesting correction |

One JSON response contains success, session_id, question_id, language, transcript,
updates, answers, question, currentQuestion, completed, awaiting_confirmation,
session_status, submission_status, answer_state, audio, audio_error and error.
`audio` is null or `{mime_type:"audio/wav",data:"BASE64_WAV"}`. Error is null or
`{code,message}` (input errors may add details). answer_state is awaiting_answer,
accepted, awaiting_confirmation, completed or error. session_status includes active,
awaiting_confirmation, submitted and stopped. Submission success is determined by
n8n after the approved Sheets path, never inferred from the last answer.

Errors use 400 validation, 401 auth, 404 ownership/missing session, 409 stale or
overlapping requests, 410 expired workflow session, and 502 provider/transport
failure. A completed form can have audio_error if TTS failed: recover with status
to replay the thank-you; do not submit again. There is no separate completed POST.

On ambiguous network failure, keep the session ID, wait 180 seconds and call status
with a new request ID. Do not replay an answer under a new ID. Flutter follows
this recovery path. Explicit user confirmation is required before Sheets submission.

## Verification

Executed results (3 November 2026):

| Check | Actual result |
|---|---|
| Farmer `flutter analyze --no-pub` | Pass: no issues |
| Farmer `flutter test --no-pub` | Pass: 6 tests (5 voice + existing app smoke test) |
| Django voice suite with isolated SQLite settings | Pass: 10 tests, including local HTTP transport |
| Django migration consistency | Pass: no changes detected |
| n8n Code-node harness | Pass: all 3 language journeys, invalid/stale answers, duplicate branch, thank-you/TTS-failure/stopped recovery |
| `git diff --check` | Pass |

Backend verification used Django 6.0.7 and DRF 3.17.1, matching the repository pins,
with test support packages installed in the project-local directory. The initial
default backend startup failed due to missing environment dependencies; no live
MySQL configuration was supplied. No production database migration was executed.
Flutter package resolution downloaded the dependencies but its native plugin
setup step reported missing Windows symlink support. Analysis and tests subsequently
ran successfully with `--no-pub`; this does not establish a successful native build.

Run from backend with the project's installed dependencies:

```powershell
python manage.py test voice --settings=voice.test_settings
python manage.py makemigrations --check --dry-run --settings=voice.test_settings
```

From farmer_app: `flutter test --no-pub` and `flutter analyze --no-pub`.
From repository root: `node scripts/test_voice_workflow.cjs`.

Local tests cover permission-denied behavior using a fake media adapter, multiple
question transitions, duplicate confirmations, final playback ordering, recovery,
WAV encoding/validation, auth/ownership, request replay, timeouts, stale questions,
and all three workflow languages. HTTP integration uses a local fake workflow over
real HTTP; the Code-node tests execute the exported JS with fake provider outputs.

Not verified: physical microphone permissions/capture/playback, native builds,
live n8n Data Table operations, Sarvam/Gemini quality, Google Sheets writes,
MySQL concurrency or production deployment. The user requested an import file,
so the workflow has not been activated or published.

Pre-existing hiring authorization/configuration findings remain in the audit report.

## Live deployment verification — 2026-11-03

Workflow `qEsIpIknemrpJrsf` is published on the configured n8n Cloud host.
The production webhook rejects unauthenticated requests (403) and accepts the
server token. Live start requests succeeded in English, Hindi and Marathi.
Hindi/Marathi WAV output was decoded and verified at 22050 Hz. A synthetic
English text answer advanced from name to age; status recovered that question
with valid WAV audio. A stale answer was rejected (409), and empty input was
rejected (400). No Sheets row was submitted during these checks.

Local MySQL80 is running, but a passwordless local root connection was rejected.
Django startup awaits the existing database credentials in backend/.env.
Device microphone/playback, live STT, final confirmation/Sheets write, and
end-to-end Flutter-to-Django execution remain unverified.

## Local backend running — 2026-11-03

Imported the 21-table krishiment_db section of database/finalyear_backup.sql
into a newly created local MySQL database; no existing database was overwritten.
The separate labourconnect section was not imported. The backup is Git-ignored.
Database credentials and a generated Django secret are stored only in backend/.env.

Installed backend/requirements.txt in backend/.venv. pip check passed; Django
system checks passed; voice.0001_initial applied successfully. All 10 isolated
voice tests passed with this environment.

Django is running locally at http://127.0.0.1:8000. To restart from the project
root, run `powershell -File scripts/start-backend.ps1`. This is a local development
server, bound to loopback; a physical phone cannot reach this address directly.

Live HTTP testing through Django verified: unauthenticated request rejected
(401), JWT-authenticated start (200), valid WAV audio, identical-request replay
returning the cached response, and a synthetic text answer advancing to age.
The temporary local test account and its voice receipts were removed afterward.
No existing user account was changed. n8n test sessions remain subject to its
retention policy. Device recording/playback, live STT and final Sheets submission
are still unverified.

## Browser listening diagnosis — 2026-11-03

Observed a live empty_transcript (422) response: an audio request reached the
workflow but did not yield recognized speech. This does not establish whether
microphone selection, input volume, or recording timing caused the empty result.
Replaced the single-sample peak detector with RMS-based sustained-sound detection,
enabled recorder echo cancellation/noise suppression/automatic gain, extended
initial listening time, and added a microphone input meter and speak-now guidance.
Flutter analysis passed and all seven voice_controller_test.dart tests passed,
including click rejection and quiet sustained speech. Physical microphone
behavior still requires the user's live retry; automated tests do not verify it.

## Expanded multilingual address form — pending live deployment

Required fields: name, age, mobile, city/village, address, district, state and
six-digit Indian PIN code. Email remains optional. The same n8n session owns
all fields; address details stay in answers_json, requiring no new database
columns. Older unfinished five-field sessions collect missing fields before
confirmation. Already submitted sessions retain their historical completion.

The generated workflow asks all nine questions in English, Hindi and Marathi.
Extraction supports mixed-language answers, keeps proper names/addresses in their
original script, and normalizes Devanagari digits for age/mobile/PIN. Sarvam STT
is explicitly pinned to saaras:v3 with codemix mode and the session language.
Reference: https://docs.sarvam.ai/api-reference/speech-to-text/transcribe

Before publishing, append these exact Sheet headers after the existing columns:
Address, District, State, PIN Code. The workflow maps them through the original
confirmation/duplicate-check/append flow. Do not replace or reorder existing
columns. A fresh deployment backup and credential-preserving update are stored
in ignored n8n/*.private.json files; portable exports omit webhook credentials.

Recording keeps OS/browser echo cancellation, noise suppression and automatic
gain. It calibrates ambient RMS for 600 ms before displaying Listening, then
requires sustained sound above an adaptive threshold. It retains the 45-second
cap and 15-second no-speech timeout. This is energy detection, not a trained
speech/noise classifier; nearby voices and changing loud noise can still trigger
it. Do not claim field noise cancellation has been verified without device tests.

Verification: Flutter analyze passed; eight voice tests passed (including steady
noise rejection); all ten backend voice tests passed with local networking
allowed. The restricted-network run failed its local HTTP test; its permitted
rerun passed. Workflow code tests passed three nine-field language journeys,
Indic-digit normalization, invalid address/PIN rejection, legacy-session upgrade,
required-address skip rejection, and the preserved confirmation path. These are
local fixture tests, not new live STT or Sheets verification.

Deployment status: the live editor was inspected after the import handoff and
still contained the old five-field Conversation Engine. No new version was
published. The user must finish importing the prepared credential-preserving
file before the Sheet headers and live deployment can be verified. The local
backend was restarted and returned HTTP 200; Flutter recompiled successfully
but reported no connected browser client at that moment.
