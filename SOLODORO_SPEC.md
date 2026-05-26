# SOLODORO — Build Specification

> iOS native adaptive Pomodoro app. "Bir Pomodoro değil, **senin** Pomodoro'n."
> Klasik 25/5 değil, kullanıcının çalışma desenini öğrenip seans süresini optimize eden Pomodoro.
> Bu doküman Claude Code için bir build spec'idir. Adım adım, sıralı şekilde uygulanır.

---

## 0. NASIL OKUNUR

- **Build Order** bölümünden başla. Her fazı sırayla tamamla.
- Bir fazı bitirmeden bir sonrakine geçme.
- Her fazın sonunda kullanıcıya rapor ver, kullanıcı onaylayana kadar devam etme.
- Kod örnekleri **referans**'tır, davranışın doğruluğuna odaklan.
- Tüm UI metinleri **String Catalog** üzerinden, hardcoded string yok.
- **Adaptive Engine** (Section 6) bu app'in kalbidir — algoritma kısmı eksiksiz uygulanmalı.

---

## 1. PROJE GENEL TANIMI

### 1.1 Ürün
Klasik Pomodoro tekniği herkese 25 dakika çalış / 5 dakika dinlen önerir. Solodoro bunu kişiselleştirir: kullanıcının saat, gün, oturum sayısı, son uyku gibi context'ine göre **bandit algoritması** ile en uygun süreyi öğrenir. Zaman geçtikçe önerileri kullanıcıya özgüleşir.

### 1.2 Hedef Kitle
Öğrenciler, knowledge worker'lar, freelancer'lar, ADHD'li bireyler. Standart Pomodoro app'lerinin "tek beden herkese uyar" yaklaşımından memnun olmayanlar.

### 1.3 Tek Cümle Pitch
"Bir Pomodoro değil, senin Pomodoro'n."

### 1.4 Anahtar Felsefe
- Kişisel. Algoritma her kullanıcı için ayrı çalışır.
- Şeffaf. Kullanıcı "neden bu süre önerildi" görebilmeli.
- Sakin. Forest gibi oyun değil, sakin bir profesyonel araç.
- Pasif veri toplamayı zorlayıcı kılmaz. Feedback ister, dayatmaz.

---

## 2. BRAND & DESIGN SYSTEM

### 2.1 İsim ve Bundle
- **App adı:** Solodoro
- **Bundle ID:** `com.[geliştirici].solodoro`
- **Display name:** "Solodoro"
- **Subtitle (App Store):** "Sana göre Pomodoro" / "Your personal Pomodoro" / lokalize karşılıkları

### 2.2 Renk Sistemi

Renkler **Asset Catalog**'da tanımlanır (Light + Dark variant'larıyla).

| Token | Light | Dark | Kullanım |
|---|---|---|---|
| `BackgroundPrimary` | `#FAFAF7` (yumuşak beyaz, krem değil) | `#161618` | Ana arka plan |
| `BackgroundSecondary` | `#F1F0EB` | `#222225` | Kart, sheet zemini |
| `Accent` | `#5A7251` (moss green, focus, doğa) | `#7E9774` | Buton, timer ring, vurgu |
| `AccentSecondary` | `#A8C09E` | `#5A7251` | Light variant, ikincil vurgu |
| `TextPrimary` | `#1C1F1A` | `#EAEAE5` | Başlık, body |
| `TextSecondary` | `#5B5F58` | `#9DA09A` | Tarih, açıklama |
| `TextTertiary` | `#8E9189` | `#6A6D67` | Placeholder, disabled |
| `Divider` | `#E0DFD8` | `#2C2C30` | İnce çizgiler |
| `Warning` | `#B8895F` (toprak, kırmızı değil) | `#D2A582` | Yarıda kesilen oturum |

**Renk kuralları:**
- Saf beyaz `#FFFFFF` veya saf siyah `#000000` kullanma.
- Accent rengi ekranda en fazla **bir** noktada vurgulu (timer ring veya CTA).
- Warning sadece "yarıda kesildi" durumu için.

### 2.3 Tipografi

SF Pro (system) + **SF Mono** (sadece timer sayacı için).

| Style | Size | Weight | Kullanım |
|---|---|---|---|
| `TimerDigits` | 72pt | Light | SF Mono | Çalışan timer sayacı |
| `LargeTitle` | 34pt | Regular | Ana ekran başlığı |
| `Title` | 28pt | Medium | "Hazır mısın?", "Tamamlandı" |
| `Headline` | 20pt | Medium | Liste itemı başlığı |
| `Body` | 17pt | Regular | Ana metin |
| `Callout` | 16pt | Regular | İnsight kartları |
| `Subhead` | 15pt | Regular | Meta bilgi |
| `Caption` | 13pt | Regular | Footer, küçük not |

**Tipografi kuralları:**
- Timer sayacı **SF Mono** çünkü ondalık sayılarda layout shift olmasın.
- Bold sadece **rakam** içeren yerlerde (toplam focus dakikası).
- Dynamic Type uyumlu olmalı.

### 2.4 Spacing Sistemi

```swift
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}
```

Horizontal padding standart `Spacing.lg` (24pt).

### 2.5 Bileşen Stili

- **Köşe yuvarlama:** kartlar 16pt, butonlar 14pt, sheet 24pt (üst), timer ring outer corner 0 (tam daire).
- **Gölge:** YOK.
- **İkonlar:** sadece **SF Symbols**, stroke `.medium`, default 17pt.
- **Animasyon:** `.easeInOut(duration: 0.3)` standart. Timer için lineer (saniye saniye sayım için).
- **Haptics:** seans başlangıcı `.light`, bitiş `.success`, yarıda kesince `.warning`.

### 2.6 Mikro Yazım (Voice & Tone)

**Doğru ✅**
- "Hazır mısın?"
- "30 dakika öneriyorum — sabahları daha iyi odaklanıyorsun."
- "Seans tamamlandı."
- "Bugün 2 saat 15 dakika odaklandın."

**Yanlış ❌**
- "Hadi başlayalım! 🚀"
- "İnanılmaz! 5 seans tamamladın!"
- "Streak: 12 🔥"
- "AI seni analiz ediyor..."

Kural: emoji yok, ünlem yok (cümle sonunda), "AI" kelimesini UI'da kullanma (kullanıcı sezsin, bağırma).

---

## 3. TECH STACK

