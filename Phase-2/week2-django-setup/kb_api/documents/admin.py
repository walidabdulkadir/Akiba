from django.contrib import admin
from .models import Category, Tag, Document


# Register Category model
@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("id", "name", "created_at")
    search_fields = ("name",)
    ordering = ("name",)


# Register Tag model
@admin.register(Tag)
class TagAdmin(admin.ModelAdmin):
    list_display = ("id", "name")
    search_fields = ("name",)
    ordering = ("name",)


# Register Document model
@admin.register(Document)
class DocumentAdmin(admin.ModelAdmin):

    # Columns displayed in the documents table
    list_display = (
        "id",
        "title",
        "author",
        "category",
        "is_published",
        "views",
        "created_at",
    )

    # Filters displayed on the right side
    list_filter = (
        "is_published",
        "category",
        "author",
        "created_at",
    )

    # Fields used by the search bar
    search_fields = (
        "title",
        "slug",
        "body",
        "author__username",
        "category__name",
        "tags__name",
    )

    # Display newest documents first
    ordering = ("-created_at",)

    # Improve database query efficiency
    list_select_related = ("author", "category")

    # Number of documents displayed per page
    list_per_page = 25

    # Allow editing publication status directly
    list_editable = ("is_published",)
