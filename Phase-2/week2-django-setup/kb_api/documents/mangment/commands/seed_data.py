
import random

from django.core.management.base import BaseCommand
from django.contrib.auth import get_user_model
from django.db import transaction
from django.utils.text import slugify

from documents.models import Category, Tag, Document


User = get_user_model()


class Command(BaseCommand):

    help = "Generate sample data for the Knowledge Base"

    @transaction.atomic
    def handle(self, *args, **kwargs):

        self.stdout.write("Starting database seeding...")

        # 1. Create categories
        category_names = [
            "Programming",
            "Database",
            "Networking",
            "Cybersecurity",
            "Web Development",
        ]

        categories = []

        for name in category_names:
            category, created = Category.objects.get_or_create(
                name=name,
                defaults={
                    "description": f"Articles about {name}"
                }
            )

            categories.append(category)

        self.stdout.write("5 categories created or verified.")

        # 2. Create tags
        tag_names = [
            "Python",
            "Django",
            "JavaScript",
            "SQL",
            "PostgreSQL",
            "HTML",
            "CSS",
            "Security",
            "Linux",
            "API",
        ]

        tags = []

        for name in tag_names:
            tag, created = Tag.objects.get_or_create(
                name=name
            )

            tags.append(tag)

        self.stdout.write("10 tags created or verified.")

        # 3. Get or create authors
        authors = list(User.objects.all()[:5])

        # Create demo authors if fewer than 5 exist
        if len(authors) < 5:

            for number in range(1, 6):

                if len(authors) >= 5:
                    break

                username = f"demo_author_{number}"

                user, created = User.objects.get_or_create(
                    username=username,
                    defaults={
                        "email": f"author{number}@example.com"
                    }
                )

                if created:
                    user.set_password("DemoPassword123!")
                    user.save()

                if user not in authors:
                    authors.append(user)

        if not authors:
            raise ValueError("No authors available.")

        self.stdout.write(
            f"{len(authors)} authors selected."
        )

        # 4. Generate 1000 documents
        documents = []

        for number in range(1, 1001):

            title = f"Sample Knowledge Base Document {number}"

            document, created = Document.objects.get_or_create(
                slug=f"sample-document-{number}",
                defaults={
                    "title": title,
                    "body": (
                        f"This is sample document number {number}. "
                        "It contains educational information "
                        "for the Knowledge Base project."
                    ),
                    "author": random.choice(authors),
                    "category": random.choice(categories),
                    "is_published": random.choice([True, False]),
                    "views": random.randint(0, 1000),
                }
            )

            documents.append(document)

        # 5. Assign different tags to documents
        for document in documents:

            selected_tags = random.sample(
                tags,
                random.randint(1, 4)
            )

            document.tags.set(selected_tags)

        self.stdout.write(
            self.style.SUCCESS(
                "Successfully generated 1000 documents!"
            )
        )

        # 6. Display database totals
        self.stdout.write(
            f"Categories: {Category.objects.count()}"
        )

        self.stdout.write(
            f"Tags: {Tag.objects.count()}"
        )

        self.stdout.write(
            f"Documents: {Document.objects.count()}"
        )

        self.stdout.write(
            f"Authors: {Document.objects.values('author').distinct().count()}"
        )
