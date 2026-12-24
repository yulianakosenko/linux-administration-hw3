from django.test import TestCase


class HomeEndpointTests(TestCase):
    def test_home_endpoint(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["service"], "django-app")
