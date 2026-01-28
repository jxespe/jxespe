//
//  ContentView.swift
//  CampusFacilityRecords
//
//  Created by RM207 on 1/28/26.
//

import SwiftUI

// Picker options
enum FacilityType: String, CaseIterable, Identifiable {
    case library = "Library"
    case gym = "Gym"
    case laboratory = "Laboratory"
    case classroom = "Classroom"
    case cafeteria = "Cafeteria"

    var id: String { rawValue }
}

// Model
struct FacilityRecord: Identifiable, Equatable {
    let id: UUID
    var name: String
    var durationMinutes: Int
    var type: FacilityType
    var date: Date

    init(id: UUID = UUID(),
         name: String,
         durationMinutes: Int,
         type: FacilityType,
         date: Date) {
        self.id = id
        self.name = name
        self.durationMinutes = durationMinutes
        self.type = type
        self.date = date
    }
}

// Data store
final class FacilityStore: ObservableObject {
    @Published var records: [FacilityRecord] = [
        FacilityRecord(name: "Main Library",
                       durationMinutes: 90,
                       type: .library,
                       date: Date().addingTimeInterval(-3600)),
        FacilityRecord(name: "Wellness Gym",
                       durationMinutes: 45,
                       type: .gym,
                       date: Date().addingTimeInterval(-7200))
    ]
}

// Main/List Screen
struct ContentView: View {
    @StateObject private var store = FacilityStore()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                if store.records.isEmpty {
                    emptyState
                } else {
                    recordsList
                }
            }
            .navigationTitle("Facility Records")
            .toolbar {
                NavigationLink {
                    AddEditView(store: store)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
        }
    }

    private var recordsList: some View {
        List {
            ForEach(store.records) { record in
                NavigationLink {
                    DetailView(store: store, recordID: record.id)
                } label: {
                    FacilityCard(record: record)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .onDelete { indexSet in
                store.records.remove(atOffsets: indexSet)
            }
        }
        .listStyle(.plain)
        .padding(.horizontal, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("No records yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Add your first facility record to get started.")
                .font(.subheadline)
                .foregroundColor(.secondary)

            NavigationLink {
                AddEditView(store: store)
            } label: {
                Label("Add Record", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
        .padding(.horizontal, 24)
    }
}

// Detail Screen
struct DetailView: View {
    @ObservedObject var store: FacilityStore
    let recordID: UUID

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false

    private var record: FacilityRecord? {
        store.records.first { $0.id == recordID }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if let record {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        FacilityCard(record: record)

                        detailRow(title: "Duration",
                                  value: "\(record.durationMinutes) minutes")
                        detailRow(title: "Type", value: record.type.rawValue)
                        detailRow(title: "Date",
                                  value: record.date.formatted(
                                    date: .abbreviated,
                                    time: .shortened
                                  ))

                        HStack(spacing: 12) {
                            NavigationLink {
                                AddEditView(store: store, recordToEdit: record)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(PrimaryButtonStyle())

                            Button(role: .destructive) {
                                showDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(DestructiveButtonStyle())
                        }
                    }
                    .padding()
                }
            } else {
                Text("Record not found.")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Record Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete this record?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteRecord()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private func detailRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
    }

    private func deleteRecord() {
        guard let index = store.records.firstIndex(where: { $0.id == recordID }) else { return }
        store.records.remove(at: index)
        dismiss()
    }
}

// Add/Edit Screen
struct AddEditView: View {
    @ObservedObject var store: FacilityStore
    var recordToEdit: FacilityRecord? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var durationText: String
    @State private var type: FacilityType
    @State private var date: Date
    @State private var showValidationAlert = false

    init(store: FacilityStore, recordToEdit: FacilityRecord? = nil) {
        self.store = store
        self.recordToEdit = recordToEdit
        _name = State(initialValue: recordToEdit?.name ?? "")
        if let duration = recordToEdit?.durationMinutes {
            _durationText = State(initialValue: String(duration))
        } else {
            _durationText = State(initialValue: "")
        }
        _type = State(initialValue: recordToEdit?.type ?? .library)
        _date = State(initialValue: recordToEdit?.date ?? Date())
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var durationValue: Int? {
        Int(durationText)
    }

    private var isValid: Bool {
        !trimmedName.isEmpty && (durationValue ?? 0) > 0
    }

    var body: some View {
        Form {
            Section(header: Text("Facility Information")) {
                TextField("Facility Name", text: $name)
                    .textInputAutocapitalization(.words)

                TextField("Duration (minutes)", text: $durationText)
                    .keyboardType(.numberPad)

                Picker("Facility Type", selection: $type) {
                    ForEach(FacilityType.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker("Date Used",
                           selection: $date,
                           displayedComponents: [.date, .hourAndMinute])
            }

            if !isValid {
                Text("Please enter a name and a valid duration.")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Section {
                Button(recordToEdit == nil ? "Save Record" : "Update Record") {
                    if isValid {
                        saveRecord()
                    } else {
                        showValidationAlert = true
                    }
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .navigationTitle(recordToEdit == nil ? "Add Record" : "Edit Record")
        .alert("Missing Information", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please fill in all required fields before saving.")
        }
    }

    private func saveRecord() {
        guard let durationValue, durationValue > 0 else { return }

        let updatedRecord = FacilityRecord(
            id: recordToEdit?.id ?? UUID(),
            name: trimmedName,
            durationMinutes: durationValue,
            type: type,
            date: date
        )

        if let recordToEdit,
           let index = store.records.firstIndex(where: { $0.id == recordToEdit.id }) {
            store.records[index] = updatedRecord
        } else {
            store.records.append(updatedRecord)
        }

        dismiss()
    }
}

// Card view
struct FacilityCard: View {
    let record: FacilityRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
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

            Text("\(record.durationMinutes) minutes")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(record.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
        .padding(.vertical, 4)
    }
}

// Button styles
struct PrimaryButtonStyle: ButtonStyle {
    var background: Color = .blue

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.vertical, 12)
            .background(background.opacity(configuration.isPressed ? 0.8 : 1.0))
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.15),
                    radius: configuration.isPressed ? 1 : 4,
                    x: 0,
                    y: 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.vertical, 12)
            .background(Color.red.opacity(configuration.isPressed ? 0.8 : 1.0))
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.15),
                    radius: configuration.isPressed ? 1 : 4,
                    x: 0,
                    y: 2)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}
