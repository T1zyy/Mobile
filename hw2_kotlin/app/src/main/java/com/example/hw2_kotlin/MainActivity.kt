package com.example.hw2_kotlin

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.List
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import com.example.hw2_kotlin.news.NewsScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                TasksApp()
            }
        }
    }
}

enum class Priority(val level: Int) {
    LOW(1), MEDIUM(2), HIGH(3)
}

data class Task(
    val id: Long,
    val title: String,
    val description: String,
    val priority: Priority,
    val isFlagged: Boolean,
    val dueAtMillis: Long?,
    val isDone: Boolean
)

sealed class Screen {
    object List : Screen()
    object Create : Screen()
}

enum class Tab(val title: String, val icon: ImageVector) {
    News("Новости", Icons.Default.Home),
    Tasks("Задачи", Icons.Default.List),
    Records("Записи", Icons.Default.Edit)
}

@Composable
fun TasksApp() {
    var currentTab by remember { mutableStateOf(Tab.News) }
    var currentScreen by remember { mutableStateOf<Screen>(Screen.List) }
    val tasks = remember { mutableStateListOf<Task>() }

    val showBottomBar = currentTab != Tab.Tasks || currentScreen is Screen.List

    Scaffold(
        bottomBar = {
            if (showBottomBar) {
                NavigationBar {
                    Tab.entries.forEach { tab ->
                        NavigationBarItem(
                            selected = currentTab == tab,
                            onClick = {
                                currentTab = tab
                                if (tab != Tab.Tasks) currentScreen = Screen.List
                            },
                            icon = { Icon(tab.icon, contentDescription = tab.title) },
                            label = { Text(tab.title) }
                        )
                    }
                }
            }
        }
    ) { innerPadding ->
        when (currentTab) {
            Tab.News -> NewsScreen(innerPadding)
            Tab.Records -> RecordsScreen(innerPadding)
            Tab.Tasks -> {
                when (currentScreen) {
                    is Screen.List -> TaskListScreen(
                        tasks = tasks,
                        onAddClick = { currentScreen = Screen.Create },
                        onToggleDone = { id ->
                            val index = tasks.indexOfFirst { it.id == id }
                            if (index >= 0) {
                                val current = tasks[index]
                                tasks[index] = current.copy(isDone = !current.isDone)
                            }
                        }
                    )

                    is Screen.Create -> CreateTaskScreen(
                        onSave = { task ->
                            tasks.add(task)
                            currentScreen = Screen.List
                        },
                        onCancel = { currentScreen = Screen.List }
                    )
                }
            }
        }
    }
}

@Composable
fun RecordsScreen(innerPadding: PaddingValues) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .padding(innerPadding),
        contentAlignment = Alignment.Center
    ) {
        Text("Записи")
    }
}
