"""Extend the existing personal-details workflow without changing state ownership."""
import json
import re

FIELDS = ['name', 'age', 'mobile', 'email', 'city', 'address', 'district', 'state', 'pincode']
QUESTIONS = {
    'en-IN': ['What is your full name?', 'What is your age?', 'What is your mobile number?', 'What is your email address? You can say skip.', 'Which city or village do you live in?', 'What is your address? Include your house or plot number, street or area, and a nearby landmark if available.', 'Which district do you live in?', 'Which state do you live in?', 'What is your six digit postal PIN code?'],
    'hi-IN': ['आपका पूरा नाम क्या है?', 'आपकी उम्र क्या है?', 'आपका मोबाइल नंबर क्या है?', 'आपका ईमेल पता क्या है? आप इसे छोड़ सकते हैं।', 'आप किस शहर या गाँव में रहते हैं?', 'आपका पता क्या है? मकान या प्लॉट नंबर, गली या क्षेत्र और उपलब्ध हो तो पास का कोई पहचान स्थल बताएं।', 'आप किस जिले में रहते हैं?', 'आप किस राज्य में रहते हैं?', 'आपके क्षेत्र का छह अंकों का पिन कोड क्या है?'],
    'mr-IN': ['तुमचे पूर्ण नाव काय आहे?', 'तुमचे वय किती आहे?', 'तुमचा मोबाईल नंबर काय आहे?', 'तुमचा ईमेल पत्ता काय आहे? तुम्ही हा प्रश्न वगळू शकता.', 'तुम्ही कोणत्या शहरात किंवा गावात राहता?', 'तुमचा पत्ता काय आहे? घर किंवा प्लॉट क्रमांक, रस्ता किंवा परिसर आणि शक्य असल्यास जवळची ओळखण्यासारखी खूण सांगा.', 'तुम्ही कोणत्या जिल्ह्यात राहता?', 'तुम्ही कोणत्या राज्यात राहता?', 'तुमच्या भागाचा सहा अंकी पिन कोड काय आहे?'],
}
LABELS = {
    'en-IN': dict(zip(FIELDS, ['Name', 'Age', 'Mobile', 'Email', 'City / village', 'Address', 'District', 'State', 'PIN code'])),
    'hi-IN': dict(zip(FIELDS, ['नाम', 'उम्र', 'मोबाइल', 'ईमेल', 'शहर / गाँव', 'पता', 'जिला', 'राज्य', 'पिन कोड'])),
    'mr-IN': dict(zip(FIELDS, ['नाव', 'वय', 'मोबाईल', 'ईमेल', 'शहर / गाव', 'पत्ता', 'जिल्हा', 'राज्य', 'पिन कोड'])),
}


def extend(nodes):
    for name in ['Conversation Engine', 'Prepare Extraction']:
        code = nodes[name]['parameters']['jsCode']
        code = code.replace("['name', 'age', 'mobile', 'email', 'city']", json.dumps(FIELDS))
        code = code.replace("['name', 'age', 'mobile', 'email', 'city', 'none']", json.dumps(FIELDS + ['none']))
        nodes[name]['parameters']['jsCode'] = code
    code = nodes['Conversation Engine']['parameters']['jsCode']
    code = re.sub(r'const QUESTIONS = .*?;\nconst LABELS = .*?;\nconst CONF', lambda _: 'const QUESTIONS = ' + json.dumps(QUESTIONS, ensure_ascii=False) + ';\nconst LABELS = ' + json.dumps(LABELS, ensure_ascii=False) + ';\nconst CONF', code, count=1, flags=re.S)
    code = code.replace("const v = String(raw === undefined || raw === null ? '' : raw).trim();", """let v = String(raw === undefined || raw === null ? '' : raw).normalize('NFC').trim();
  if (['age', 'mobile', 'pincode'].includes(f)) v = v.replace(/[०-९]/g, c => String(c.charCodeAt(0) - 0x0966));
  if (f === 'pincode') { v = v.replace(/[ -]/g, ''); return /^[1-9][0-9]{5}$/.test(v) ? {ok: true, value: v} : {ok: false}; }
  if (f === 'address') return v.length >= 10 && v.length <= 500 && /[\\p{L}]/u.test(v) && !/[<>{}]/.test(v) ? {ok: true, value: v} : {ok: false};
  if (['district', 'state'].includes(f)) return v.length >= 2 && v.length <= 80 && /^[\\p{L}\\p{M} .'-]+$/u.test(v) ? {ok: true, value: v} : {ok: false};""")
    code = code.replace("City: a.city, Language:", "City: a.city, Address: a.address, District: a.district, State: a.state, 'PIN Code': a.pincode, Language:")
    code = code.replace('// ---------- STATUS ----------', """// Older unfinished sessions must answer the newly required fields before submission.
const missingIndex = FIELDS.findIndex(f => !(f in s.answers));
if (s.status === 'awaiting_confirmation' && s.submission !== 'submitted' && missingIndex >= 0) {
  const ns = Object.assign({}, s, {idx: missingIndex, status: 'active'});
  return save(s, mk(Object.assign({}, base, {currentQuestion: missingIndex, status: 'active', awaitingConfirmation: false, question: questionFor(ns)})), {current_index: missingIndex, status: 'active'});
}
// ---------- STATUS ----------""")
    nodes['Conversation Engine']['parameters']['jsCode'] = code
    code = nodes['Prepare Extraction']['parameters']['jsCode']
    code = code.replace('Fields: name, age, mobile, email, city.', 'Fields: ' + ', '.join(FIELDS) + '.')
    code = code.replace('name and city as spoken', 'names and location details in their original spoken language and script; retain address numbers and landmarks')
    code = code.replace('Never invent or guess missing information.', 'Understand English, Hindi, Marathi and mixed-language answers. Convert spoken numbers and Devanagari digits to ASCII digits for age, mobile and pincode. Do not translate proper names or addresses. PIN code must contain six digits. Never infer a district, state or PIN from an address. Background speech is not an answer: if the transcript is unrelated to the current field, ambiguous or contains competing answers, ask for clarification. Never invent or guess missing information.')
    nodes['Prepare Extraction']['parameters']['jsCode'] = code
    params = nodes['Sarvam Speech to Text']['parameters']['bodyParameters']['parameters']
    params.extend([{'name': 'model', 'value': 'saaras:v3'}, {'name': 'mode', 'value': 'codemix'}])
    columns = nodes['Append row in sheet']['parameters']['columns']
    for col in ['Address', 'District', 'State', 'PIN Code']:
        columns['value'][col] = '={{ $json.sheetRow[' + json.dumps(col) + '] }}'
        columns['schema'].append({'id': col, 'displayName': col, 'required': False, 'defaultMatch': False, 'display': True, 'type': 'string', 'canBeUsedToMatch': True})
