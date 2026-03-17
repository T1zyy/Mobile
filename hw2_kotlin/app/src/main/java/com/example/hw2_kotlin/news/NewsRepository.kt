package com.example.hw2_kotlin.news

import android.content.Context
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL

class NewsRepository(context: Context) {
    private val prefs = context.getSharedPreferences("news_cache", Context.MODE_PRIVATE)

    private val apiKey = "D3sSVwxbCs1DlsQgyWZaF88kx4RjE9oA"
    private val endpoint =
        "https://api.nytimes.com/svc/topstories/v2/world.json?api-key=$apiKey"

    fun loadCached(): CachedNews? {
        val cachedAt = prefs.getLong("cached_at", 0L)
        val json = prefs.getString("cached_json", null)
        if (cachedAt == 0L || json == null) return null
        val now = System.currentTimeMillis()
        val ageMinutes = (now - cachedAt) / 60000L
        if (ageMinutes > 10) {
            clearCache()
            return null
        }
        val items = parseItems(json)
        return CachedNews(items, cachedAt)
    }

    fun clearCache() {
        prefs.edit().clear().apply()
    }

    fun fetchRemote(): List<NewsItem> {
        val json = get(endpoint)
        prefs.edit()
            .putString("cached_json", json)
            .putLong("cached_at", System.currentTimeMillis())
            .apply()
        if (!prefs.getBoolean("extra_request_sent", false)) {
            sendExtraRequest()
            prefs.edit().putBoolean("extra_request_sent", true).apply()
        }
        return parseItems(json)
    }

    private fun parseItems(json: String): List<NewsItem> {
        val root = JSONObject(json)
        val results = root.optJSONArray("results") ?: JSONArray()
        val items = mutableListOf<NewsItem>()
        for (i in 0 until results.length()) {
            val obj = results.optJSONObject(i) ?: continue
            val title = obj.optString("title")
            val abstractText = obj.optString("abstract")
            val source = obj.optString("byline")
            val published = obj.optString("published_date")
            val multimedia = obj.optJSONArray("multimedia")
            val imageUrl = multimedia?.optJSONObject(0)?.optString("url")
            items.add(
                NewsItem(
                    title = title,
                    abstractText = abstractText,
                    source = source,
                    publishedAt = published,
                    imageUrl = imageUrl
                )
            )
        }
        return items
    }

    private fun get(urlString: String): String {
        val url = URL(urlString)
        val connection = url.openConnection() as HttpURLConnection
        connection.requestMethod = "GET"
        connection.connectTimeout = 10000
        connection.readTimeout = 10000
        return connection.inputStream.use { input ->
            BufferedReader(InputStreamReader(input)).use { it.readText() }
        }
    }

    private fun sendExtraRequest() {
        val url = URL("https://httpbin.org/post")
        val connection = url.openConnection() as HttpURLConnection
        connection.requestMethod = "POST"
        connection.setRequestProperty("Content-Type", "application/json")
        connection.setRequestProperty("X-Client", "hw2-kotlin")
        connection.doOutput = true
        val payload = """{"ping":"news"}"""
        connection.outputStream.use { it.write(payload.toByteArray()) }
        val code = connection.responseCode
        Log.d("NewsRepository", "Extra request status: $code")
    }
}

data class CachedNews(
    val items: List<NewsItem>,
    val cachedAt: Long
)
