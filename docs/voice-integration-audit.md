# Voice integration audit and design

Audit baseline: main at 6c0b8a2. Source inspection preceded implementation.
The user confirmed Django is the intended backend and subsequently supplied
`Voice form agent 2 (1).json` in the workspace.

## Existing implementation

- Two independent Flutter apps: farmer uses GoRouter, local StatefulWidget form
  state and ChangeNotifier providers (Riverpod is declared); labour uses named
  Navigator routes and Provider/ChangeNotifier. Both have Dio API services,
  secure JWT storage, onboarding, profiles, jobs and dashboards. Some labour
  notifications/profile/earnings/chat screens still contain mock/placeholder data.
- Farmer job form uses PostJobFormState, JobService and explicit review/post.
  VoiceFillDialog uses speech_to_text with English/Hindi/Marathi locale choices.
  VoiceFormService maps extracted job fields into the existing editable form.
- Django REST Framework has accounts, farmers, labour, jobs, dashboard,
  notifications, market and placeholder chat/payments/common apps; services and
  repositories isolate ORM access. MySQL is configured through python-decouple.
  Migrations define users/OTP, farmer/labour profiles, jobs/applications/worker
  requests, notifications, market history and forecast cache. No live database
  credentials or database contents were supplied.
- OTP verification returns access/refresh tokens and user. Services attach Bearer
  tokens explicitly. Refresh tokens are stored but no refresh route is registered.
- n8n owns conversation state in voice_form_sessions (language, index, answers,
  status, submission status, optimistic version, inactivity expiry). Sarvam STT,
  Gemini extraction, Sarvam TTS, validation/repeat/correct/skip/stop exist.
  Explicit confirm=true runs Sheets lookup, append, then marks submitted.

## Existing API surface

Base `/api/v1/`. Success is `{success:true,message,data}`; errors are
`{success:false,message,errors}`. Models are represented by their DRF serializers.

| Routes | Methods / request | Response data |
|---|---|---|
| auth/register/ | POST phone_number,role,email,username,password | id,phone_number,role |
| auth/send-otp/, auth/verify-otp/ | POST phone_number; verify also otp | null; access,refresh,user |
| auth/me/ | GET authenticated | id,phone_number,role,email,username |
| jobs/, jobs/{uuid}/ | GET/POST; GET/PUT/DELETE | Job or list |
| jobs/all/, jobs/my-applications/ | GET | jobs; applications with nested job |
| jobs/{uuid}/apply/, applications/{uuid}/accept/ | POST | application |
| jobs/{uuid}/applications/, nearby-workers/ | GET; radius optional for workers | applications; scored workers |
| jobs/{uuid}/request-worker/ | POST labour UUID (aliases accepted) | worker request |
| jobs/my-requests/, incoming-requests/ | GET | worker requests |
| jobs/requests/{uuid}/accept/, decline/ | POST | worker request |
| farmer/profile/, labour/profile/ | GET/POST/PUT/DELETE profile fields | profile |
| labour/search/, nearby/ | GET filters; nearby lat,lng,radius | labour profiles |
| labour/location/ | POST latitude,longitude,is_online | validated coordinates |
| dashboard/, notifications/ | GET | stats/recent_jobs/nearby_labour; notifications |
| market/crops/, mandis/ | GET; crop,district filters | crops; mandis |
| market/prices/latest/, prices/history/, compare/, forecast/ | GET crop,mandi and range/horizon | price/history/comparison/forecast |

Job payload: title, description, category, location, latitude, longitude, salary,
workers_required, start_date, end_date, optional job_image. Server owns UUID,
created_by, workers_hired, status and timestamps. Salary/coordinates are decimals;
dates are ISO dates. Swagger/ReDoc routes exist. The local Postman workspace has
no collection or executable contract, only globals and a workspace binding.

## Bugs and conflicts found

1. The original voice client posts transcript/text/message without action or
   session_id, incompatible with the supplied workflow's required actions.
2. Workflow fields are name/age/mobile/email/city, not job fields. Mapping them to
   the job form would silently lose data or overwrite job location incorrectly.
3. Workflow returns WAV+metadata headers for start/answer and JSON otherwise;
   original client expects JSON. Confirmation omits thank-you audio.
4. Android release manifest lacks microphone/network permission and recognition
   service query; iOS lacks microphone/speech usage descriptions.
5. Dialog sets busy only after awaiting speech.stop(), allowing double requests;
   it has post-await setState calls without mounted checks and no HTTP cancellation.
6. Hardcoded test webhook/base URL, transcript/response logging, permissive
   malformed JSON handling, no raw recording/player/resume/request IDs.
7. Workflow has no caller question/version check: stale answers can fill the next
   field. Sheets lookup+append alone does not prevent simultaneous confirmations.
8. Backend: application acceptance/listing lacks job-owner authorization;
   LabourSerializer exposes writable user; worker acceptance is not transactional;
   reject-application view has no URL. These pre-existing hiring issues are outside
   the voice feature and must be addressed before broad production exposure.
9. DEBUG defaults true, wildcard hosts/CORS, OTP console output, verbose Dio
   logging and no OTP rate limits are development-oriented settings.
10. Existing backend tests are placeholders; Flutter tests only smoke-test root
    widgets. Backend cannot boot in the supplied Python environment initially
    (missing pymysql, python-decouple and no DB configuration).

## Integration decisions

Keep the supplied personal-details workflow and add a separate Voice Form entry.
Preserve existing job screens and transcript-based job fill. n8n remains the sole
owner of answers, question order, validation and completion. Django stores only
session ownership and request receipts, not a competing conversation state.

Use authenticated POST `/api/v1/voice-form/` with action start/answer/status/confirm.
Use one JSON response for all paths, with inline base64 WAV audio. Input recording
is mono 16 kHz PCM16 WAV, multipart audio for answers. Language is en-IN/hi-IN/mr-IN.
session_id is a client-generated UUID, bound to the authenticated user on start.
request_id identifies an immutable attempt; question_id contains the n8n version
and field index. Replays return a receipt; stale answers are rejected by n8n.

Keep confirmation explicit. Only the existing n8n confirmation branch writes
Sheets. Django serializes requests per session; a timeout quarantines mutations
until the bounded n8n execution has ended, then the client recovers through status.
Never automatically replay a possibly committed answer/confirmation after timeout.
Protect the production webhook with header authentication so clients cannot bypass
serialization. Configure n8n execution timeout below the Django quarantine window.

Flutter transitions: permission -> start/status -> speaking -> listening ->
processing -> speaking; confirmation pauses for user approval. Completed becomes
visible only after final audio finishes. Backgrounding stops audio and resumes
through status. Empty audio and provider errors keep the session recoverable.

## Required change boundaries

- Existing farmer API constants, Android manifest, iOS plist, voice service/dialog:
  environment configuration and independent bug fixes.
- New farmer voice conversation service, controller/audio adapter and screen;
  two dependencies for actual recording/playback, reused Dio/auth/secure storage.
- New Django voice gateway, ownership/receipt models+migration, routes/settings,
  tests and deployment configuration example.
- Derived n8n export: consistent JSON audio, stale-question protection, status
  replay/thank-you audio, deterministic session ID, provider error paths.
  Preserve original export as supplied.

Live provider calls, device permissions and Sheets writes require configured
credentials and an activated workflow. Mock tests are not proof of those services.
