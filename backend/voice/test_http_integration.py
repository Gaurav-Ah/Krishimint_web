"""Real HTTP transport to a local fake workflow, no external Sheets/provider writes."""
import json
import threading
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from unittest.mock import patch
import requests
from django.contrib.auth import get_user_model
from django.test import TestCase
from rest_framework.test import APIClient


class HttpIntegrationTests(TestCase):
    def test_gateway_forwards_authenticated_conversation_over_http(self):
        received = []
        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *args):
                pass

            def do_POST(self):
                payload = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
                received.append((payload, self.headers.get('X-Voice-Token')))
                index = sum(p['action'] == 'answer' for p, _ in received)
                completed = payload['action'] == 'confirm'
                body = dict(success=True, session_id=payload['session_id'], question_id=f'{index + 1}:{index}',
                    language=payload['language'], transcript=payload.get('transcript'), answers={}, updates={},
                    question='Thank you' if completed else 'Next question', currentQuestion=index,
                    completed=completed, awaiting_confirmation=index == 2 and not completed,
                    session_status='submitted' if completed else 'active', submission_status='submitted' if completed else 'pending',
                    audio=None, audio_error=None, error=None)
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps(body).encode())

        server = ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        original_post = requests.post
        def local_post(url, **kwargs):
            # Only the destination is substituted; requests encodes and transports
            # the real gateway payload, headers and response.
            return original_post(f'http://127.0.0.1:{server.server_port}/', **kwargs)
        try:
            client = APIClient()
            user = get_user_model().objects.create_user(username='http-test', phone_number='9000000002')
            client.force_authenticate(user)
            sid = str(uuid.uuid4())
            with patch('voice.service.requests.post', side_effect=local_post):
                question = None
                for action, extra in [('start', {}), ('answer', {'transcript': 'आशा'}),
                        ('answer', {'transcript': 'तीस'}), ('status', {}), ('confirm', {'confirm': True})]:
                    payload = dict(action=action, session_id=sid, request_id=str(uuid.uuid4()), language='mr-IN', **extra)
                    if action in ('answer', 'confirm'):
                        payload['question_id'] = question
                    response = client.post('/api/v1/voice-form/', payload, format='json')
                    self.assertEqual(response.status_code, 200, response.data)
                    question = response.data['question_id']
                self.assertTrue(response.data['completed'])
                self.assertEqual(len(received), 5)
                self.assertTrue(all(token == 'local-test-token' for _, token in received))
        finally:
            server.shutdown()
            server.server_close()
            thread.join(timeout=2)
