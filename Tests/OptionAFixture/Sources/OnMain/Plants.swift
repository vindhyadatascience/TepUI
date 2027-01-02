import SwiftData
import SwiftUI

@Model
final class Plant {
    var name = ""
    var date = Date()
    init() {}
}

struct PlantList: View {
    @Query(sort: \Plant.date, order: .reverse) private var plants: [Plant]
    @Environment(\.modelContext) private var context

    var body: some View {
        List(plants) { Text($0.name) }
    }

    func oldest() throws -> Plant? {
        var wanted = FetchDescriptor<Plant>(sortBy: [SortDescriptor(\.date), SortDescriptor(\.name, order: .reverse)])
        wanted.fetchLimit = 1
        return try context.fetch(wanted).first
    }
}
