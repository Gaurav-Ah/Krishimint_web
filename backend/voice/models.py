import uuid
from django.conf import settings
from django.db import models


class VoiceAccess(models.Model):
    """Access control only. Conversation state belongs to n8n."""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    blocked_until = models.DateTimeField(null=True)
    created_at = models.DateTimeField(auto_now_add=True)


class VoiceReceipt(models.Model):
    session = models.ForeignKey(VoiceAccess, on_delete=models.CASCADE)
    request_id = models.UUIDField()
    fingerprint = models.CharField(max_length=64)
    response = models.JSONField(default=dict)
    http_status = models.PositiveIntegerField(default=202)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(
            fields=['session', 'request_id'], name='unique_voice_request')]
