from notifications.repositories.notification_repository import NotificationRepository


class NotificationService:

    @staticmethod
    def create(user, title, message):
        return NotificationRepository.create(
            user=user,
            title=title,
            message=message,
        )

    @staticmethod
    def list(user):
        return NotificationRepository.list(user)