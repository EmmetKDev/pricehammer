import Foundation

struct Benchmark: Codable, Identifiable {
    let id: UUID
    var name: String
    var description: String?
}

struct BenchmarkLog: Codable, Identifiable {
    let id: UUID
    let user_id: UUID
    let benchmark_id: UUID
    var score: String
    let created_at: Date
    var profile: UserProfile?
    var benchmark: Benchmark?
}

struct BenchmarkLogInsert: Encodable {
    let user_id: UUID
    let benchmark_id: UUID
    let score: String
}

struct GymRecord: Identifiable {
    let id: UUID
    let benchmark: Benchmark
    let holderName: String
    let score: String
    let date: Date
}
