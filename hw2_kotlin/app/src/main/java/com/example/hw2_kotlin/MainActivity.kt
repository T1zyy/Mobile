package com.example.hw2_kotlin

import TaskListScreen
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.*
import androidx.compose.runtime.*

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
    val title: String,
    val description: String,
    val priority: Priority,
    val isFlagged: Boolean
)

sealed class Screen {
    object List : Screen()
    object Create : Screen()
}

@Composable
fun TasksApp() {
    var currentScreen by remember { mutableStateOf<Screen>(Screen.List) }
    val tasks = remember { mutableStateListOf<Task>() }

    when (currentScreen) {
        is Screen.List -> TaskListScreen(
            tasks = tasks,
            onAddClick = { currentScreen = Screen.Create }
        )

        is Screen.Create -> CreateTaskScreen(
            onSave = { task ->
                tasks.add(task)
                tasks.sortByDescending { it.priority.level }
                currentScreen = Screen.List
            },
            onCancel = { currentScreen = Screen.List }
        )
    }
}