| Katman | Teknoloji |
|---|---|
| Dil | Swift 5.10+ |
| UI Framework | SwiftUI (iOS 17+) |
| State | `@Observable` |
| Persistence | SwiftData |
| Cloud Sync | CloudKit — opsiyonel premium feature |
| Notifications | UserNotifications |
| Live Activity | ActivityKit (Dynamic Island + Lock Screen) |
| IAP | StoreKit 2 |
| Widgets | WidgetKit |
| HealthKit | v1'de YOK, v1.1'de eklenecek |
| Min iOS | 17.0 |
| Targets | iPhone, iPad |

**Üçüncü parti kütüphane:** sıfır. Tüm framework'ler Apple native.

---

## 4. PROJECT STRUCTURE

```
Solodoro/
├── App/
│   ├── SolodoroApp.swift
│   ├── AppDelegate.swift
│   └── RootView.swift
├── Models/
│   ├── FocusSession.swift           // SwiftData model
│   ├── FocusContext.swift           // Context vector
│   ├── SessionOutcome.swift         // Reward components
│   └── EnergyLevel.swift            // Enum 1-5
├── Engine/                          // KALP — Adaptive algoritması
│   ├── AdaptiveEngine.swift         // Main coordinator
│   ├── ThompsonSampler.swift        // Beta distribution sampling
│   ├── UCBSampler.swift             // Upper Confidence Bound
│   ├── RewardCalculator.swift       // Reward fonksiyonu
│   ├── ContextBuilder.swift         // Context vector inşası
│   └── RandomSampling.swift         // Gamma/Beta/Normal samplers
├── Services/
│   ├── TimerService.swift           // Timer state, background continuation
│   ├── NotificationService.swift
│   ├── LiveActivityService.swift    // Dynamic Island
│   ├── StoreService.swift
│   ├── ICloudService.swift
│   └── HapticsService.swift
├── Views/
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── TimerRingView.swift
│   │   ├── RecommendationCard.swift
│   │   └── QuickStartButton.swift
│   ├── Active/
│   │   ├── ActiveSessionView.swift
│   │   ├── TimerDigits.swift
│   │   ├── PauseResumeButton.swift
│   │   └── EndSessionSheet.swift
│   ├── Complete/
│   │   ├── SessionCompleteView.swift
│   │   ├── EnergyFeedback.swift     // 4 emoji feedback
│   │   └── BreakSuggestion.swift
│   ├── Insights/
│   │   ├── InsightsView.swift
│   │   ├── InsightCard.swift
│   │   ├── HourlyChart.swift
│   │   └── HistoryList.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   ├── AlgorithmExplanationView.swift   // "Nasıl çalışıyor?"
│   │   └── AboutView.swift
│   ├── Onboarding/
│   │   ├── OnboardingView.swift
│   │   ├── OnboardingPage1.swift
│   │   ├── OnboardingPage2.swift
│   │   └── OnboardingPage3.swift
│   ├── Paywall/
│   │   ├── PaywallView.swift
│   │   └── PaywallFeatureRow.swift
│   └── Components/
│       ├── SolodoroButton.swift
│       ├── SolodoroCard.swift
│       └── EmojiPicker.swift
├── LiveActivity/
│   ├── SolodoroLiveActivity.swift
│   └── SolodoroAttributes.swift
├── Widget/
│   ├── SolodoroWidget.swift
│   └── SolodoroWidgetBundle.swift
├── Extensions/
│   ├── Date+Solodoro.swift
│   ├── TimeInterval+Format.swift
│   └── Color+Tokens.swift
├── Resources/
│   ├── Assets.xcassets
│   └── Localizable.xcstrings
└── Tests/
    ├── EngineTests.swift            // Algoritma testleri
    ├── ContextBuilderTests.swift
    └── RewardCalculatorTests.swift
```

---

## 5. DATA MODELS

### 5.1 FocusSession (SwiftData)

```swift
import SwiftData
import Foundation

@Model
final class FocusSession {
    @Attribute(.unique) var id: UUID
    
    // === Bandit input: action + context ===
    var startedAt: Date
    var plannedDuration: Int          // dakika cinsinden (arm seçimi)
    var contextHourBucket: Int        // 0-3: morning, midday, afternoon, evening
    var contextDayOfWeek: Int         // 1-7 (Pazar=1)
    var contextSessionsToday: Int     // bugünkü kaçıncı seans (1-based)
    var contextMinutesSinceLastSession: Int?  // dakika, ilk seansta nil
    
    // === Bandit output: outcome ===
    var completed: Bool               // true = doğal bitiş, false = manuel kesme
    var actualDuration: Int           // dakika, başarısız seansta < plannedDuration
    var energyReport: Int?            // 1=bitkin, 2=normal, 3=iyi, 4=enerjik (4-level)
    var interruptions: Int            // background'a kaç kez gitti
    var endedAt: Date?
    
    // === Computed ===
    var reward: Double {
        // 0-1 arası, bandit feedback için
        let completionScore: Double
        if completed {
            completionScore = 1.0
        } else if plannedDuration > 0 {
            completionScore = min(Double(actualDuration) / Double(plannedDuration), 1.0) * 0.5
            // yarıda kesince max 0.5 (penalty)
        } else {
            completionScore = 0.0
        }
        
        let energyScore: Double = {
            guard let energy = energyReport else { return 0.5 }  // default neutral
            return Double(energy) / 4.0
        }()
        
        let interruptionPenalty = min(Double(interruptions), 5.0) / 5.0
        let interruptionScore = 1.0 - interruptionPenalty
        
        // Weighted average
        return 0.5 * completionScore + 0.3 * energyScore + 0.2 * interruptionScore
    }
    
    init(plannedDuration: Int, context: FocusContext) {
        self.id = UUID()
        self.startedAt = Date()
        self.plannedDuration = plannedDuration
        self.contextHourBucket = context.hourBucket
        self.contextDayOfWeek = context.dayOfWeek
        self.contextSessionsToday = context.sessionsToday
        self.contextMinutesSinceLastSession = context.minutesSinceLastSession
        self.completed = false
        self.actualDuration = 0
        self.interruptions = 0
    }
}
```

### 5.2 FocusContext

