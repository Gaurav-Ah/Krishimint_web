from rest_framework import serializers


class VoiceInput(serializers.Serializer):
    action = serializers.ChoiceField(choices=['start', 'answer', 'status', 'confirm'])
    session_id = serializers.UUIDField()
    request_id = serializers.UUIDField()
    language = serializers.ChoiceField(choices=['en-IN', 'hi-IN', 'mr-IN'], default='en-IN')
    question_id = serializers.RegexField(r'^\d+:\d+$', required=False)
    audio = serializers.FileField(required=False, allow_empty_file=False)
    transcript = serializers.CharField(required=False, max_length=4000)
    confirm = serializers.BooleanField(required=False, default=None, allow_null=True)
    field = serializers.ChoiceField(choices=['name', 'age', 'mobile', 'email', 'city', 'address', 'district', 'state', 'pincode'], required=False)

    def validate(self, data):
        action = data['action']
        if action in ('answer', 'confirm') and 'question_id' not in data:
            raise serializers.ValidationError('question_id is required.')
        if action == 'answer' and not (data.get('audio') or data.get('transcript')):
            raise serializers.ValidationError('An audio file or transcript is required.')
        if data.get('audio') and data.get('transcript'):
            raise serializers.ValidationError('Send audio or transcript, not both.')
        if action == 'confirm' and data.get('confirm') is None:
            raise serializers.ValidationError('Explicit confirmation is required.')
        if action != 'answer' and (data.get('audio') or data.get('transcript')):
            raise serializers.ValidationError('Only answers can contain audio or transcripts.')
        return data
