package com.example.hw2_kotlin.news

data class NewsItem(
    val title: String,
    val abstractText: String,
    val source: String,
    val publishedAt: String,
    val imageUrl: String?
)
