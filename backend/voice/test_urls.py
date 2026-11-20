from django.urls import path
from .views import VoiceFormView
urlpatterns = [path('api/v1/voice-form/', VoiceFormView.as_view())]
