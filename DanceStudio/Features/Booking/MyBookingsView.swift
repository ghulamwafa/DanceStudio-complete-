// DanceStudio/Features/Booking/MyBookingsView.swift

import SwiftUI

struct MyBookingsView: View {
    @ObservedObject private var store = BookingStore.shared

    @State private var bookingToCancel: Booking?
    @State private var showCancelAlert: Bool = false

    var body: some View {
        NavigationStack {
            Group {
                if store.bookings.isEmpty {
                    emptyState
                } else {
                    bookingsList
                }
            }
            .navigationTitle("My Bookings")
        }
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 42))
                .foregroundColor(.blue.opacity(0.85))

            Text("No bookings yet")
                .font(.headline)

            Text("Go to Home, choose a class, pick a time, and confirm your booking.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Bookings list

    private var bookingsList: some View {
        List {
            Section("Upcoming & past bookings") {
                ForEach(sortedBookings) { b in
                    bookingRow(for: b)
                        .listRowBackground(Color.clear)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.15),
                    Color.purple.opacity(0.10),
                    Color.cyan.opacity(0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .alert("Cancel this booking?",
               isPresented: $showCancelAlert,
               presenting: bookingToCancel) { booking in
            Button("Keep", role: .cancel) {}

            Button("Cancel booking", role: .destructive) {
                BookingStore.shared.cancel(bookingId: booking.id)
            }
        } message: { booking in
            Text("This will cancel your booking for \(booking.classTitle) on \(booking.dateTime).")
        }
    }

    // ✅ Teacher-friendly sorting: pending -> confirmed -> rejected -> canceled
    private var sortedBookings: [Booking] {
        store.bookings.sorted { a, b in
            let ra = statusRank(normalizeStatus(a.status))
            let rb = statusRank(normalizeStatus(b.status))
            if ra != rb { return ra < rb }
            return a.id > b.id // newest first if same status
        }
    }

    private func statusRank(_ status: String) -> Int {
        switch status {
        case "pending": return 0
        case "confirmed": return 1
        case "rejected": return 2
        case "canceled": return 3
        default: return 4
        }
    }

    // MARK: - Single booking row

    private func bookingRow(for b: Booking) -> some View {
        let normalizedStatus = normalizeStatus(b.status)

        return VStack(alignment: .leading, spacing: 10) {

            HStack(alignment: .top, spacing: 12) {
                // Leading icon
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(iconBackground(for: normalizedStatus))
                    Image(systemName: iconName(for: normalizedStatus))
                        .font(.title2)
                        .foregroundColor(iconColor(for: normalizedStatus))
                }
                .frame(width: 54, height: 54)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(b.classTitle)
                            .font(.headline)

                        Spacer()

                        // ✅ Booking ID (teacher likes)
                        Text("#\(b.id)")
                            .font(.caption2)
                            .padding(.vertical, 3)
                            .padding(.horizontal, 8)
                            .background(Color.black.opacity(0.06))
                            .clipShape(Capsule())
                            .foregroundStyle(.secondary)
                    }

                    Text(b.dateTime)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("Status: \(prettyStatusText(normalizedStatus))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            HStack(spacing: 8) {
                // Status chip
                statusChip(for: normalizedStatus)

                Spacer()

                // Cancel button (only if pending or confirmed)
                if canCancel(status: normalizedStatus) {
                    Button {
                        bookingToCancel = b
                        showCancelAlert = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark.circle")
                            Text("Cancel")
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.96))
                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
        .padding(.vertical, 4)
    }

    // MARK: - Status logic (safe)

    private func normalizeStatus(_ raw: String) -> String {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if s == "cancelled" || s == "canceled" || s == "cancel" { return "canceled" }
        if s == "approved" { return "confirmed" }
        if s == "declined" { return "rejected" }
        if s == "waiting" || s == "requested" { return "pending" }

        if s.isEmpty { return "pending" }
        return s
    }

    private func canCancel(status: String) -> Bool {
        // cancel only when it still makes sense
        return status == "pending" || status == "confirmed"
    }

    private func prettyStatusText(_ status: String) -> String {
        switch status {
        case "pending": return "Pending (waiting admin)"
        case "confirmed": return "Confirmed"
        case "rejected": return "Rejected"
        case "canceled": return "Canceled"
        default: return status.capitalized
        }
    }

    // MARK: - Chips

    private func statusChip(for status: String) -> some View {
        let text = prettyStatusText(status)

        let (bg, fg): (Color, Color) = {
            switch status {
            case "confirmed":
                return (Color.green.opacity(0.18), Color.green)
            case "pending":
                return (Color.orange.opacity(0.18), Color.orange)
            case "rejected":
                return (Color.red.opacity(0.16), Color.red)
            case "canceled":
                return (Color.gray.opacity(0.20), Color.gray)
            default:
                return (Color.blue.opacity(0.15), Color.blue)
            }
        }()

        return Text(text)
            .font(.caption2)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(bg)
            .foregroundStyle(fg)
            .clipShape(Capsule())
    }

    // MARK: - Icon style

    private func iconName(for status: String) -> String {
        switch status {
        case "confirmed": return "checkmark.seal.fill"
        case "pending": return "clock.fill"
        case "rejected": return "xmark.seal.fill"
        case "canceled": return "minus.circle.fill"
        default: return "figure.dance"
        }
    }

    private func iconBackground(for status: String) -> Color {
        switch status {
        case "confirmed": return Color.green.opacity(0.15)
        case "pending": return Color.orange.opacity(0.15)
        case "rejected": return Color.red.opacity(0.13)
        case "canceled": return Color.gray.opacity(0.15)
        default: return Color.blue.opacity(0.15)
        }
    }

    private func iconColor(for status: String) -> Color {
        switch status {
        case "confirmed": return .green
        case "pending": return .orange
        case "rejected": return .red
        case "canceled": return .gray
        default: return .blue
        }
    }
}