```swift
struct FocusContext {
    let hourBucket: Int            // 0-3
    let dayOfWeek: Int             // 1-7
    let sessionsToday: Int
    let minutesSinceLastSession: Int?
    
    static func current(allSessions: [FocusSession]) -> FocusContext {
        let now = Date()
        let calendar = Calendar.current
        
        let hour = calendar.component(.hour, from: now)
        let bucket: Int = {
            switch hour {
            case 6..<11: return 0   // morning
            case 11..<15: return 1  // midday
            case 15..<19: return 2  // afternoon
            default: return 3        // evening/night
            }
        }()
        
        let day = calendar.component(.weekday, from: now)
        
        let todaySessions = allSessions.filter {
            calendar.isDateInToday($0.startedAt)
        }
        let sessionsToday = todaySessions.count + 1  // bu seans dahil
        
        let lastSession = allSessions.sorted { $0.startedAt > $1.startedAt }.first
        let minutesSinceLast: Int? = {
            guard let last = lastSession, let ended = last.endedAt else { return nil }
            let delta = now.timeIntervalSince(ended) / 60.0
            return Int(delta)
        }()
        
        return FocusContext(
            hourBucket: bucket,
            dayOfWeek: day,
            sessionsToday: sessionsToday,
            minutesSinceLastSession: minutesSinceLast
        )
    }
}
```

### 5.3 EnergyLevel

```swift
enum EnergyLevel: Int, CaseIterable {
    case drained = 1
    case neutral = 2
    case good = 3
    case energized = 4
    
    var symbolName: String {
        switch self {
        case .drained: return "battery.0"
        case .neutral: return "circle.dotted"
        case .good: return "circle.fill"
        case .energized: return "bolt.fill"
        }
    }
    
    var localizationKey: String {
        "energy_\(self)"
    }
}
```

---

## 6. ADAPTIVE ENGINE (KALP)

Bu bölüm app'in en kritik yeri. Üç fazlı bir öğrenme sistemi:

### 6.1 Faz Tanımları

| Faz | Seans Aralığı | Algoritma |
|---|---|---|
| Cold Start | 0-9 | Sabit 25 dakika |
| Exploration | 10-49 | UCB (Upper Confidence Bound) |
| Personalization | 50+ | Thompson Sampling (contextual) |

### 6.2 Arms (Seçenekler)

```swift
let durationArms = [15, 20, 25, 30, 35, 40, 45]  // dakika
```

7 ayrık seçenek. 5 dakikadan az ve 50+ dakika kapsamda değil (verim eğrisi).

### 6.3 AdaptiveEngine — Main Coordinator

```swift
final class AdaptiveEngine {
    private let sessions: [FocusSession]
    private let context: FocusContext
    private let arms: [Int] = [15, 20, 25, 30, 35, 40, 45]
    
    init(sessions: [FocusSession], context: FocusContext) {
        self.sessions = sessions.filter { $0.endedAt != nil }  // sadece bitmiş seanslar
        self.context = context
    }
    
    // MARK: - Public API
    
    func recommendDuration() -> Recommendation {
        let validSessionCount = sessions.count
        
        if validSessionCount < 10 {
            return Recommendation(
                duration: 25,
                phase: .coldStart,
                explanation: "İlk öğrenme dönemi. Standart 25 dakika ile başlıyoruz."
            )
        }
        
        if validSessionCount < 50 {
            let ucb = UCBSampler(arms: arms, sessions: sessions)
            let arm = ucb.pickArm()
            return Recommendation(
                duration: arm,
                phase: .exploration,
                explanation: "Hangi sürede daha iyi odaklandığını öğreniyorum. \(arm) dakika öneriyorum."
            )
        }
        
        // Personalization phase
        let ts = ThompsonSampler(arms: arms, sessions: sessions, context: context)
        let arm = ts.pickArm()
        let explanation = explanationFor(arm: arm)
        return Recommendation(
            duration: arm,
            phase: .personalization,
            explanation: explanation
        )
    }
    
    private func explanationFor(arm: Int) -> String {
        let bucketName = bucketLabel(context.hourBucket)
        let bucketSessions = sessions.filter { $0.contextHourBucket == context.hourBucket }
        guard bucketSessions.count >= 5 else {
            return "Senin için \(arm) dakika öneriyorum."
        }
        
        let armSessions = bucketSessions.filter { $0.plannedDuration == arm }
        if !armSessions.isEmpty {
            let avgReward = armSessions.map { $0.reward }.reduce(0, +) / Double(armSessions.count)
            let percentage = Int(avgReward * 100)
            return "\(bucketName) seanslarında \(arm) dakika ile %\(percentage) verimliydin."
        }
        return "\(bucketName) için \(arm) dakika deniyorum."
    }
    
    private func bucketLabel(_ bucket: Int) -> String {
        switch bucket {
        case 0: return "Sabah"
        case 1: return "Öğle"
        case 2: return "Öğleden sonra"
        default: return "Akşam"
        }
    }
}

struct Recommendation {
    let duration: Int        // dakika
    let phase: EnginePhase
    let explanation: String  // UI'da gösterilir
}

enum EnginePhase {
    case coldStart, exploration, personalization
}
```

### 6.4 UCBSampler

```swift
final class UCBSampler {
    private let arms: [Int]
    private let sessions: [FocusSession]
    
    init(arms: [Int], sessions: [FocusSession]) {
        self.arms = arms
        self.sessions = sessions
    }
    
    func pickArm() -> Int {
        let totalSessions = sessions.count
        
        // İlk olarak her arm en az 1 kez denenmeli
        for arm in arms {
            let armSessions = sessions.filter { $0.plannedDuration == arm }
            if armSessions.isEmpty {
                return arm
            }
        }
        
        // UCB scoring
        var bestArm = arms[0]
        var bestUCB = -Double.infinity
        
        for arm in arms {
            let armSessions = sessions.filter { $0.plannedDuration == arm }
            let meanReward = armSessions.map { $0.reward }.reduce(0, +) / Double(armSessions.count)
            
            // UCB1 formula
            let exploration = sqrt(2.0 * log(Double(totalSessions)) / Double(armSessions.count))
            let ucb = meanReward + exploration
            
            if ucb > bestUCB {
                bestUCB = ucb
                bestArm = arm
            }
        }
        
        return bestArm
    }
}
```

### 6.5 ThompsonSampler (Contextual)

```swift
final class ThompsonSampler {
    private let arms: [Int]
    private let sessions: [FocusSession]
    private let context: FocusContext
    private let minContextSessions = 3  // bu kadardan az ise global fallback
    
    init(arms: [Int], sessions: [FocusSession], context: FocusContext) {
        self.arms = arms
        self.sessions = sessions
        self.context = context
    }
    
    func pickArm() -> Int {
        var bestArm = arms[0]
        var bestSample = -Double.infinity
        
        for arm in arms {
            let (alpha, beta) = posteriorParams(forArm: arm)
            let sample = RandomSampling.beta(alpha: alpha, beta: beta)
            if sample > bestSample {
                bestSample = sample
                bestArm = arm
            }
        }
        return bestArm
    }
    
    private func posteriorParams(forArm arm: Int) -> (alpha: Double, beta: Double) {
        // Context-specific: aynı saat bucket'ı
        let contextSpecific = sessions.filter {
            $0.plannedDuration == arm && $0.contextHourBucket == context.hourBucket
        }
        
        // Eğer yeterli context-specific veri yoksa global
        let pool = contextSpecific.count >= minContextSessions
            ? contextSpecific
            : sessions.filter { $0.plannedDuration == arm }
        
        // Beta prior: uniform (alpha=1, beta=1)
        var alpha = 1.0
        var beta = 1.0
        
        for session in pool {
            alpha += session.reward
            beta += (1.0 - session.reward)
        }
        
        return (alpha, beta)
    }
}
```

