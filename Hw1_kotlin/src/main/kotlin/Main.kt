import java.util.Locale

data class Author(val authorFullName: String)

data class Book(
    val bookTitle: String,
    val bookAuthor: Author,
    val bookGenre: String,
    val bookPublishYear: Int
) {
    override fun toString(): String {
        return "\"$bookTitle\" — ${bookAuthor.authorFullName}, $bookGenre, $bookPublishYear"
    }
}


class Library {
    private val bookStorageByTitle: MutableMap<String, Book> = linkedMapOf()

    fun addBook(newBook: Book) {
        bookStorageByTitle[newBook.bookTitle] = newBook
        println("Добавлена: $newBook")
    }

    fun removeBookByTitle(bookTitleToRemove: String) {
        val removed = bookStorageByTitle.remove(bookTitleToRemove)
        if (removed != null) {
            println("Книга \"$bookTitleToRemove\" удалена.")
        } else {
            println("Книга \"$bookTitleToRemove\" не найдена.")
        }
    }

    fun listAllBooks() {
        if (bookStorageByTitle.isEmpty()) {
            println("Библиотека пуста.")
            return
        }
        for ((_, storedBook) in bookStorageByTitle) {
            println(storedBook)
        }
    }
}


private fun readNonEmptyLine(promptMessage: String): String {
    while (true) {
        print(promptMessage)
        val userInputLine = readLine()?.trim() ?: ""
        if (userInputLine.isNotEmpty()) return userInputLine
        println("Пустой ввод. Попробуйте ещё раз.")
    }
}


fun main() {
    Locale.setDefault(Locale("ru", "RU"))
    val applicationLibrary = Library()

    println(
        """
        Команды:
          ADD title;author;genre;year
          REMOVE title
          LIST
          EXIT
        """.trimIndent()
    )

    while (true) {
        val userCommandRaw = readNonEmptyLine("> ")

        val normalizedCommand = userCommandRaw.trim()

        when {
            normalizedCommand.equals("EXIT", ignoreCase = true) -> {
                println("Выход.")
                break
            }

            normalizedCommand.equals("LIST", ignoreCase = true) -> {
                applicationLibrary.listAllBooks()
            }

            normalizedCommand.startsWith("ADD ", ignoreCase = true) -> {
                val firstSpaceIndex = normalizedCommand.indexOf(' ')
                val addPayload = if (firstSpaceIndex >= 0)
                    normalizedCommand.substring(firstSpaceIndex + 1).trim()
                else
                    ""

                val addParts = addPayload.split(';', limit = 4).map { it.trim() }
                if (addParts.size == 4) {
                    val parsedTitle = addParts[0]
                    val parsedAuthorName = addParts[1]
                    val parsedGenre = addParts[2]
                    val parsedYearInt = addParts[3].toIntOrNull()

                    if (parsedTitle.isEmpty() || parsedAuthorName.isEmpty() || parsedGenre.isEmpty() || parsedYearInt == null) {
                        println("Формат: ADD title;author;genre;year (год — число).")
                    } else {
                        val constructedBook = Book(
                            bookTitle = parsedTitle,
                            bookAuthor = Author(parsedAuthorName),
                            bookGenre = parsedGenre,
                            bookPublishYear = parsedYearInt
                        )
                        applicationLibrary.addBook(constructedBook)
                    }
                } else {
                    println("Формат: ADD title;author;genre;year")
                }
            }

            normalizedCommand.startsWith("REMOVE ", ignoreCase = true) -> {
                val firstSpaceIndex = normalizedCommand.indexOf(' ')
                val removeTitle = if (firstSpaceIndex >= 0)
                    normalizedCommand.substring(firstSpaceIndex + 1).trim()
                else
                    ""

                if (removeTitle.isEmpty()) {
                    println("Укажите название: REMOVE title")
                } else {
                    applicationLibrary.removeBookByTitle(removeTitle)
                }
            }

            else -> {
                println("Неизвестная команда.")
            }
        }
    }
}