from dashboard.repositories.dashboard_repository import DashboardRepository


class DashboardService:

    @staticmethod
    def get_dashboard(user):
        return {
            "stats": {
                "active_jobs": DashboardRepository.active_jobs(user),
                "completed_jobs": DashboardRepository.completed_jobs(user),
                "workers": DashboardRepository.total_workers(),
            },
            "recent_jobs": DashboardRepository.recent_jobs(user),
            "nearby_labour": DashboardRepository.nearby_labour(),
        }