### 6.6 RandomSampling — Beta/Gamma/Normal

```swift
enum RandomSampling {
    
    static func beta(alpha: Double, beta b: Double) -> Double {
        let x = gamma(shape: alpha)
        let y = gamma(shape: b)
        return x / (x + y)
    }
    
    static func gamma(shape: Double) -> Double {
        if shape < 1 {
            let u = Double.random(in: 1e-10..<1)
            return gamma(shape: shape + 1) * pow(u, 1.0 / shape)
        }
        
        let d = shape - 1.0 / 3.0
        let c = 1.0 / sqrt(9.0 * d)
        
        while true {
            var x: Double
            var v: Double
            repeat {
                x = standardNormal()
                v = 1.0 + c * x
            } while v <= 0
            
            v = v * v * v
            let u = Double.random(in: 1e-10..<1)
            
            if u < 1.0 - 0.0331 * pow(x, 4) {
                return d * v
            }
            if log(u) < 0.5 * x * x + d * (1.0 - v + log(v)) {
                return d * v
            }
        }
    }
    
    static func standardNormal() -> Double {
        // Box-Muller transform
        let u1 = Double.random(in: 1e-10..<1)
        let u2 = Double.random(in: 0..<1)
        return sqrt(-2.0 * log(u1)) * cos(2.0 * .pi * u2)
    }
}
```

### 6.7 RewardCalculator (testable izolasyon)

```swift
enum RewardCalculator {
    static func compute(
        completed: Bool,
        plannedDuration: Int,
        actualDuration: Int,
        energyReport: Int?,
        interruptions: Int
    ) -> Double {
        let completionScore: Double
        if completed {
            completionScore = 1.0
        } else if plannedDuration > 0 {
            let ratio = min(Double(actualDuration) / Double(plannedDuration), 1.0)
            completionScore = ratio * 0.5
        } else {
            completionScore = 0.0
        }
        
        let energyScore = Double(energyReport ?? 2) / 4.0
        let interruptionScore = 1.0 - (min(Double(interruptions), 5.0) / 5.0)
        
        return 0.5 * completionScore + 0.3 * energyScore + 0.2 * interruptionScore
    }
}
```

### 6.8 Engine Test Senaryoları (zorunlu)

```swift
// EngineTests.swift örnek skeleton

import XCTest
@testable import Solodoro

final class EngineTests: XCTestCase {
    
    func testColdStartReturns25() {
        let sessions: [FocusSession] = []
        let context = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
        let engine = AdaptiveEngine(sessions: sessions, context: context)
        let rec = engine.recommendDuration()
        XCTAssertEqual(rec.duration, 25)
        XCTAssertEqual(rec.phase, .coldStart)
    }
    
    func testExplorationTriesEachArmAtLeastOnce() {
        // 10 seans, hepsi 25 dakika. UCB başka arm denemeli.
        var sessions: [FocusSession] = []
        for _ in 0..<10 {
            let ctx = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 1, minutesSinceLastSession: nil)
            let session = FocusSession(plannedDuration: 25, context: ctx)
            session.completed = true
            session.actualDuration = 25
            session.endedAt = Date()
            session.energyReport = 3
            sessions.append(session)
        }
        let context = FocusContext(hourBucket: 0, dayOfWeek: 1, sessionsToday: 11, minutesSinceLastSession: 5)
        let engine = AdaptiveEngine(sessions: sessions, context: context)
        let rec = engine.recommendDuration()
        XCTAssertNotEqual(rec.duration, 25, "UCB should try a different arm")
        XCTAssertEqual(rec.phase, .exploration)
    }
    
    func testRewardCalculationCompleted() {
        let r = RewardCalculator.compute(
            completed: true,
            plannedDuration: 25,
            actualDuration: 25,
            energyReport: 4,
            interruptions: 0
        )
        // 0.5*1.0 + 0.3*1.0 + 0.2*1.0 = 1.0
        XCTAssertEqual(r, 1.0, accuracy: 0.001)
    }
    
    func testRewardCalculationFailed() {
        let r = RewardCalculator.compute(
            completed: false,
            plannedDuration: 25,
            actualDuration: 10,
            energyReport: 1,
            interruptions: 3
        )
        // completion: 0.4 * 0.5 = 0.2, energy: 0.25, interruption: 0.4
        // 0.5*0.2 + 0.3*0.25 + 0.2*0.4 = 0.255
        XCTAssertEqual(r, 0.255, accuracy: 0.01)
    }
}
```

---

## 7. SCREENS

### 7.1 Onboarding (3 sayfa)

**Tetikleyici:** İlk açılış, `@AppStorage("hasCompletedOnboarding") = false`.

**Sayfa 1 — Konsept**
- SF Symbol: `timer` (Accent renk, 60pt)
- Başlık: "Pomodoro, sana göre"
- Body: "Solodoro klasik 25 dakika değildir. Senin saatine, gününe, yorgunluğuna göre süre önerir."

**Sayfa 2 — Öğrenme**
- SF Symbol: `chart.line.uptrend.xyaxis`
- Başlık: "Birlikte öğreniriz"
- Body: "İlk 10 seans tanışma. Sonra hangi saatte hangi süre seni en verimli yapıyor, sezeriz."

**Sayfa 3 — Geri bildirim**
- SF Symbol: `hand.thumbsup`
- Başlık: "Sen söyle, ben öğreneyim"
- Body: "Her seans sonu 3 saniyelik geri bildirim. Bu kadar. Algoritma gerisini halleder."
- Alt: "Başla" butonu

**Navigasyon:** PageTabView, geri tuşu yok. Son sayfa → `HomeView`. Bildirim izni onboarding'de **istenmez** (Linger pattern'i).

### 7.2 HomeView (Ana Ekran)

