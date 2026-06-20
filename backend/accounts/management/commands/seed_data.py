from django.core.management.base import BaseCommand
from django.contrib.auth import get_user_model
from courses.models import Course, Module, Lesson
from creator.models import VideoUploadJob
from analytics.models import UserLessonAnalytics, WatchEvent
from datetime import timedelta
from django.utils import timezone
import random

User = get_user_model()


class Command(BaseCommand):
    help = "Seed demo data for SkillTok platform"

    def handle(self, *args, **options):
        self.stdout.write("Seeding data...")

        instructor, _ = User.objects.get_or_create(
            email="instructor@skilltok.io",
            defaults={
                "username": "professor_ai",
                "is_instructor": True,
            },
        )
        instructor.set_password("password123")
        instructor.save()

        student, _ = User.objects.get_or_create(
            email="student@skilltok.io",
            defaults={
                "username": "learner_1",
                "is_instructor": False,
            },
        )
        student.set_password("password123")
        student.save()

        courses_data = [
            {
                "title": "Python 101",
                "description": "Master Python from scratch with short, bite-sized lessons.",
                "category": "Programming",
                "modules": [
                    {
                        "title": "Python Basics",
                        "lessons": [
                            ("Variables & Data Types", 120,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("Control Flow", 90,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("Functions", 150,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                        ],
                    },
                    {
                        "title": "Data Structures",
                        "lessons": [
                            ("Lists & Tuples", 100,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("Dictionaries & Sets", 130,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                        ],
                    },
                ],
            },
            {
                "title": "Django REST Framework",
                "description": "Build powerful APIs with Django REST Framework.",
                "category": "Web Development",
                "modules": [
                    {
                        "title": "Getting Started",
                        "lessons": [
                            ("DRF Overview", 180,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("Serializers", 150,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                        ],
                    },
                    {
                        "title": "Views & Routing",
                        "lessons": [
                            ("ViewSets & Routers", 200,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("Permissions & Auth", 160,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                        ],
                    },
                ],
            },
            {
                "title": "Flutter Mobile Dev",
                "description": "Cross-platform mobile apps with Flutter.",
                "category": "Mobile Development",
                "modules": [
                    {
                        "title": "Flutter Fundamentals",
                        "lessons": [
                            ("Widgets & Layouts", 140,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                            ("State Management", 170,
                             "https://res.cloudinary.com/demo/video/upload/sample.mp4"),
                        ],
                    },
                ],
            },
        ]

        all_lessons = []
        for cdata in courses_data:
            course, _ = Course.objects.get_or_create(
                title=cdata["title"],
                defaults={
                    "description": cdata["description"],
                    "category": cdata["category"],
                    "instructor": instructor,
                    "is_published": True,
                    "thumbnail": "https://res.cloudinary.com/demo/image/upload/sample.jpg",
                },
            )
            for m_idx, mdata in enumerate(cdata["modules"]):
                module, _ = Module.objects.get_or_create(
                    course=course,
                    title=mdata["title"],
                    defaults={"order": m_idx, "description": f"{mdata['title']} module"},
                )
                for l_idx, (title, duration, video_url) in enumerate(
                    mdata["lessons"]
                ):
                    lesson, created = Lesson.objects.get_or_create(
                        module=module,
                        title=title,
                        defaults={
                            "video_url": video_url,
                            "duration": float(duration),
                            "order_index": l_idx,
                            "description": f"Learn about {title}",
                            "ai_tags": [cdata["category"].lower(), "educational"],
                            "view_count": random.randint(50, 500),
                        },
                    )
                    if created:
                        all_lessons.append(lesson)
                        self.stdout.write(f"  Created lesson: {title}")

        upload_job = VideoUploadJob.objects.create(
            instructor=instructor,
            course=Course.objects.first(),
            module=Module.objects.first(),
            original_video_url="https://res.cloudinary.com/demo/video/upload/sample.mp4",
            original_video_duration=600.0,
            split_strategy="time-based",
            status="done",
        )

        now = timezone.now()
        for lesson in all_lessons[:5]:
            watch_time = random.uniform(20, lesson.duration)
            UserLessonAnalytics.objects.get_or_create(
                user=student,
                lesson=lesson,
                defaults={
                    "watch_time_seconds": watch_time,
                    "completion_rate": watch_time / lesson.duration if lesson.duration > 0 else 0,
                    "rewatch_count": random.randint(0, 3),
                    "skip_count": random.randint(0, 2),
                    "is_completed": random.choice([True, False]),
                },
            )

        student.total_watch_time = UserLessonAnalytics.objects.filter(
            user=student
        ).aggregate(total=models.Sum("watch_time_seconds"))["total"] or 0
        student.save()

        self.stdout.write(self.style.SUCCESS(
            f"\nDone! Created:\n"
            f"  {len(courses_data)} courses\n"
            f"  {len(all_lessons)} lessons\n"
            f"  1 upload job\n"
            f"  Analytics for student\n\n"
            f"Logins:\n"
            f"  Instructor: instructor@skilltok.io / password123\n"
            f"  Student:    student@skilltok.io / password123"
        ))


from django.db import models
