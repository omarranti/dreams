import Foundation
import HealthKit

// MARK: - HealthKit Sleep Integration
// Adapted from Therma's multi-source data integration architecture.
// Connects to Apple HealthKit to pull sleep data and correlate with dream patterns.
// User consent is obtained during onboarding with clear opt-in and skip option.

class HealthKitService: ObservableObject {
    let healthStore = HKHealthStore()
    
    @Published var isAuthorized = false
    @Published var lastNightSleep: SleepSummary?
    @Published var weeklyAvgSleep: Double = 0 // hours
    
    // Types we read from HealthKit
    private let readTypes: Set<HKObjectType> = {
        var types = Set<HKObjectType>()
        if let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
            types.insert(sleepType)
        }
        if let hrType = HKObjectType.quantityType(forIdentifier: .heartRate) {
            types.insert(hrType)
        }
        if let hrvType = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN) {
            types.insert(hrvType)
        }
        return types
    }()
    
    // MARK: - Authorization
    
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        
        do {
            try await healthStore.requestAuthorization(toShare: [], read: readTypes)
            await MainActor.run { isAuthorized = true }
            return true
        } catch {
            print("HealthKit auth failed: \(error)")
            return false
        }
    }
    
    // MARK: - Fetch Last Night's Sleep
    
    func fetchLastNightSleep() async {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfYesterday = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: now)!)
        let predicate = HKQuery.predicateForSamples(withStart: startOfYesterday, end: now, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        
        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKCategorySample], Error>) in
                let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, samples, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: samples as? [HKCategorySample] ?? [])
                    }
                }
                healthStore.execute(query)
            }
            
            // Calculate sleep summary
            let sleepSamples = samples.filter { sample in
                // Filter for actual sleep (not "in bed")
                let value = HKCategoryValueSleepAnalysis(rawValue: sample.value)
                return value == .asleepCore || value == .asleepDeep || value == .asleepREM || value == .asleepUnspecified
            }
            
            var totalSleep: TimeInterval = 0
            var remSleep: TimeInterval = 0
            var deepSleep: TimeInterval = 0
            
            for sample in sleepSamples {
                let duration = sample.endDate.timeIntervalSince(sample.startDate)
                totalSleep += duration
                
                let value = HKCategoryValueSleepAnalysis(rawValue: sample.value)
                if value == .asleepREM { remSleep += duration }
                if value == .asleepDeep { deepSleep += duration }
            }
            
            let summary = SleepSummary(
                totalHours: totalSleep / 3600,
                remHours: remSleep / 3600,
                deepHours: deepSleep / 3600,
                bedtime: sleepSamples.last?.startDate,
                wakeTime: sleepSamples.first?.endDate,
                quality: classifySleepQuality(totalHours: totalSleep / 3600, remHours: remSleep / 3600)
            )
            
            await MainActor.run {
                self.lastNightSleep = summary
            }
        } catch {
            print("Sleep fetch failed: \(error)")
        }
    }
    
    // MARK: - Weekly Average
    
    func fetchWeeklyAverage() async {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        let predicate = HKQuery.predicateForSamples(withStart: weekAgo, end: now, options: .strictStartDate)
        
        do {
            let samples = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKCategorySample], Error>) in
                let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: samples as? [HKCategorySample] ?? [])
                    }
                }
                healthStore.execute(query)
            }
            
            let sleepSamples = samples.filter { sample in
                let value = HKCategoryValueSleepAnalysis(rawValue: sample.value)
                return value == .asleepCore || value == .asleepDeep || value == .asleepREM || value == .asleepUnspecified
            }
            
            let totalSleep = sleepSamples.reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
            let avgHours = (totalSleep / 3600) / 7.0
            
            await MainActor.run {
                self.weeklyAvgSleep = avgHours
            }
        } catch {
            print("Weekly sleep fetch failed: \(error)")
        }
    }
    
    // MARK: - Sleep Quality Classification
    
    private func classifySleepQuality(totalHours: Double, remHours: Double) -> SleepQuality {
        if totalHours >= 7 && remHours >= 1.5 { return .excellent }
        if totalHours >= 6 && remHours >= 1.0 { return .good }
        if totalHours >= 5 { return .fair }
        return .poor
    }
}

// MARK: - Sleep Models

struct SleepSummary: Codable {
    let totalHours: Double
    let remHours: Double
    let deepHours: Double
    let bedtime: Date?
    let wakeTime: Date?
    let quality: SleepQuality
    
    var totalFormatted: String {
        let h = Int(totalHours)
        let m = Int((totalHours - Double(h)) * 60)
        return "\(h)h \(m)m"
    }
    
    var remFormatted: String {
        let h = Int(remHours)
        let m = Int((remHours - Double(h)) * 60)
        return "\(h)h \(m)m"
    }
}

enum SleepQuality: String, Codable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    
    var label: String { rawValue }
    
    var emoji: String {
        switch self {
        case .excellent: return "\u{2728}" // ✨
        case .good:      return "\u{1F31F}" // 🌟
        case .fair:      return "\u{1F319}" // 🌙
        case .poor:      return "\u{2601}"  // ☁️
        }
    }
}
