import SwiftUI

struct AdminPanelView: View {
    let onLogout: () -> Void   // ✅ keep this

    @ObservedObject private var classStore = AdminClassStore.shared
    @ObservedObject private var timeStore = TimeSlotStore.shared
    @ObservedObject private var instructorStore = InstructorStore.shared
    @ObservedObject private var bookingStore = BookingStore.shared

    @State private var showAddClass = false
    @State private var showAddInstructor = false
    @State private var selectedClass: DanceClass?

    var body: some View {
        List {

            // ✅ Booking Requests (Admin Approval) — replaces Payments
            Section("Booking Requests (Pending)") {
                let pending = bookingStore.bookings.filter { b in
                    b.status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "pending"
                }

                if pending.isEmpty {
                    Text("No pending requests.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(pending) { b in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(b.classTitle)
                                    .font(.headline)
                                Spacer()
                                Text("#\(b.id)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Text(b.dateTime)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack {
                                Text("Status: \(b.status.capitalized)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)

                                Spacer()
                            }

                            HStack(spacing: 10) {
                                Button {
                                    bookingStore.confirm(bookingId: b.id)
                                } label: {
                                    Text("Confirm")
                                }
                                .buttonStyle(.borderedProminent)

                                Button(role: .destructive) {
                                    bookingStore.reject(bookingId: b.id)
                                } label: {
                                    Text("Reject")
                                }
                                .buttonStyle(.bordered)

                                Spacer()

                                Button(role: .destructive) {
                                    bookingStore.delete(bookingId: b.id)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 4)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }

            // ✅ Optional: show Approved / Rejected history (teacher likes it)
            Section("Requests History") {
                let history = bookingStore.bookings.filter { b in
                    let s = b.status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                    return s == "confirmed" || s == "rejected" || s == "canceled" || s == "cancelled"
                }

                if history.isEmpty {
                    Text("No history yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(history) { b in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(b.classTitle).font(.headline)
                                Spacer()
                                Text(b.status.capitalized)
                                    .font(.caption2)
                                    .padding(.vertical, 3)
                                    .padding(.horizontal, 8)
                                    .background(statusColor(b.status).opacity(0.15))
                                    .foregroundStyle(statusColor(b.status))
                                    .clipShape(Capsule())
                            }

                            Text(b.dateTime)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack {
                                Spacer()
                                Button(role: .destructive) {
                                    bookingStore.delete(bookingId: b.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                        .font(.caption)
                                }
                                .buttonStyle(.bordered)
                            }
                            .padding(.top, 4)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }

            // ✅ Trainers
            Section("Trainers / Instructors") {
                ForEach(instructorStore.instructors) { t in
                    NavigationLink {
                        EditInstructorView(instructor: t)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(t.name).font(.headline)
                            Text(t.isIndependent ? "Independent" : "Studio-employed")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { indexSet in
                    for i in indexSet {
                        instructorStore.delete(id: instructorStore.instructors[i].id)
                    }
                }

                Button {
                    showAddInstructor = true
                } label: {
                    Label("Add Trainer", systemImage: "plus")
                }
            }

            // ✅ Classes (tap -> edit)
            Section("Classes") {
                ForEach(classStore.classes) { c in
                    VStack(alignment: .leading, spacing: 6) {

                        NavigationLink {
                            EditClassView(danceClass: c)
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(c.title).font(.headline)
                                Text("\(c.level) • \(c.location) • \(c.instructorName)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Button {
                            selectedClass = c
                        } label: {
                            Text(selectedClass?.id == c.id ? "✅ Selected for Time Slots" : "Select for Time Slots")
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { indexSet in
                    for i in indexSet {
                        classStore.delete(id: classStore.classes[i].id)
                    }
                }

                Button {
                    showAddClass = true
                } label: {
                    Label("Add New Class", systemImage: "plus")
                }
            }

            // ✅ Time slots for selected class (String id)
            if let selectedClass {
                Section("Time Slots: \(selectedClass.title)") {
                    ForEach(timeStore.slots(for: selectedClass.id), id: \.self) { t in
                        HStack {
                            NavigationLink {
                                EditTimeSlotView(classId: selectedClass.id, oldText: t)
                            } label: {
                                Text(t)
                            }

                            Spacer()

                            Button(role: .destructive) {
                                timeStore.removeSlot(classId: selectedClass.id, timeText: t)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    NavigationLink {
                        AddTimeSlotView(classId: selectedClass.id)
                    } label: {
                        Label("Add Time Slot", systemImage: "clock.badge.plus")
                    }
                }
            }

            // ✅ Students (delete)
            Section("Students") {
                let students = UserStore.shared.studentsOnly()
                if students.isEmpty {
                    Text("No students yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(students) { u in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(u.name).font(.headline)
                            Text("\(u.email) • \(u.danceLevel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if !u.interests.isEmpty {
                                Text("Interests: \(u.interests.joined(separator: ", "))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        for i in indexSet {
                            UserStore.shared.deleteUser(id: students[i].id)
                        }
                    }
                }
            }
        }
        .navigationTitle("Admin Panel")
        .toolbar {   // ✅ Logout
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Logout") {
                    onLogout()
                }
            }
        }
        .sheet(isPresented: $showAddClass) {
            AddClassView()
        }
        .sheet(isPresented: $showAddInstructor) {
            AddInstructorView()
        }
    }

    private func statusColor(_ status: String) -> Color {
        switch status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "confirmed": return .green
        case "rejected": return .red
        case "canceled", "cancelled": return .gray
        case "pending": return .orange
        default: return .blue
        }
    }
}