**Layout:**
```
┌─────────────────────────────────┐
│ Solodoro              📊  ⚙️    │ ← Header (insights + settings)
├─────────────────────────────────┤
│                                 │
│                                 │
│      ┌───────────────────┐      │
│      │    30 dakika      │      │ ← Recommendation card
│      │    önerilir       │      │
│      └───────────────────┘      │
│                                 │
│   Sabah saatlerinde 30          │ ← Explanation, TextSecondary
│   dakika ile %78 verimliydin.   │
│                                 │
│                                 │
│      ┌───────────────────┐      │
│      │                   │      │
│      │      Başla        │      │ ← Large primary button
│      │                   │      │
│      └───────────────────┘      │
│                                 │
│                                 │
│   Süreyi değiştir               │ ← Text button → stepper
│                                 │
│                                 │
│   Bugün                         │ ← Bottom: today summary
│   2s 15dk · 5 seans             │
│                                 │
└─────────────────────────────────┘
```

**Davranış:**
- Açılışta `AdaptiveEngine.recommendDuration()` çağrılır
- "Süreyi değiştir" tıklanırsa custom duration stepper sheet (15-90 dakika arası)
- "Başla" → `ActiveSessionView`'a tam ekran geçiş
- Premium değilse "Süreyi değiştir" disabled (premium feature)

### 7.3 ActiveSessionView (Çalışan Seans)

**Layout (full screen, immersive):**
```
┌─────────────────────────────────┐
│                                 │
│              ⏸                  │ ← Pause icon (top right)
│                                 │
│                                 │
│                                 │
│         ╭─────────╮             │
│        │           │            │
│       │    24:32    │           │ ← TimerDigits (SF Mono)
│        │           │            │
│         ╰─────────╯             │ ← Circular progress ring (Accent)
│                                 │
│                                 │
│     30 dakika içinden           │ ← Subhead, TextSecondary
│                                 │
│                                 │
│                                 │
│       Erken bitir               │ ← Text button (sheet açar)
│                                 │
└─────────────────────────────────┘
```

**Davranış:**
- Timer ring saniye bazında animate olur, ama dijital sayaç dakika bazında güncellenir (battery için)
- Pause: timer durur, ring statik kalır, "Devam" görünür
- "Erken bitir" → confirmation sheet ("Seansı sonlandırmak istiyor musun?")
- Otomatik bitiş: timer 0'a vurunca → `SessionCompleteView` push, haptic `.success`, sound (opsiyonel)
- Background continuation: timer bg'de devam etmeli, app re-foreground'da doğru zamanı göstermeli
- Live Activity başlatılır (Dynamic Island + Lock Screen)
- Interruption counter: app her background'a gittiğinde +1, max 5'te tavanla

### 7.4 SessionCompleteView (Feedback Toplama)

**Bu ekran bandit için KRİTİK — 3 saniyede feedback alınmalı.**

**Layout:**
```
┌─────────────────────────────────┐
│                                 │
│        ✓                        │ ← Big checkmark, Accent, animated
│                                 │
│    Seans tamamlandı             │ ← Title
│                                 │
│    30 dakika                    │ ← Subhead
│                                 │
│                                 │
│    Nasıl hissediyorsun?         │ ← Body
│                                 │
│                                 │
│   ┌────┐ ┌────┐ ┌────┐ ┌────┐  │
│   │ 🪫 │ │ ⚪ │ │ ⚫ │ │ ⚡ │  │ ← 4 tap targets (SF Symbols, large)
│   └────┘ └────┘ └────┘ └────┘  │
│  Bitkin Normal  İyi  Enerjik    │ ← Caption labels
│                                 │
│                                 │
│        Atla                     │ ← Text button (sm)
│                                 │
└─────────────────────────────────┘
```

