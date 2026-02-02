// DanceStudio/Features/Home/HomeView.swift

import SwiftUI

// MARK: - Hero tabs
enum HeroTab {
    case classes
    case trainers
    case studios
}

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @ObservedObject private var session = SessionStore.shared

    @State private var searchText: String = ""

    @State private var selectedLevel: String = "All"
    @State private var selectedCity: String = "All"      // ✅ NEW
    @State private var selectedTrainer: String = "All"   // ✅ NEW

    // ✅ PocketBase IDs are String, so favourites must be String too
    @State private var favoriteIds: Set<String> = []
    @State private var showFavoritesOnly: Bool = false

    @State private var activeHeroOverlay: HeroTab? = nil
    @State private var showAuthSheet: Bool = false

    private let levels = ["All", "Beginner", "Intermediate", "Advanced"]

    // ✅ NEW: cities + trainers (dynamic from loaded classes)
    private var cities: [String] {
        let list = viewModel.classes
            .map { $0.location.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let unique = Array(Set(list)).sorted()
        return ["All"] + unique
    }

    private var trainers: [String] {
        let list = viewModel.classes
            .map { $0.instructorName.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let unique = Array(Set(list)).sorted()
        return ["All"] + unique
    }

    // MARK: - Directory data (22 items each)
    private let directoryClasses: [String] = [
        "Urban Groove Basics","Latin Fire – Salsa","Contemporary Flow","Hip-Hop Vibes",
        "Classic Ballet Intro","Jazz Fusion","Street Style Fundamentals","Afro Beats Energy",
        "Modern Moves","Salsa Nights","Tango Passion","K-Pop Choreo Class",
        "Heels & Confidence","Breakdance Basics","Stretch & Flex","Power Cardio Dance",
        "Couples Social Dance","Kids Creative Dance","Dance & CrossFit","Zumba Party",
        "House Groove","Slow Contemporary"
    ]

    private let directoryTrainers: [String] = [
        "Amina Suleimenova","Lucas Martinez","Sara Kadyrova","Dmitry Petrov",
        "Elena Rakhimova","Arman Toktar","Julia Brown","Nikita Voronov",
        "Emily Carter","Sophia Lee","Daniel Harris","Olga Nikitina",
        "Michael Johnson","Layla Ahmed","Kenji Yamamoto","Fatima Dosanova",
        "Alex Petrenko","Isabella Garcia","Noah Fischer","Mia Zhang",
        "Ethan Walker","Hana Kim"
    ]

    private let directoryStudios: [(name: String, city: String)] = [
        ("Studio Pulse","Almaty"),("Urban Beat Studio","Astana"),("Rhythm House","Shymkent"),
        ("Gravity Dance Loft","Karaganda"),("Light & Motion Studio","Pavlodar"),
        ("Downtown Dance Hub","Almaty"),("Skyline Dance Center","Astana"),
        ("Move & Groove Hall","Shymkent"),("Elite Dance Academy","Almaty"),
        ("Sunrise Dance Studio","Taraz"),("Kinetic Arts Studio","Aktobe"),
        ("Vibe Nation Studio","Almaty"),("Center Stage Dance","Astana"),
        ("Momentum Dance Space","Pavlodar"),("Studio Eclipse","Karaganda"),
        ("City Lights Dance","Almaty"),("Freedom Dance Loft","Shymkent"),
        ("Galaxy Dance Center","Astana"),("Mirror Room Studio","Almaty"),
        ("Heartbeat Dance Lab","Aktobe"),("Infinity Dance Base","Astana"),
        ("Rhythm Factory","Almaty")
    ]

    // MARK: - Filtered classes
    private var filteredClasses: [DanceClass] {
        var list = viewModel.classes

        // favourites
        if showFavoritesOnly {
            list = list.filter { favoriteIds.contains($0.id) }
        }

        // level
        if selectedLevel != "All" {
            list = list.filter { $0.level == selectedLevel }
        }

        // ✅ city
        if selectedCity != "All" {
            list = list.filter { $0.location == selectedCity }
        }

        // ✅ trainer
        if selectedTrainer != "All" {
            list = list.filter { $0.instructorName == selectedTrainer }
        }

        // search
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            let q = query.lowercased()
            list = list.filter { c in
                c.title.lowercased().contains(q)
                || c.level.lowercased().contains(q)
                || c.location.lowercased().contains(q)
                || c.instructorName.lowercased().contains(q)
            }
        }

        return list
    }

    // ✅ Show result count for teacher
    private var resultsCountText: String {
        if viewModel.isLoading { return "Loading..." }
        if viewModel.classes.isEmpty { return "0 results" }
        let count = filteredClasses.count
        return "\(count) result" + (count == 1 ? "" : "s")
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
                GeometryReader { geo in
                    Image("HomeBackground")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .blur(radius: 3)
                        .opacity(0.6)
                }
                .ignoresSafeArea()

                Color.black.opacity(0.35).ignoresSafeArea()

                List {

                    // ✅ TOP SECTION (NO search bar here now)
                    Section {
                        loginRow
                            .listRowBackground(Color.clear)

                        heroHeader
                            .listRowBackground(Color.clear)

                        statsRow
                            .listRowBackground(Color.clear)
                    }

                    // Loading state
                    if viewModel.isLoading {
                        Section {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .listRowBackground(Color.clear)

                            Text("Loading classes...")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                                .listRowBackground(Color.clear)
                        }
                    } else {

                        // ✅ Filters section (Search moved here + new filters)
                        Section {

                            // ✅ Search bar (NOT top)
                            inPageSearchRow
                                .listRowBackground(Color.clear)

                            // ✅ Result count + clear button
                            HStack {
                                Text(resultsCountText)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.9))

                                Spacer()

                                if hasActiveFilters {
                                    Button("Reset") {
                                        resetAllFilters()
                                    }
                                    .font(.caption)
                                    .padding(.vertical, 5)
                                    .padding(.horizontal, 10)
                                    .background(Capsule().fill(Color.white.opacity(0.95)))
                                    .foregroundColor(.blue)
                                }
                            }
                            .listRowBackground(Color.clear)

                            // ✅ Level
                            levelFilterRow
                                .listRowBackground(Color.clear)

                            // ✅ NEW City
                            cityFilterRow
                                .listRowBackground(Color.clear)

                            // ✅ NEW Trainer
                            trainerFilterRow
                                .listRowBackground(Color.clear)

                            // Favourites button
                            HStack {
                                Spacer()
                                Button {
                                    showFavoritesOnly.toggle()
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                                        Text("Favourites").font(.caption)
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(showFavoritesOnly ? Color.red.opacity(0.2)
                                                                   : Color.white.opacity(0.92))
                                    )
                                    .foregroundColor(showFavoritesOnly ? .red : .blue)
                                }
                            }
                            .listRowBackground(Color.clear)
                        }

                        // Classes
                        Section(showFavoritesOnly ? "Favourite Classes" : "Available Classes") {

                            if viewModel.classes.isEmpty {
                                VStack(spacing: 10) {
                                    Text("No classes yet")
                                        .font(.headline)
                                    Text("If you use PocketBase on your Mac, fix the server URL (Simulator cannot use 127.0.0.1).")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, 16)
                                .frame(maxWidth: .infinity)
                                .listRowBackground(Color.clear)

                            } else if filteredClasses.isEmpty {
                                VStack(spacing: 12) {
                                    Text("No classes found").font(.headline)
                                    Text("Try another filter or reset.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)

                                    Button {
                                        resetAllFilters()
                                    } label: {
                                        Text("Show all classes")
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(Color.orange)
                                            .foregroundColor(.white)
                                            .clipShape(RoundedRectangle(cornerRadius: 14))
                                    }
                                    .padding(.horizontal, 40)
                                }
                                .padding(.vertical, 16)
                                .listRowBackground(Color.clear)

                            } else {
                                ForEach(filteredClasses) { c in
                                    NavigationLink {
                                        ClassDetailsView(danceClass: c)
                                    } label: {
                                        classRow(for: c)
                                    }
                                    .listRowBackground(Color.clear)
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)

                heroOverlay
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
        }
        // ✅ Keep iOS searchable too (teacher likes it)
        .searchable(text: $searchText, prompt: "Search classes")
        .task { await viewModel.load() }
        .sheet(isPresented: $showAuthSheet) {
            AuthView { showAuthSheet = false }
        }
    }

    // MARK: - Helpers
    private var hasActiveFilters: Bool {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return showFavoritesOnly
        || selectedLevel != "All"
        || selectedCity != "All"
        || selectedTrainer != "All"
        || !q.isEmpty
    }

    private func resetAllFilters() {
        showFavoritesOnly = false
        selectedLevel = "All"
        selectedCity = "All"
        selectedTrainer = "All"
        searchText = ""
    }

    // MARK: - In-page search row (now inside Filters section)
    private var inPageSearchRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search by title, level, location, instructor…", text: $searchText)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.25), lineWidth: 1)
        )
    }

    // MARK: - Login row
    private var loginRow: some View {
        HStack {
            if session.isLoggedIn {
                let displayName: String = {
                    if let name = SessionStore.shared.fullName,
                       !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        return name
                    }
                    guard let email = session.email?.trimmingCharacters(in: .whitespacesAndNewlines),
                          !email.isEmpty else { return "Dancer" }
                    let raw = email.split(separator: "@").first ?? Substring(email)
                    let cleaned = raw.replacingOccurrences(of: ".", with: " ")
                        .replacingOccurrences(of: "_", with: " ")
                    let words = cleaned.split(separator: " ")
                    let cap = words.map { w in
                        let lower = w.lowercased()
                        return lower.prefix(1).uppercased() + lower.dropFirst()
                    }.joined(separator: " ")
                    return cap.isEmpty ? "Dancer" : cap
                }()

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back, \(displayName)!")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("You can book and manage your classes.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                Button("Logout") { session.logout() }
                    .font(.caption)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(Capsule().fill(Color.white.opacity(0.9)))
                    .foregroundColor(.red)

            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome to DanceStudio")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    Text("You can explore classes without logging in.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                HStack(spacing: 8) {
                    Button("Login") { showAuthSheet = true }
                        .font(.caption)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(Capsule().fill(Color.white.opacity(0.95)))
                        .foregroundColor(.blue)

                    Button("Sign Up") { showAuthSheet = true }
                        .font(.caption)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(Capsule().fill(Color.orange))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Hero header
    private var heroHeader: some View {
        VStack(spacing: 16) {
            Text("Revolution in the dance world")
                .font(.caption)
                .padding(.vertical, 6)
                .padding(.horizontal, 14)
                .background(Capsule().fill(Color.orange))
                .foregroundColor(.white)

            HStack(spacing: 0) {
                Text("Dance")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                Text("Link")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.orange)
            }

            Text("A platform connecting dancers, trainers, and studios. Find your style, book classes, and grow with the community.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.9))
                .padding(.horizontal, 8)
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
        .padding(.horizontal, 12)
    }

    // MARK: - Stats
    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(number: "500+", label: "Dance studios")
            statCard(number: "1200+", label: "Professional trainers")
            statCard(number: "15k+", label: "Active dancers")
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 12)
    }

    private func statCard(number: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(number).font(.headline).foregroundColor(.orange)
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.12)))
    }

    // MARK: - Class row
    private func classRow(for c: DanceClass) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle()
                .fill(levelColor(for: c.level))
                .frame(width: 4)
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 6) {
                Text(c.title)
                    .font(.title3)
                    .bold()

                HStack(spacing: 6) {
                    Text(c.level)
                        .font(.caption2)
                        .padding(.vertical, 3)
                        .padding(.horizontal, 8)
                        .background(levelColor(for: c.level).opacity(0.15))
                        .foregroundColor(levelColor(for: c.level))
                        .clipShape(Capsule())

                    Text("• \(c.location)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    Label(c.instructorName, systemImage: "person.fill")
                    Label("₸\(c.price)", systemImage: "tenge.sign")
                    Label("Cap \(c.capacity)", systemImage: "person.3.fill")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer()

            Button { toggleFavorite(for: c.id) } label: {
                Image(systemName: isFavorite(c.id) ? "heart.fill" : "heart")
                    .font(.title2)
                    .foregroundColor(isFavorite(c.id) ? .red : .gray)
                    .padding(6)
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.92))
                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
        .padding(.vertical, 4)
    }

    private func levelColor(for level: String) -> Color {
        switch level {
        case "Beginner": return .green
        case "Intermediate": return .orange
        case "Advanced": return .purple
        default: return .blue
        }
    }

    // MARK: - Filters
    private var levelFilterRow: some View {
        chipRow(title: "Level", items: levels, selection: $selectedLevel)
    }

    private var cityFilterRow: some View {
        chipRow(title: "City", items: cities, selection: $selectedCity)
    }

    private var trainerFilterRow: some View {
        chipRow(title: "Trainer", items: trainers, selection: $selectedTrainer)
    }

    private func chipRow(title: String, items: [String], selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        Button { selection.wrappedValue = item } label: {
                            Text(item)
                                .font(.caption)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(selection.wrappedValue == item ? Color.white : Color.white.opacity(0.7))
                                .foregroundColor(selection.wrappedValue == item ? .blue : .primary)
                                .clipShape(Capsule())
                                .shadow(
                                    color: selection.wrappedValue == item ? .black.opacity(0.12) : .clear,
                                    radius: 4, x: 0, y: 2
                                )
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - Favourites (String IDs)
    private func isFavorite(_ id: String) -> Bool { favoriteIds.contains(id) }
    private func toggleFavorite(for id: String) {
        if favoriteIds.contains(id) { favoriteIds.remove(id) }
        else { favoriteIds.insert(id) }
    }

    // MARK: - Hero overlay
    @ViewBuilder
    private var heroOverlay: some View {
        if let tab = activeHeroOverlay {
            ZStack {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation { activeHeroOverlay = nil } }

                VStack(spacing: 0) {
                    HStack {
                        Text(overlayTitle(for: tab)).font(.headline)
                        Spacer()
                        Button { withAnimation { activeHeroOverlay = nil } } label: {
                            Image(systemName: "xmark").font(.subheadline).padding(6)
                        }
                    }
                    .padding()
                    .background(Color.orange.opacity(0.9))
                    .foregroundColor(.white)

                    Divider()

                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            switch tab {
                            case .classes:
                                ForEach(directoryClasses, id: \.self) {
                                    Text("• \($0)").font(.subheadline)
                                }
                            case .trainers:
                                ForEach(directoryTrainers, id: \.self) {
                                    Text("• \($0)").font(.subheadline)
                                }
                            case .studios:
                                ForEach(directoryStudios, id: \.name) { studio in
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(studio.name).font(.subheadline).bold()
                                        Text(studio.city).font(.caption).foregroundColor(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .padding()
                    }
                }
                .frame(maxWidth: 360, maxHeight: 480)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(radius: 20)
                .padding()
            }
            .transition(.opacity)
        }
    }

    private func overlayTitle(for tab: HeroTab) -> String {
        switch tab {
        case .classes: return "Start Dancing"
        case .trainers: return "Our Trainers"
        case .studios: return "Our Studios"
        }
    }
}
