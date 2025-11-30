from django.db import models
from django.core.validators import MinValueValidator, MaxValueValidator

class Film(models.Model):
    name = models.CharField(max_length=200)
    genre = models.CharField(max_length=100)
    rating = models.FloatField(
        validators=[MinValueValidator(0), MaxValueValidator(10)]
    )
    description = models.TextField(blank=True)

    def __str__(self):
        return self.name
