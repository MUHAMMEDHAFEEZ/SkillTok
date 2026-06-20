from rest_framework import generics, permissions
from .serializers import WatchEventSerializer


class TrackWatchView(generics.CreateAPIView):
    serializer_class = WatchEventSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        serializer.save()
