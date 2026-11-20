"""Derive the integration export without altering the user's original workflow."""
import json
from pathlib import Path
from extend_voice_workflow import extend

root = Path(__file__).resolve().parents[1]
flow = json.loads((root / 'Voice form agent 2 (1).json').read_text(encoding='utf-8'))
nodes = {n['name']: n for n in flow['nodes']}

def edit(name, before, after):
    code = nodes[name]['parameters']['jsCode']
    assert before in code, (name, before)
    nodes[name]['parameters']['jsCode'] = code.replace(before, after)

# Client identifiers are generated before start, so a lost response is recoverable.
edit('Normalize Request', "const action = String(body.action", "const action = String(body.action")
edit('Normalize Request', "if (action === 'start') {", """if (!/^[0-9a-f-]{36}$/i.test(String(body.request_id || ''))) return fail('invalid_request_id', 'request_id must be a UUID', 400);
if (!/^[0-9a-f-]{36}$/i.test(sessionId)) return fail('invalid_session', 'session_id must be a UUID', 400);
if (action === 'start') {""")
edit('Normalize Request', 'sessionId: null, text:', 'sessionId: sessionId, text:')
edit('Normalize Request', 'field: body.field ?', 'questionId: String(body.question_id || \'\'), field: body.field ?')
edit('Conversation Engine', "const id = 'vf_' + Date.now().toString(36) + Math.random().toString(36).slice(2, 12) + Math.random().toString(36).slice(2, 6);", 'const id = norm.sessionId;')
# Version is the question token, even when a correction moves backwards.
edit('Conversation Engine', 'questionFor(s), completed: s.submission', "(s.submission === 'submitted' ? T[s.language].done : questionFor(s)), completed: s.submission")
edit('Conversation Engine', "const questionFor = (s) => {", "const questionFor = (s) => {\n  if (s.status === 'stopped') return T[s.language].stopped;")
edit('Session Check', "return { json: { route: n.action", """if (['answer', 'confirm'].includes(n.action) && n.questionId !== String(session.version) + ':' + String(session.idx)) return bad('stale_question', 'Question changed. Recover using status before answering.', 409);
return { json: { route: n.action""")
edit('Conversation Engine', "return respond(fail('already_submitted', 'This session was already submitted.', 409, s));", "return respond(mk(Object.assign({}, base, { completed: true, awaitingConfirmation: false, question: T[s.language].done })));" )
edit('Mark Submitted', 'd.append ? d.successReply : d.dupReply', 'd.successReply')
edit('Sheets Error', 'Nothing was submitted; please retry.', 'The outcome is uncertain. Recover the session before retrying confirmation.')

compose = nodes['Compose Reply']['parameters']['jsCode']
compose = compose[:compose.index('let act = null;')] + """
// Persisted row version after insert/update, or current version for read-only replies.
let version = Number($json.version) || 1;
try { if (!$json.version) version = $('Session Check').first().json.session.version; } catch (_) {}
response.question_id = String(version) + ':' + String(response.currentQuestion === null ? 0 : response.currentQuestion);
response.answer_state = !response.success ? 'error' : (response.completed ? 'completed' : (response.awaiting_confirmation ? 'awaiting_confirmation' : (Object.keys(response.updates).length ? 'accepted' : 'awaiting_answer')));
const wantsAudio = !!r.success && !!r.question && !!r.language;
return { json: { response, httpStatus: r.httpStatus || 200, needsAudio: wantsAudio } };
"""
nodes['Compose Reply']['parameters']['jsCode'] = compose

build = nodes['Build WAV Audio']['parameters']['jsCode']
build = build.replace("success: false, error: { code: code, message: message }, audio: null", "audio_error: { code: code, message: message }, audio: null")
build = build.replace('httpStatus: status || 502', 'httpStatus: base.httpStatus')
build = build[:build.index('const binary = await')] + """
return { json: { httpStatus: base.httpStatus, response: Object.assign({}, response, {
  audio: { mime_type: 'audio/wav', data: wav.toString('base64') }
}) } };
"""
nodes['Build WAV Audio']['parameters']['jsCode'] = build
flow['connections']['Build WAV Audio'] = {'main': [[{'node': 'Respond JSON', 'type': 'main', 'index': 0}]]}
# Unused binary response nodes are kept for reference, disconnected from execution.
for name in ('Sarvam Speech to Text', 'Sarvam Text to Speech', 'Gemini Extract Answer'):
    nodes[name]['onError'] = 'continueRegularOutput'
nodes['Get Session']['alwaysOutputData'] = True
nodes['Webhook']['parameters']['authentication'] = 'headerAuth'
# Credential value must be configured inside n8n, never embedded in the export.
nodes['Webhook'].pop('credentials', None)
flow['name'] = 'Voice form agent — Django integration'
flow['active'] = False
flow.setdefault('settings', {})['executionTimeout'] = 120
flow['settings']['saveDataSuccessExecution'] = 'none'
flow['settings']['saveDataErrorExecution'] = 'none'
flow.pop('id', None)
flow.pop('versionId', None)
flow.pop('pinData', None)
extend(nodes)
out = root / 'n8n' / 'voice-form.integrated.json'
out.parent.mkdir(exist_ok=True)
out.write_text(json.dumps(flow, ensure_ascii=False, indent=2), encoding='utf-8')
print(out)
