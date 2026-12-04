import SwiftUI
import Observation
import AudioToolbox

struct ScoreRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let score: Int
    let date: Date
}

@MainActor
@Observable
final class GameModel {
    var score = 0
    var timeRemaining = 30
    var isGameOver = false
    var targetX = 0.5
    var targetY = 0.5
    var gameDuration = 30
    var soundEnabled = true
    var records: [ScoreRecord] = []
    private(set) var roundID = UUID()

    private let recordsKey = "starTapRecords"

    init() {
        loadRecords()
    }

    func startGame() {
        score = 0
        timeRemaining = gameDuration
        isGameOver = false
        roundID = UUID()
        moveTarget()
    }

    func hitTarget() {
        guard !isGameOver else { return }
        score += 1
        moveTarget()

        if soundEnabled {
            AudioServicesPlaySystemSound(1104)
        }
    }

    func tick() {
        guard !isGameOver else { return }

        if timeRemaining > 1 {
            timeRemaining -= 1
        } else {
            timeRemaining = 0
            finishGame()
        }
    }

    private func moveTarget() {
        targetX = Double.random(in: 0.15...0.85)
        targetY = Double.random(in: 0.18...0.82)
    }

    private func finishGame() {
        isGameOver = true
        records.append(ScoreRecord(id: UUID(), score: score, date: Date()))
        records.sort { $0.score > $1.score }
        records = Array(records.prefix(10))
        saveRecords()

        if soundEnabled {
            AudioServicesPlaySystemSound(1025)
        }
    }

    private func saveRecords() {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: recordsKey)
    }

    private func loadRecords() {
        guard
            let data = UserDefaults.standard.data(forKey: recordsKey),
            let savedRecords = try? JSONDecoder().decode([ScoreRecord].self, from: data)
        else {
            return
        }
        records = savedRecords
    }
}

struct ContentView: View {
    @Environment(GameModel.self) private var game
    @State private var showGame = false
    @State private var showTutorial = false
    @State private var showSettings = false
    @State private var showLeaderboard = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.indigo, .purple, .pink],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "star.circle.fill")
                    .font(.system(size: 92))
                    .foregroundStyle(.yellow)
                    .shadow(color: .yellow.opacity(0.5), radius: 18)

                VStack(spacing: 8) {
                    Text("星星點擊挑戰")
                        .font(.largeTitle.bold())
                    Text("在時間內捕捉最多星星！")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                .foregroundStyle(.white)

                Button {
                    game.startGame()
                    showGame = true
                } label: {
                    Label("開始遊戲", systemImage: "play.fill")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.yellow)
                .foregroundStyle(.indigo)
                .padding(.horizontal, 36)

                HStack(spacing: 14) {
                    MenuButton(title: "教學", symbol: "questionmark.circle") {
                        showTutorial = true
                    }
                    MenuButton(title: "設定", symbol: "gearshape") {
                        showSettings = true
                    }
                    MenuButton(title: "排行榜", symbol: "trophy") {
                        showLeaderboard = true
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameView()
        }
        .sheet(isPresented: $showTutorial) {
            TutorialView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showLeaderboard) {
            LeaderboardView()
        }
    }
}

struct MenuButton: View {
    let title: LocalizedStringResource
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.title2)
                Text(title)
                    .font(.caption.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.bordered)
        .tint(.white)
        .foregroundStyle(.white)
    }
}

