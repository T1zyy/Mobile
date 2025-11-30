import Foundation

struct Author: CustomStringConvertible {
    let authorFullName: String
    var description: String { authorFullName }
}

struct Book: CustomStringConvertible {
    let bookTitle: String
    let bookAuthor: Author
    let bookGenre: String
    let bookPublishYear: Int

    var description: String {
        "\"\(bookTitle)\" — \(bookAuthor.authorFullName), \(bookGenre), \(bookPublishYear)"
    }
}

final class Library {
    private var bookStorageByTitle: [String: Book] = [:]

    func addBook(_ newBook: Book) {
        bookStorageByTitle[newBook.bookTitle] = newBook
        print("Добавлена: \(newBook)")
    }

    func removeBook(byTitle bookTitleToRemove: String) {
        if bookStorageByTitle.removeValue(forKey: bookTitleToRemove) != nil {
            print("Книга \"\(bookTitleToRemove)\" удалена.")
        } else {
            print("Книга \"\(bookTitleToRemove)\" не найдена.")
        }
    }

    func listAllBooks() {
        if bookStorageByTitle.isEmpty {
            print("Библиотека пуста.")
            return
        }
        for (_, storedBook) in bookStorageByTitle {
            print(storedBook)
        }
    }
}

func readNonEmptyLine(promptMessage: String = "> ") -> String {
    while true {
        print(promptMessage, terminator: "")
        if let line = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines),
           !line.isEmpty {
            return line
        }
        print("Пустой ввод. Попробуйте ещё раз.")
    }
}

func payloadAfterFirstSpace(_ raw: String) -> String {
    if let spaceIndex = raw.firstIndex(of: " ") {
        return String(raw[raw.index(after: spaceIndex)...]).trimmingCharacters(in: .whitespaces)
    }
    return ""
}

func main() {
    let applicationLibrary = Library()
    print("""
    Консольное приложение «Библиотека».
    Команды:
      ADD title;author;genre;year
      REMOVE title
      LIST
      EXIT
    """)

    while true {
        let userCommandRaw = readNonEmptyLine()
        let normalizedUpper = userCommandRaw.uppercased()

        switch true {
        case normalizedUpper == "EXIT":
            print("Выход.")
            return

        case normalizedUpper == "LIST":
            applicationLibrary.listAllBooks()

        case normalizedUpper.hasPrefix("ADD "):
            let addPayload = payloadAfterFirstSpace(userCommandRaw)
            let parts = addPayload.split(separator: ";", maxSplits: 3, omittingEmptySubsequences: false)
                .map { String($0).trimmingCharacters(in: .whitespaces) }

            if parts.count == 4, let year = Int(parts[3]) {
                let constructedBook = Book(
                    bookTitle: parts[0],
                    bookAuthor: Author(authorFullName: parts[1]),
                    bookGenre: parts[2],
                    bookPublishYear: year
                )
                applicationLibrary.addBook(constructedBook)
            } else {
                print("Формат: ADD title;author;genre;year (год — число)")
            }

        case normalizedUpper.hasPrefix("REMOVE "):
            let removeTitle = payloadAfterFirstSpace(userCommandRaw)
            if removeTitle.isEmpty {
                print("Укажите название: REMOVE title")
            } else {
                applicationLibrary.removeBook(byTitle: removeTitle)
            }

        default:
            print("Неизвестная команда.")
        }
    }
}

main()
