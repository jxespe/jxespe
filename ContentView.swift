//
//  ContentView.swift
//  StudentFacilityRecords
//
//  Created by RM207 on 1/28/26.
//

import SwiftUI

enum FacilityType: String, CaseIterable, Identifiable {
    case library = "Library"
    case gym = "Gym"
    case laboratory = "Laboratory"
    case classroom = "Classroom"

    var id: String { rawValue }
}

struct FacilityRecord: Identifiable, Equatable {
    let id: UUID
    var name: String
    var purpose: String
    var durationMinutes: Int
    var type: FacilityType
    var date: Date

    init(
        id: UUID = UUID(),
        name: String,
        purpose: String,
        durationMinutes: Int,
        type: FacilityType,
        date: Date
    ) {
        self.id = id
        self.name = name
        self.purpose = purpose
        self.durationMinutes = durationMinutes
        self.type = type
        self.date = date
    }
}

final class FacilityStore: ObservableObject {
    @Published var records: [FacilityRecord] = [
        FacilityRecord(
            name: "Main Library",
            purpose: "Research for biology",
            durationMinutes: 90,
            type: .library,
            date: Date()
        ),
        FacilityRecord(
            name: "South Gym",
            purpose: "Strength training session",
            durationMinutes: 60,
            type: .gym,
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        )
    ]

    func add(record: FacilityRecord) {
        records.insert(record, at: 0)
    }

    func update(record: FacilityRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[index] = record
    }

    func delete(at offsets: IndexSet) {
        records.remove(atOffsets: offsets)
    }

    func delete(id: UUID) {
        records.removeAll { $0.id == id }
    }
}

struct ContentView: View {
    @StateObject private var store = FacilityStore()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                if store.records.isEmpty {
                    EmptyStateView()
                        .padding(.horizontal, 24)
                } else {
                    List {
                        ForEach(store.records) { record in
                            NavigationLink {
                                DetailView(recordID: record.id, store: store)
                            } label: {
                                RecordRowView(record: record)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: store.delete)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Facility Usage")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AddEditView(store: store)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .accessibilityLabel("Add record")
                }
            }
        }
    }
}

struct RecordRowView: View {
    let record: FacilityRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(record.name)
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                Text(record.type.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.15))
                    .cornerRadius(8)
            }

            Text(record.purpose)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)

            HStack {
                Label("\(record.durationMinutes) min", systemImage: "clock")
                Spacer()
                Text(record.date, style: .date)
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        .padding(.vertical, 6)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(.blue)

            Text("No facility records yet")
                .font(.headline)

            Text("Tap the + button to add your first record.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 4)
    }
}

struct DetailView: View {
    let recordID: UUID
    @ObservedObject var store: FacilityStore

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false

    private var record: FacilityRecord? {
        store.records.first(where: { $0.id == recordID })
    }

    var body: some View {
        ScrollView {
            if let record = record {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(record.name)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(record.purpose)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }

                    VStack(spacing: 14) {
                        DetailRowView(
                            title: "Facility Type",
                            value: record.type.rawValue,
                            icon: "building.2"
                        )
                        DetailRowView(
                            title: "Duration",
                            value: "\(record.durationMinutes) minutes",
                            icon: "clock"
                        )
                        DetailRowView(
                            title: "Date Used",
                            value: record.date.formatted(date: .long, time: .omitted),
                            icon: "calendar"
                        )
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .cornerRadius(14)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 4)

                    Button("Delete Record") {
                        showDeleteConfirmation = true
                    }
                    .buttonStyle(FilledButtonStyle(tint: .red))
                }
                .padding(20)
            } else {
                Text("Record not found.")
                    .font(.headline)
                    .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Record Details")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let record = record {
                    NavigationLink("Edit") {
                        AddEditView(store: store, recordToEdit: record)
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete this record?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                store.delete(id: recordID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct DetailRowView: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .foregroundColor(.primary)
            }

            Spacer()
        }
    }
}

struct AddEditView: View {
    @ObservedObject var store: FacilityStore
    var recordToEdit: FacilityRecord? = nil

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var purpose = ""
    @State private var duration = ""
    @State private var type: FacilityType = .library
    @State private var date = Date()
    @State private var showValidationMessage = false

    private var isEditing: Bool {
        recordToEdit != nil
    }

    private var isValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPurpose = purpose.trimmingCharacters(in: .whitespacesAndNewlines)
        let durationValue = Int(duration) ?? 0
        return !trimmedName.isEmpty && !trimmedPurpose.isEmpty && durationValue > 0
    }

    var body: some View {
        Form {
            Section(header: Text("Facility Information")) {
                TextField("Facility Name (required)", text: $name)
                TextField("Purpose (required)", text: $purpose)

                TextField("Duration in minutes (required)", text: $duration)
                    .keyboardType(.numberPad)

                Picker("Facility Type", selection: $type) {
                    ForEach(FacilityType.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker("Date Used", selection: $date, displayedComponents: .date)
            }

            Section {
                Button(isEditing ? "Update Record" : "Save Record") {
                    saveRecord()
                }
                .buttonStyle(FilledButtonStyle(tint: .blue))

                if showValidationMessage && !isValid {
                    Text("Please complete all required fields.")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.top, 4)
                }
            }
        }
        .navigationTitle(isEditing ? "Edit Record" : "Add Record")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
        .onAppear {
            if let record = recordToEdit {
                name = record.name
                purpose = record.purpose
                duration = "\(record.durationMinutes)"
                type = record.type
                date = record.date
            }
        }
    }

    private func saveRecord() {
        showValidationMessage = true
        guard isValid, let durationValue = Int(duration) else { return }

        let cleanedRecord = FacilityRecord(
            id: recordToEdit?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            purpose: purpose.trimmingCharacters(in: .whitespacesAndNewlines),
            durationMinutes: durationValue,
            type: type,
            date: date
        )

        if isEditing {
            store.update(record: cleanedRecord)
        } else {
            store.add(record: cleanedRecord)
        }

        dismiss()
    }
}

struct FilledButtonStyle: ButtonStyle {
    var tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(tint.opacity(configuration.isPressed ? 0.7 : 1))
            .foregroundColor(.white)
            .cornerRadius(10)
    }
}

#Preview {
    ContentView()
}
