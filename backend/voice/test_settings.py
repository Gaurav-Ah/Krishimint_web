"""Isolated local tests: never connect to the application's MySQL database."""
SECRET_KEY = 'local-voice-tests-only-not-for-deployment'
INSTALLED_APPS = ['django.contrib.auth', 'django.contrib.contenttypes', 'django.contrib.sessions', 'accounts', 'voice']
DATABASES = {'default': {'ENGINE': 'django.db.backends.sqlite3', 'NAME': ':memory:'}}
AUTH_USER_MODEL = 'accounts.User'
ROOT_URLCONF = 'voice.test_urls'
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'
USE_TZ = True
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': ['rest_framework_simplejwt.authentication.JWTAuthentication'],
}
VOICE_N8N_URL = 'https://workflow.example.test/webhook/voice'
VOICE_N8N_TOKEN = 'local-test-token'
PASSWORD_HASHERS = ['django.contrib.auth.hashers.MD5PasswordHasher']
