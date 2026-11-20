// Execute the exported n8n Code nodes themselves with deterministic provider inputs.
// This is a local workflow-logic test, not a live n8n/Sarvam/Gemini/Sheets test.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const flow = JSON.parse(fs.readFileSync(require('node:path').join(__dirname, '../n8n/voice-form.integrated.json'), 'utf8'));
const nodes = Object.fromEntries(flow.nodes.map(n => [n.name, n]));
const AsyncFunction = Object.getPrototypeOf(async function(){}).constructor;
let context = {};
async function run(name, json, binary = {}) {
  const code = nodes[name].parameters.jsCode;
  const item = {json, binary};
  const result = await new AsyncFunction('$json', '$input', '$', 'Buffer', code)(
    json, {item, all: () => [item]}, key => ({first: () => {
      if (!context[key]) throw Error(`Node not executed: ${key}`);
      return context[key];
    }}), Buffer);
  context[name] = Array.isArray(result) ? result[0] : result;
  return context[name].json;
}
let count = 0;
(async () => {
  for (const language of ['en-IN', 'hi-IN', 'mr-IN']) {
    context = {};
    const sid = '11111111-1111-4111-8111-111111111111';
    const req = {session_id: sid, request_id: '22222222-2222-4222-8222-222222222222', language};
    await run('Normalize Request', {body: {...req, action: 'start'}});
    let engine = await run('Conversation Engine', {});
    assert.equal(engine.next, 'insert');
    assert.equal(engine.row.session_id, sid);
    let row = {...engine.row, id: 1, updatedAt: new Date().toISOString()};
    let composed = await run('Compose Reply', row);
    assert.equal(composed.response.question_id, '1:0');
    assert.equal(composed.needsAudio, true);
    const values = language === 'en-IN'
      ? ['Asha Patil', '30', '9876543210', 'asha@example.test', 'Pune', 'House 12, Main Road, near school', 'Pune', 'Maharashtra', '411001']
      : ['आशा पाटील', '३०', '९८७६५४३२१०', 'asha@example.test', 'पुणे', 'घर क्रमांक १२, मुख्य रस्ता, शाळेजवळ', 'पुणे', 'महाराष्ट्र', '४११००१'];
    for (let i = 0; i < values.length; i++) {
      await run('Normalize Request', {body: {...req, action: 'answer', question_id: `${row.version}:${row.current_index}`, transcript: values[i]}});
      assert.equal((await run('Session Check', row)).route, 'answer');
      await run('Prepare Extraction', {});
      const candidate = value => ({candidates: [{content: {parts: [{text: JSON.stringify({intent: 'answer', value, confidence: 1, needs_clarification: false})}]}}]});
      if ([1, 5, 8].includes(i)) {
        const invalid = await run('Conversation Engine', candidate(i === 5 ? 'x' : '999'));
        assert.equal(invalid.next, 'respond');
        assert.equal(invalid.reply.currentQuestion, i);
      }
      engine = await run('Conversation Engine', candidate(values[i]));
      assert.equal(engine.next, 'update');
      row = {...row, ...engine.update};
      composed = await run('Compose Reply', row);
      assert.equal(composed.response.currentQuestion, i + 1);
      assert.equal(composed.response.question_id, `${row.version}:${i + 1}`);
    }
    assert.equal(composed.response.awaiting_confirmation, true);
    await run('Normalize Request', {body: {...req, action: 'answer', question_id: '1:0', transcript: 'stale'}});
    assert.equal((await run('Session Check', row)).reply.error.code, 'stale_question');
    await run('Normalize Request', {body: {...req, action: 'confirm', question_id: `${row.version}:${values.length}`, confirm: true}});
    await run('Session Check', row);
    engine = await run('Conversation Engine', {});
    assert.equal(engine.next, 'submit');
    assert.equal(engine.sheetRow['Session ID'], sid);
    assert.equal(engine.sheetRow['PIN Code'], '411001');
    assert.equal(engine.sheetRow.Mobile, '9876543210');
    assert.equal(engine.sheetRow.Age, '30');
    assert.equal(engine.sheetRow.Address, values[5]);
    const duplicate = await run('Duplicate Check', {'Session ID': sid});
    assert.equal(duplicate.append, false);
    const marked = await run('Mark Submitted', {});
    assert.equal(marked.reply.completed, true);
    row = {...row, ...marked.update};
    composed = await run('Compose Reply', row);
    assert.equal(composed.needsAudio, true, 'thank-you must be spoken');
    assert.equal(composed.response.completed, true);
    delete context['Mark Submitted'];
    await run('Normalize Request', {body: {...req, action: 'status'}});
    await run('Session Check', row);
    await run('Conversation Engine', {});
    composed = await run('Compose Reply', context['Conversation Engine'].json);
    assert.equal(composed.response.completed, true);
    assert.ok(composed.response.question);
    const noAudio = await run('Build WAV Audio', {error: {message: 'provider unavailable'}});
    assert.equal(noAudio.response.completed, true);
    assert.equal(noAudio.response.success, true, 'TTS failure must not undo committed form');
    assert.equal(noAudio.response.audio_error.code, 'tts_failed');
    row.status = 'stopped';
    row.submission_status = 'pending';
    await run('Session Check', row);
    await run('Conversation Engine', {});
    composed = await run('Compose Reply', context['Conversation Engine'].json);
    assert.equal(composed.response.session_status, 'stopped');
    assert.ok(composed.response.question, 'interrupted stop must also be recoverable');
    count++;
  }
  // An old five-field session cannot bypass new required address fields.
  context = {};
  const legacyRow = {
    session_id: '33333333-3333-4333-8333-333333333333', language: 'mr-IN',
    current_index: 5, status: 'awaiting_confirmation', submission_status: 'pending',
    version: 6, updatedAt: new Date().toISOString(),
    answers_json: JSON.stringify({name: 'आशा पाटील', age: '30', mobile: '9876543210', email: '', city: 'पुणे'}),
  };
  await run('Normalize Request', {body: {action: 'confirm', session_id: legacyRow.session_id,
    request_id: '44444444-4444-4444-8444-444444444444', question_id: '6:5', confirm: true}});
  await run('Session Check', legacyRow);
  const migrated = await run('Conversation Engine', {});
  assert.equal(migrated.next, 'update');
  assert.equal(migrated.update.current_index, 5);
  assert.equal(migrated.update.status, 'active');
  assert.equal(migrated.reply.awaitingConfirmation, false);
  assert.ok(migrated.reply.question.includes('पत्ता'));
  // Required address cannot be skipped, even though email may be skipped.
  await run('Normalize Request', {body: {action: 'answer', session_id: legacyRow.session_id,
    request_id: '55555555-5555-4555-8555-555555555555', question_id: '7:5', transcript: 'skip'}});
  await run('Session Check', {...legacyRow, ...migrated.update});
  await run('Prepare Extraction', {});
  const skipped = await run('Conversation Engine', {candidates: [{content: {parts: [{text: JSON.stringify({intent: 'skip', confidence: 1})}]}}]});
  assert.equal(skipped.next, 'respond');
  assert.equal(skipped.reply.currentQuestion, 5);
  assert.equal(skipped.reply.awaitingConfirmation, false);
  // Parse every exported code node, including disconnected nodes.
  for (const node of Object.values(nodes)) if (node.parameters.jsCode) new AsyncFunction(node.parameters.jsCode);
  console.log(`PASS: ${count} language journeys, invalid answer, stale question, explicit confirmation, Sheets duplicate branch, thank-you recovery, TTS failure and Code-node syntax.`);
})().catch(e => { console.error(e); process.exitCode = 1; });