struct GameView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss
    @State private var starScale = 1.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .indigo],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            GeometryReader { geometry in
                Button {
                    game.hitTarget()
                    starScale = 1.35
                    withAnimation(.spring(duration: 0.25)) {
                        starScale = 1
                    }
                } label: {
                    Image(systemName: "star.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(.yellow)
                        .shadow(color: .yellow, radius: 12)
                        .scaleEffect(starScale)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("點擊星星")
                .position(
                    x: geometry.size.width * game.targetX,
                    y: geometry.size.height * game.targetY
                )
                .animation(.spring(duration: 0.35), value: game.targetX)
                .animation(.spring(duration: 0.35), value: game.targetY)
            }

            VStack {
                GameHeader(
                    score: game.score,
                    timeRemaining: game.timeRemaining,
                    closeAction: { dismiss() }
                )
                Spacer()
                Text("快點！星星會逃跑 ✨")
                    .font(.callout.bold())
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.bottom)
            }
        }
        .task(id: game.roundID) {
            while !Task.isCancelled && !game.isGameOver {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                game.tick()
            }
        }
        .sheet(isPresented: Bindable(game).isGameOver) {
            ResultView(closeAction: { dismiss() })
                .interactiveDismissDisabled()
        }
    }
}

struct GameHeader: View {
    let score: Int
    let timeRemaining: Int
    let closeAction: () -> Void

    var body: some View {
        HStack {
            Button(action: closeAction) {
                Image(systemName: "xmark")
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .tint(.white)

            Spacer()

            Label("\(score) 分", systemImage: "star.fill")
                .foregroundStyle(.yellow)

            Spacer()

            Label("\(timeRemaining) 秒", systemImage: "timer")
                .foregroundStyle(timeRemaining <= 5 ? .red : .white)
                .contentTransition(.numericText())
        }
        .font(.headline)
        .padding()
        .background(.ultraThinMaterial)
    }
}

struct ResultView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismissSheet
    let closeAction: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 72))
                .foregroundStyle(.yellow)

            Text("時間到！")
                .font(.largeTitle.bold())

            Text("你得到 \(game.score) 分")
                .font(.title2)

            Button {
                dismissSheet()
                game.startGame()
            } label: {
                Label("再玩一次", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)

            Button("回到首頁") {
                dismissSheet()
                closeAction()
            }
            .buttonStyle(.bordered)
        }
        .padding(32)
        .presentationDetents([.medium])
    }
}

struct TutorialView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                TutorialStep(number: "1", text: "按下「開始遊戲」。")
                TutorialStep(number: "2", text: "看到黃色星星就立刻點它。")
                TutorialStep(number: "3", text: "時間結束前，得到越多分越好！")
                Spacer()
            }
            .padding()
            .navigationTitle("遊戲教學")
            .toolbar {
                Button("完成") { dismiss() }
            }
        }
    }
}

struct TutorialStep: View {
    let number: String
    let text: LocalizedStringResource

    var body: some View {
        HStack(spacing: 16) {
            Text(number)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(.indigo, in: Circle())

            Text(text)
                .font(.headline)
        }
    }
}

struct SettingsView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var game = game

        NavigationStack {
            Form {
                Section("遊戲時間") {
                    Picker("秒數", selection: $game.gameDuration) {
                        Text("15 秒").tag(15)
                        Text("30 秒").tag(30)
                        Text("45 秒").tag(45)
                    }
                    .pickerStyle(.segmented)
                }

                Section("音效") {
                    Toggle("開啟點擊音效", isOn: $game.soundEnabled)
                }
            }
            .navigationTitle("設定")
            .toolbar {
                Button("完成") { dismiss() }
            }
        }
    }
}

struct LeaderboardView: View {
    @Environment(GameModel.self) private var game
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if game.records.isEmpty {
                    ContentUnavailableView(
                        "還沒有成績",
                        systemImage: "trophy",
                        description: Text("玩一場遊戲後，分數會出現在這裡。")
                    )
                } else {
                    List(Array(game.records.enumerated()), id: \.element.id) { index, record in
                        HStack {
                            Text("#\(index + 1)")
                                .font(.headline)
                                .frame(width: 42, alignment: .leading)

                            VStack(alignment: .leading) {
                                Text("\(record.score) 分")
                                    .font(.headline)
                                Text(record.date, format: .dateTime.month().day().hour().minute())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if index == 0 {
                                Image(systemName: "crown.fill")
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }
                }
            }
            .navigationTitle("排行榜")
            .toolbar {
                Button("完成") { dismiss() }
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(GameModel())
}
