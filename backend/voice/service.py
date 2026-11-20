import base64
import hashlib
import io
import json
import wave
from datetime import timedelta
from urllib.parse import urlparse

import requests
from django.conf import settings
from django.db import transaction
from django.utils import timezone

from .models import VoiceAccess, VoiceReceipt


def failure(code, message, session_id=None):
    return dict(success=False, session_id=str(session_id) if session_id else None,
                question_id=None, language=None, transcript=None, updates={}, answers={},
                question=None, currentQuestion=None, completed=False,
                awaiting_confirmation=False, session_status=None,
                submission_status=None, audio=None, audio_error=None,
                answer_state='error',
                error=dict(code=code, message=message))


def validate_wav(raw):
    if not raw or len(raw) > 2_000_000:
        raise ValueError('Audio must be a nonempty WAV shorter than 60 seconds.')
    try:
        with wave.open(io.BytesIO(raw), 'rb') as audio:
            if (audio.getnchannels(), audio.getsampwidth(), audio.getframerate(), audio.getcomptype()) != (1, 2, 16000, 'NONE'):
                raise ValueError('Use mono 16 kHz PCM16 WAV audio.')
            frames = audio.getnframes()
            pcm = audio.readframes(frames)
            if not 1600 <= frames <= 960000 or len(pcm) != frames * 2:
                raise ValueError('Audio must contain 0.1–60 seconds of valid samples.')
            if not any(pcm):
                raise ValueError('No audio was detected.')
    except (wave.Error, EOFError) as exc:
        raise ValueError('Invalid WAV audio.') from exc


def call_workflow(payload, raw):
    url = settings.VOICE_N8N_URL
    if urlparse(url).scheme != 'https' or not settings.VOICE_N8N_TOKEN:
        raise ValueError('Voice workflow is not configured.')
    kwargs = dict(headers={'X-Voice-Token': settings.VOICE_N8N_TOKEN},
                  timeout=(5, 110), allow_redirects=False)
    if raw is not None:
        kwargs.update(data=payload, files={'audio': ('answer.wav', raw, 'audio/wav')})
    else:
        kwargs['json'] = payload
    with requests.post(url, **kwargs) as response:
        if len(response.content) > 8_000_000:
            raise ValueError('Voice response exceeded the size limit.')
        body = response.json()
        if not isinstance(body, dict) or not isinstance(body.get('success'), bool):
            raise ValueError('Unexpected workflow response. Import the integrated workflow.')
        if body.get('session_id') not in (None, payload['session_id']):
            raise ValueError('Workflow returned the wrong session.')
        if body['success']:
            if body.get('session_id') != payload['session_id'] or not body.get('question_id'):
                raise ValueError('Workflow omitted session/question metadata.')
            audio = body.get('audio')
            if audio:
                decoded = base64.b64decode(audio['data'], validate=True)
                if audio.get('mime_type') != 'audio/wav' or decoded[:4] != b'RIFF' or decoded[8:12] != b'WAVE':
                    raise ValueError('Workflow returned invalid playback audio.')
        status = response.status_code
        if status < 200 or status >= 600 or 300 <= status < 400:
            raise ValueError('Unexpected workflow HTTP status.')
        return body, status


def dispatch(user, data):
    payload = {k: str(v) if k in ('session_id', 'request_id') else v
               for k, v in data.items() if k != 'audio'}
    sid = data['session_id']
    raw = data['audio'].read(2_000_001) if data.get('audio') else None
    if raw is not None:
        try:
            validate_wav(raw)
        except ValueError as exc:
            return failure('invalid_audio', str(exc), sid), 400
    digest = hashlib.sha256(json.dumps(payload, sort_keys=True).encode() + (raw or b'')).hexdigest()
    # Row lock serializes all callers for this session across Django workers.
    # No answers or question state are stored here.
    with transaction.atomic():
        if data['action'] == 'start':
            access, _ = VoiceAccess.objects.get_or_create(id=sid, defaults={'user': user})
        try:
            access = VoiceAccess.objects.select_for_update().get(id=sid, user=user)
        except VoiceAccess.DoesNotExist:
            return failure('session_not_found', 'Session not found.', sid), 404
        receipt = VoiceReceipt.objects.filter(session=access, request_id=data['request_id']).first()
        if receipt:
            if receipt.fingerprint != digest:
                return failure('request_conflict', 'Request ID was reused with different content.', sid), 409
            return receipt.response, receipt.http_status
        if access.blocked_until and access.blocked_until > timezone.now():
            return failure('request_in_progress', 'A previous request may still be running. Wait before checking status.', sid), 409
        if data['action'] == 'start' and VoiceReceipt.objects.filter(session=access).exists():
            return failure('session_exists', 'Use status to resume this session.', sid), 409
        # Commit quarantine before making the remote call, surviving worker crashes.
        access.blocked_until = timezone.now() + timedelta(seconds=180)
        access.save(update_fields=['blocked_until'])
        receipt = VoiceReceipt.objects.create(session=access, request_id=data['request_id'],
            fingerprint=digest, response=failure('outcome_unknown', 'Check status after 180 seconds; do not resend this answer.', sid), http_status=409)
    uncertain = False
    try:
        body, status = call_workflow(payload, raw)
        uncertain = status >= 500
    except (requests.RequestException, ValueError, KeyError, TypeError):
        body, status = failure('workflow_unavailable', 'Voice processing could not be verified. Wait 180 seconds, then recover using status.', sid), 502
        uncertain = True
    with transaction.atomic():
        access = VoiceAccess.objects.select_for_update().get(id=sid)
        receipt.response, receipt.http_status = body, status
        receipt.save(update_fields=['response', 'http_status'])
        if not uncertain:
            access.blocked_until = None
            access.save(update_fields=['blocked_until'])
    return body, status
