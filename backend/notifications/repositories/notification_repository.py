from notifications.models import Notification


class NotificationRepository:

    @staticmethod
    def create(**kwargs):
        return Notification.objects.create(**kwargs)

    @staticmethod
    def list(user):
        return Notification.objects.filter(user=user)