**Davranış:**
- Tek tap = seçim onaylanır + ekran kapanır (`HomeView`'a dön)
- "Atla" → energyReport = nil olarak kaydet, ekran kapanır
- Tap haptic `.light`
- 30 saniye boyunca dokunulmazsa otomatik kapanır (nil olarak)
- Sonraki gösterim: ana ekranda "Mola öneriliyor: 5 dakika" küçük banner (4. seansta long break = 15 dk)

**Mola önerisi mantığı:**
```
sessionsToday % 4 == 0 → long break (15 dk)
else → short break (5 dk)
```

Premium'da bu da adaptive olabilir (v1.1).

### 7.5 InsightsView

**Bölümler:**

**1. Bugün özeti**
- Toplam focus dakikası, seans sayısı, ortalama reward

**2. Saat bazlı performans (en güçlü insight)**
- Bar chart: 4 bucket (sabah, öğle, öğleden sonra, akşam)
- Her bucket için ortalama reward yüzdesi
- Yüksek bucket Accent renk, düşükler TextTertiary

**3. Süre bazlı performans**
- Her arm (15-45 dk) için ortalama reward
- Hangi süreyi en iyi yapıyor?

**4. Haftalık trend**
- Son 7 günün focus dakikası
- Basit bar chart, grafik kütüphanesi yok (SwiftUI native Chart)

**5. Geçmiş**
- Son 50 seansın listesi
- Her satır: tarih, süre, completed/cancelled badge, reward yıldız (3 yıldız = high reward)

**6. "Nasıl çalışıyor?" link**
- → `AlgorithmExplanationView`: kullanıcıya algoritmayı **şeffaf anlat**:
  > "Solodoro her seansını bir veri noktası olarak kabul eder. Tamamlama, enerji raporun ve kesinti sayını birleştirip bir 'verimlilik skoru' hesaplar. Bu skoru saat bucket'ına göre gruplayıp bir sonraki seansta sana en yüksek skoru getirecek süreyi tahmin eder. İlk 10 seans 'tanışma', 10-49 arası 'keşif', 50+ 'kişiselleştirme'."

### 7.6 SettingsView

```
Bildirimler
  - Seans bitti hatırlatması: toggle
  - Mola bitti hatırlatması: toggle

Algoritma
  - Bir sonraki süre tahmini: [otomatik / manuel]
  - Algoritmayı sıfırla (confirmation alert) ← veriyi siler

Premium
  - Premium üye değilsen: "Premium'a yükselt"
  - Premium ise: "Premium üyesin ✓"

Sesler
  - Seans başlangıç sesi: [none / soft / chime]
  - Seans bitiş sesi: [none / soft / chime]

Görünüm
  - Tema: [Sistem / Açık / Koyu]

iCloud
  - Senkronizasyon: ○ Açık (premium)

Veri
  - Tüm verileri sil
  - CSV olarak dışa aktar

Hakkında
  - Versiyon
  - Nasıl çalışıyor?
  - Gizlilik politikası
  - Bize yaz
```

### 7.7 PaywallView

**Tetikleyici:**
1. Free tier kullanıcısı günde 3+ seans denemek isteyince
2. Settings > Premium
3. Premium-only feature (custom duration, iCloud, detaylı insights)

**Free tier limiti:** Günde 3 seans bedava. Sonrası paywall.

**Layout:**
```
┌─────────────────────────────────┐
│ ✕                               │
├─────────────────────────────────┤
│                                 │
│      [Solodoro ikonu]           │
│                                 │
│   Solodoro Premium              │
│                                 │
│   Sınırsız odak                 │
│                                 │
│  ✓ Sınırsız günlük seans        │
│  ✓ Özelleştirilmiş süreler      │
│  ✓ Detaylı insights             │
│  ✓ iCloud senkronizasyon        │
│  ✓ Live Activity + Widget       │
│  ✓ Tüm gelecek özellikler       │
│                                 │
│  ┌───────────────────────────┐  │
│  │  Hayat boyu erişim        │  │
│  │  9,99 USD                 │  │
│  │  Abonelik yok             │  │
│  └───────────────────────────┘  │
│                                 │
│  Satın aldıklarımı geri yükle   │
│                                 │
│  Gizlilik · Şartlar             │
│                                 │
└─────────────────────────────────┘
```

**Free vs Premium feature listesi:**

| Feature | Free | Premium |
|---|---|---|
| Günlük seans sayısı | 3 | Sınırsız |
| Default 25/5 timer | ✓ | ✓ |
| Adaptive algoritma | ✓ (10 seans sonra) | ✓ |
| Custom süre (15-90 dk) | ✗ | ✓ |
| Insights (basit) | ✓ | ✓ |
| Insights (saat bazlı, detaylı) | ✗ | ✓ |
| Live Activity / Dynamic Island | ✗ | ✓ |
| Widget | ✗ | ✓ |
| iCloud sync | ✗ | ✓ |
| Algoritma açıklaması | ✓ | ✓ |

---

## 8. NOTIFICATIONS

### 8.1 Bildirim Türleri

1. **Session complete (lokal):** Timer 0'a vurunca, app background'daysa
2. **Break complete (lokal):** Mola bitince
3. **Daily reminder (opsiyonel, kullanıcı ayarlarsa):** "Bugün hâlâ odaklanmadın"

### 8.2 İzin Akışı

İlk seans başlatma anında izin iste:
```swift
let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
```

Reddedilirse: Settings'te yönlendirme, ama uygulama çalışmaya devam eder. In-app banner: "Bildirimler kapalı."

### 8.3 Live Activity (Premium)

ActivityKit ile Dynamic Island + Lock Screen üzerinde timer gösterimi.

**Attribute:**
```swift
struct SolodoroAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var totalSeconds: Int
        var isPaused: Bool
    }
    
    var sessionId: String
}
```

**Compact + Expanded view:**
- Compact (leading): Solodoro ikonu
- Compact (trailing): kalan süre (mm:ss)
- Expanded: circular progress + dijital sayaç + pause/resume

---

## 9. LOCALIZATION

### 9.1 Hedef Diller

Linger'la aynı 14 dil (en, tr, de, fr, es, it, pt-BR, ja, ko, zh-Hans, ar, ru, pl, nl).

### 9.2 Anahtar key listesi (eksik değil, başlangıç)

```
home_recommendation_minutes              "%d dakika önerilir"
home_recommendation_default              "Hazır mısın?"
home_start_button                        "Başla"
home_custom_duration                     "Süreyi değiştir"
home_today_summary                       "%@ · %d seans"
home_phase_cold_start                    "İlk öğrenme dönemi. Standart 25 dakika ile başlıyoruz."
home_phase_exploration                   "Hangi sürede daha iyi odaklandığını öğreniyorum. %d dakika öneriyorum."
home_phase_personalization_bucket        "%@ seanslarında %d dakika ile %%%d verimliydin."

active_pause                             "Duraklat"
active_resume                            "Devam"
active_end_early                         "Erken bitir"
active_end_confirm_title                 "Seansı sonlandır?"
active_end_confirm_message               "Bu seans erken bitirilmiş sayılacak."
active_of_total                          "%d dakika içinden"

complete_title                           "Seans tamamlandı"
complete_question                        "Nasıl hissediyorsun?"
complete_skip                            "Atla"
complete_break_short                     "5 dakika mola önerilir"
complete_break_long                      "Uzun mola: 15 dakika önerilir"

energy_drained                           "Bitkin"
energy_neutral                           "Normal"
energy_good                              "İyi"
energy_energized                         "Enerjik"

insights_title                           "İçgörüler"
insights_today                           "Bugün"
insights_hourly_performance              "Saat bazlı performans"
insights_duration_performance            "Süre bazlı performans"
insights_weekly_trend                    "Haftalık"
insights_history                         "Geçmiş"
insights_how_it_works                    "Nasıl çalışıyor?"

bucket_morning                           "Sabah"
bucket_midday                            "Öğle"
bucket_afternoon                         "Öğleden sonra"
bucket_evening                           "Akşam"

settings_notifications                   "Bildirimler"
settings_session_end_notification        "Seans bitti hatırlatması"
settings_break_end_notification          "Mola bitti hatırlatması"
settings_algorithm                       "Algoritma"
settings_recommendation_mode             "Bir sonraki süre tahmini"
settings_reset_algorithm                 "Algoritmayı sıfırla"
settings_reset_confirm                   "Tüm öğrenilmiş veriler silinecek. Emin misin?"
settings_sounds                          "Sesler"
settings_start_sound                     "Seans başlangıç sesi"
settings_end_sound                       "Seans bitiş sesi"
settings_sound_none                      "Sessiz"
settings_sound_soft                      "Yumuşak"
settings_sound_chime                     "Çan"
settings_premium                         "Premium"
settings_upgrade                         "Premium'a yükselt"
settings_premium_active                  "Premium üyesin"

onboarding_page1_title                   "Pomodoro, sana göre"
onboarding_page1_body                    "Solodoro klasik 25 dakika değildir. Senin saatine, gününe, yorgunluğuna göre süre önerir."
onboarding_page2_title                   "Birlikte öğreniriz"
onboarding_page2_body                    "İlk 10 seans tanışma. Sonra hangi saatte hangi süre seni en verimli yapıyor, sezeriz."
onboarding_page3_title                   "Sen söyle, ben öğreneyim"
onboarding_page3_body                    "Her seans sonu 3 saniyelik geri bildirim. Bu kadar. Algoritma gerisini halleder."
onboarding_start                         "Başla"

paywall_title                            "Solodoro Premium"
paywall_subtitle                         "Sınırsız odak"
paywall_feature_unlimited                "Sınırsız günlük seans"
paywall_feature_custom                   "Özelleştirilmiş süreler"
paywall_feature_insights                 "Detaylı insights"
paywall_feature_icloud                   "iCloud senkronizasyon"
paywall_feature_live_activity            "Live Activity + Widget"
paywall_feature_future                   "Tüm gelecek özellikler"
paywall_purchase_button                  "Hayat boyu erişim"
paywall_no_subscription                  "Abonelik yok"
paywall_restore                          "Satın aldıklarımı geri yükle"

notification_session_complete_title      "Seans tamamlandı"
notification_session_complete_body       "%d dakika odaklandın. Geri bildirim için dokun."
notification_break_complete_title        "Mola bitti"
notification_break_complete_body         "Hazırsan yeni seansa başla."

algorithm_explanation_title              "Solodoro nasıl öğrenir?"
algorithm_explanation_body               "Her seansını bir veri noktası olarak kabul ederim. Tamamlama oranını, enerji raporunu ve kesinti sayını birleştirip bir 'verimlilik skoru' hesaplarım. Bu skoru saat bucket'ına göre gruplayıp bir sonraki seansta sana en yüksek skoru getirecek süreyi tahmin ederim.\n\nİlk 10 seans tanışma süresidir, standart 25 dakika öneririm.\n\n10-50 arası keşif: az denenmiş süreleri önceliklendiririm.\n\n50+ seans kişiselleştirme: artık sana özgü bir model oluştu."
```

### 9.3 Çeviri Stratejisi

Linger'daki gibi: İngilizce + Türkçeyi geliştirici (sen) yazar, 12 dili Claude Code LLM ile çevirir, lansman öncesi DE/FR/JA anadili konuşur kontrolü.

---

## 10. STOREKIT 2

### 10.1 Product Configuration

- Product ID: `com.[domain].solodoro.premium.lifetime`
- Type: Non-Consumable
- Reference Name: "Solodoro Premium Lifetime"
- Price tier: Tier 10 (~$9.99)

### 10.2 StoreService

(Linger'daki StoreService ile birebir aynı yapı, Product ID farklı.)

### 10.3 Premium Gating

- `HomeView.startSession()` → bugün seans sayısı 3+ ise paywall
- `CustomDurationSheet` → premium değilse paywall
- `InsightsView.HourlyChart` → premium değilse blur + "Premium" badge
- `LiveActivityService.start()` → premium değilse skip

---

## 11. ICLOUD SYNC

SwiftData + CloudKit integration. Premium toggle'a bağlı.

Container: `iCloud.com.[domain].solodoro`

Configuration:
```swift
let config = ModelConfiguration(
    schema: schema,
    isStoredInMemoryOnly: false,
    cloudKitDatabase: storeService.isPremium ? .automatic : .none
)
```

---

## 12. WIDGET

**Small widget:**
- Üst: "Bugün"
- Orta: focus dakikası (büyük, Accent)
- Alt: "5 seans"

**Medium widget:**
- Sol: small ile aynı
- Sağ: bir sonraki önerilen süre + "Başla" butonu (deep link)

---

## 13. APP ICON

Briefi:
- Background: `#5A7251` (moss green)
- Foreground: minimal bir dairesel ring (timer ring metaforu) — açık krem tonda, off-white
- Asla yazı yok

Geçici: Claude Code SF Symbol `timer` ile placeholder oluştursun.

---

## 14. BUILD ORDER (FAZ FAZ)

Her faz bitince **dur ve rapor ver**.

### FAZ 0 — Setup (Day 1)
1. Xcode projesi (App, SwiftUI, SwiftData)
2. Bundle ID, deployment target iOS 17.0
3. Klasör yapısı (Section 4)
4. Asset Catalog'a renk token'ları
5. Git init, ilk commit
**Dur.**

### FAZ 1 — Design System (Day 2)
1. `Color+Tokens.swift`
2. `Spacing` enum
3. `SolodoroButton`, `SolodoroCard`
4. Test view'da render
**Dur.**

### FAZ 2 — Data Layer (Day 3)
1. `FocusSession` SwiftData model
2. `FocusContext` struct + builder
3. `EnergyLevel` enum
4. `Date+Solodoro` extensions
5. Basit unit testler
**Dur.**

### FAZ 3 — Adaptive Engine (Day 4-5) — KRİTİK
1. `RandomSampling` (Gamma, Beta, Normal)
2. `RewardCalculator` + tests
3. `UCBSampler` + tests
4. `ThompsonSampler` + tests
5. `AdaptiveEngine` coordinator + tests
6. Mock veriyle simulasyon: 100 seansla algoritmanın convergence'ını kontrol et
**Dur, test sonuçlarını kullanıcıya göster.**

### FAZ 4 — Timer Service (Day 6-7)
1. `TimerService` (start, pause, resume, end)
2. Background continuation (NSTimer + Date hesabı, app re-foreground'da catch up)
3. Interruption counter
4. `HapticsService`
**Dur, gerçek cihazda test.**

### FAZ 5 — Home + Active Flow (Day 8-9)
1. `HomeView` (recommendation card + start button)
2. `ActiveSessionView` (timer ring + digits)
3. `TimerRingView` (Circle with trim)
4. End early sheet
5. End-to-end: home → active → tamamlanma
**Dur.**

### FAZ 6 — Session Complete + Feedback (Day 10)
1. `SessionCompleteView` (4 emoji feedback)
2. Break suggestion logic
3. Reward calculation entegrasyonu
4. Test: feedback ile bandit posterior'ı güncelleniyor mu
**Dur.**

### FAZ 7 — Insights (Day 11-12)
1. `InsightsView` ana ekran
2. `HourlyChart` (SwiftUI Chart)
3. Duration performance
4. History list
5. `AlgorithmExplanationView`
**Dur.**

### FAZ 8 — Settings (Day 13)
1. SettingsView tüm satırlar
2. Reset algorithm (alert ile)
3. CSV export
4. Sounds picker
**Dur.**

### FAZ 9 — Onboarding (Day 14)
1. 3 sayfa PageTabView
2. `@AppStorage` flag
**Dur.**

### FAZ 10 — Notifications (Day 15)
1. `NotificationService` (permission, schedule)
2. Session complete notification (background timer için)
3. Break complete notification
**Dur.**

### FAZ 11 — Live Activity (Day 16-17)
1. ActivityKit setup
2. `SolodoroAttributes` + ContentState
3. Compact + Expanded views
4. Update from TimerService
5. End on session complete
**Dur, gerçek cihazda Dynamic Island test.**

### FAZ 12 — StoreKit & Paywall (Day 18-19)
1. `StoreService`
2. `PaywallView`
3. Premium gating (3 seans/gün limit, custom duration, etc.)
4. Restore flow
**Dur, sandbox test.**

### FAZ 13 — iCloud Sync (Day 20)
1. CloudKit container kurulum talimatı
2. SwiftData + CloudKit config
3. Settings toggle
**Dur.**

### FAZ 14 — Widget (Day 21)
1. Widget target
2. Small + Medium
3. Timeline provider
4. Deep link
**Dur.**

### FAZ 15 — Localization (Day 22-23)
1. Tüm string'leri String Catalog'a taşı
2. EN + TR tamamla
3. Kalan 12 dili LLM ile çevir
4. Currency / date format kontrol
5. RTL test (Arapça)
**Dur.**

### FAZ 16 — Polish (Day 24-25)
1. Tüm animasyon timing'leri review
2. Accessibility (VoiceOver, Dynamic Type)
3. Dark mode her ekranda
4. Edge cases (background timing, system clock change, low memory)
5. App Icon (placeholder veya kullanıcı sağlar)
**Dur.**

### FAZ 17 — App Store Connect (Day 26)
1. App Store Connect'te app create
2. Metadata 4 ana dilde (en, tr, de, fr)
3. Screenshots (5 per device size)
4. Privacy questionnaire
5. TestFlight upload
**Dur.**

### FAZ 18 — Submit (Day 27)
1. Final review
2. Submit to Review

---

## 15. TESTING & QA

### 15.1 Algoritma Test Senaryoları
- Cold start (0-9 seans): hep 25 dakika
- Exploration (10-49): her arm en az 1 kez denenmiş mi
- Personalization (50+): context'e göre öneri değişiyor mu
- Reward calculation: extreme values (0, 1) doğru
- Beta sampling: numerical stability (very large alpha/beta)
- Posterior update: yeni seans eklenince posterior güncelleniyor mu

### 15.2 Mock Simulation
Build sırasında 100 sentetik seansla simulasyon çalıştır:
- "Bu kullanıcı sabah 30 dakika en iyi, akşam 20 dakika en iyi" gibi gerçek pattern
- Algoritma kaç seansta convergence sağlıyor
- Convergence sağlanan süre 30 (sabah) ve 20 (akşam) mı?

### 15.3 Manual Test Senaryoları
1. Onboarding → ilk seans (25 dk default) → tamamla → feedback
2. 10 seans tamamla (test için süreyi 1 dakikaya düşürebilirsin) → UCB devreye girdi mi
3. 50 seans tamamla → Personalization phase'e geçildi mi, context'e göre öneri değişti mi
4. App'i background'a al, timer devam ediyor mu
5. App'i kill et, sonra aç, aktif seans recover oluyor mu
6. Live Activity Dynamic Island'da render oluyor mu
7. iCloud sync iki cihaz arası

### 15.4 Edge Cases
- Sistem saatini değiştir → timer doğru hesap yapıyor mu
- Çok kısa seans (1 dakika test için) → tüm akış çalışıyor mu
- Çok uzun seans (90 dakika) → timer doğru
- Feedback atlanırsa → reward neutral hesap edilmeli
- 0 internet → app full functional (CloudKit sync hariç)
- Algorithm reset → tüm seanslar siliniyor mu, cold start'a dönüyor mu

---

## 16. APP STORE CONNECT SETUP

### 16.1 App Information
- **Name:** Solodoro
- **Subtitle:** "Sana göre Pomodoro" / "Your personal Pomodoro" / vs.
- **Primary Category:** Productivity
- **Secondary Category:** Education (öğrenci kitlesi için)

### 16.2 Keywords (İngilizce, 100 karakter)
```
pomodoro,focus,timer,adaptive,personalized,study,deep,work,productivity,concentration
```

### 16.3 Description (İngilizce, başlangıç)
```
Solodoro learns your focus pattern.

The classic Pomodoro suggests 25/5 to everyone. But you're not everyone. You focus better at certain hours. You burn out after a certain number of sessions. Standard apps don't see this.

Solodoro does. After every session, it asks: how do you feel? Drained? Energized? Just one tap, three seconds. Over time, the app learns when you do your best work and suggests the duration that matches.

— Adaptive algorithm. Bandit-based learning.
— Transparent. See exactly why each duration is suggested.
— Private. All learning happens on your device.
— No subscriptions. One-time purchase for Premium.

For students, knowledge workers, freelancers, and anyone who's tried Pomodoro and felt the standard doesn't fit.
```

### 16.4 Screenshots
5 per device size:
1. HomeView with recommendation
2. ActiveSessionView (timer running)
3. SessionCompleteView (feedback emoji'leri görünür)
4. InsightsView (hourly chart)
5. AlgorithmExplanationView (şeffaflık vurgusu)

Overlay metin: "Sana göre Pomodoro" / "Pomodoro that learns" lokalize.

### 16.5 Privacy
- "Data Not Collected" işaretle
- iCloud kullanımı belirt (Apple'a değil kullanıcı kendi iCloud'una)
- HealthKit YOK (v1'de), privacy disclosure'da bahsetme

---

## 17. POST-LAUNCH ROADMAP

v1.1 düşünceleri:
- HealthKit entegrasyonu (sleep correlation)
- Day-of-week context (Salı ile Pazartesi farklı)
- Adaptive break durations
- Apple Watch companion
- Siri Shortcuts ("Start a 30-minute Solodoro")
- Apple Intelligence integration (focus mode auto-trigger)

Bunlar v1'de YOK, lansman sonrası.

---

## 18. CLAUDE CODE'A SON TALİMATLAR

1. Bu spec'i baştan sona oku. Şüpheli bir yer varsa **soru sor**, varsayım yapma.
2. **Build Order**'ı sıkı takip et. Atlamak, yarım bırakmak yasak.
3. Her faz sonunda: ne yaptığını özetle, test ettiğin senaryoları söyle, onay iste.
4. **Adaptive Engine (FAZ 3)** özellikle dikkat — kalp bölümü, test coverage yüksek olmalı.
5. Hardcoded string/color/magic number YOK.
6. Modern Swift idioms: `@Observable`, async/await, SwiftData.
7. Yorum sadece *neden* için.
8. Bilmediğin şey olursa Apple Developer documentation referans, uydurma.

**Hazırsan FAZ 0'dan başla.**
