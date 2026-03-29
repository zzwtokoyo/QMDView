import SwiftUI

@MainActor
class HistoryManager: ObservableObject {
    static let shared = HistoryManager()
    
    private let historyKey = "fileHistory"
    private let maxHistoryCount = 50
    
    @Published var historyItems: [HistoryItem] = []
    
    struct HistoryItem: Identifiable, Codable, Equatable {
        let id: UUID
        let fileURL: URL
        let fileName: String
        let openDate: Date
        
        var isFileExists: Bool {
            FileManager.default.fileExists(atPath: fileURL.path)
        }
        
        var formattedDate: String {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .short
            return formatter.localizedString(for: openDate, relativeTo: Date())
        }
    }
    
    private init() {
        loadHistory()
    }
    
    func addFile(_ url: URL) {
        let fileName = url.lastPathComponent
        let newItem = HistoryItem(
            id: UUID(),
            fileURL: url,
            fileName: fileName,
            openDate: Date()
        )
        
        // Remove existing entry for same file if exists
        historyItems.removeAll { $0.fileURL == url }
        
        // Add new item at the beginning
        historyItems.insert(newItem, at: 0)
        
        // Keep only max history count
        if historyItems.count > maxHistoryCount {
            historyItems = Array(historyItems.prefix(maxHistoryCount))
        }
        
        saveHistory()
    }
    
    func removeItem(_ item: HistoryItem) {
        historyItems.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func removeItem(at indexSet: IndexSet) {
        historyItems.remove(atOffsets: indexSet)
        saveHistory()
    }
    
    func clearHistory() {
        historyItems.removeAll()
        saveHistory()
    }
    
    func clearNonExistentFiles() {
        historyItems = historyItems.filter { $0.isFileExists }
        saveHistory()
    }
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(historyItems) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
    }
    
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let decoded = try? JSONDecoder().decode([HistoryItem].self, from: data) else {
            return
        }
        historyItems = decoded
    }
}
