import io
import uuid
import wave
from datetime import timedelta
from unittest.mock import patch
import requests
from django.contrib.auth import get_user_model
from django.test import TestCase
from django.utils import timezone
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework.test import APIClient
from .models import VoiceAccess, VoiceReceipt
from .service import validate_wav


def wav_bytes():
    output = io.BytesIO()
    with wave.open(output, 'wb') as wav:
        wav.setparams((1, 2, 16000, 0, 'NONE', 'not compressed'))
        wav.writeframes(b'\x01\x02' * 8000)
    return output.getvalue()


class VoiceGatewayTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.user = get_user_model().objects.create_user(username='farmer', phone_number='9000000000', role='farmer')
        self.client.force_authenticate(self.user)
        self.sid = str(uuid.uuid4())

    def payload(self, action='start', **extra):
        return dict(action=action, session_id=self.sid, request_id=str(uuid.uuid4()), language='mr-IN', **extra)

    def response(self, **extra):
        return dict(success=True, session_id=self.sid, question_id='1:0', language='mr-IN',
                    answers={}, updates={}, question='तुमचे पूर्ण नाव काय आहे?', completed=False,
                    awaiting_confirmation=False, session_status='active', submission_status='pending', **extra)

    @patch('voice.service.call_workflow')
    def test_start_and_replay_do_not_call_upstream_twice(self, workflow):
        workflow.return_value = (self.response(), 200)
        payload = self.payload()
        first = self.client.post('/api/v1/voice-form/', payload)
        second = self.client.post('/api/v1/voice-form/', payload)
        self.assertEqual(first.status_code, 200)
        self.assertEqual(first.data, second.data)
        self.assertEqual(workflow.call_count, 1)
        self.assertEqual(VoiceReceipt.objects.count(), 1)

    @patch('voice.service.call_workflow')
    def test_changed_replay_is_rejected(self, workflow):
        workflow.return_value = (self.response(), 200)
        payload = self.payload()
        self.client.post('/api/v1/voice-form/', payload)
        payload['language'] = 'hi-IN'
        self.assertEqual(self.client.post('/api/v1/voice-form/', payload).status_code, 409)
        self.assertEqual(workflow.call_count, 1)

    def test_unauthenticated_request(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload()).status_code, 401)

    def test_session_ownership(self):
        other = get_user_model().objects.create_user(username='other', phone_number='9000000001')
        VoiceAccess.objects.create(id=self.sid, user=other)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload('status')).status_code, 404)

    @patch('voice.service.call_workflow')
    def test_timeout_quarantines_and_does_not_replay(self, workflow):
        workflow.side_effect = requests.Timeout()
        payload = self.payload()
        self.assertEqual(self.client.post('/api/v1/voice-form/', payload).status_code, 502)
        self.assertEqual(self.client.post('/api/v1/voice-form/', payload).status_code, 502)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload('status')).status_code, 409)
        self.assertEqual(workflow.call_count, 1)
        VoiceAccess.objects.filter(id=self.sid).update(blocked_until=timezone.now() - timedelta(seconds=1))
        workflow.side_effect = None
        workflow.return_value = (self.response(), 200)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload('status')).status_code, 200)

    @patch('voice.service.call_workflow')
    def test_upload_and_language_contract(self, workflow):
        VoiceAccess.objects.create(id=self.sid, user=self.user)
        workflow.return_value = (self.response(), 200)
        for lang in ['en-IN', 'hi-IN', 'mr-IN']:
            payload = self.payload('answer', question_id='1:0')
            payload['language'] = lang
            payload['audio'] = SimpleUploadedFile('answer.wav', wav_bytes(), content_type='audio/wav')
            self.assertEqual(self.client.post('/api/v1/voice-form/', payload, format='multipart').status_code, 200)
            self.assertEqual(workflow.call_args.args[0]['language'], lang)
            self.assertEqual(workflow.call_args.args[1], wav_bytes())

    def test_empty_invalid_audio_and_missing_question(self):
        VoiceAccess.objects.create(id=self.sid, user=self.user)
        for blob in [b'', b'not a wav']:
            payload = self.payload('answer', question_id='1:0')
            payload['audio'] = SimpleUploadedFile('answer.wav', blob)
            self.assertEqual(self.client.post('/api/v1/voice-form/', payload, format='multipart').status_code, 400)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload('answer', transcript='Hello')).status_code, 400)
        with self.assertRaises(ValueError):
            validate_wav(wav_bytes()[:44])

    @patch('voice.service.call_workflow')
    def test_confirmation_requires_explicit_choice(self, workflow):
        VoiceAccess.objects.create(id=self.sid, user=self.user)
        self.assertEqual(self.client.post('/api/v1/voice-form/', self.payload('confirm', question_id='6:5')).status_code, 400)
        workflow.assert_not_called()

    @patch('voice.service.call_workflow')
    def test_stale_question_error_is_preserved(self, workflow):
        VoiceAccess.objects.create(id=self.sid, user=self.user)
        workflow.return_value = ({'success': False, 'error': {'code': 'stale_question'}}, 409)
        result = self.client.post('/api/v1/voice-form/', self.payload('answer', question_id='1:0', transcript='Name'))
        self.assertEqual(result.status_code, 409)
        self.assertEqual(result.data['error']['code'], 'stale_question')
