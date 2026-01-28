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
    var id: UUID
    var name: String
    var durationMinutes: Int
    var type: FacilityType
    var date: Date
    var purpose: String

    init(
        id: UUID = UUID(),
        name: String,
        durationMinutes: Int,
        type: FacilityType,
        date: Date,
        purpose: String = ""
    ) {
        self.id = id
        self.name = name
        self.durationMinutes = durationMinutes
        self.type = type
        self.date = date
        self.purpose = purpose
    }
}

final class FacilityStore: ObservableObject {
    @Published var records: [FacilityRecord] = []

    func add(_ record: FacilityRecord) {
        records.append(record)
    }

    func update(_ record: FacilityRecord) {
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        records[index] = record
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
                    EmptyStateView(store: store)
                } else {
                    List {
                        ForEach(store.records) { record in
                            NavigationLink {
                                DetailView(recordID: record.id, store: store)
                            } label: {
                                FacilityCardView(record: record)
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { offsets in
                            store.records.remove(atOffsets: offsets)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Facility Records")
            .toolbar {
                NavigationLink {
                    AddEditView(store: store)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

private struct EmptyStateView: View {
    @ObservedObject var store: FacilityStore

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "building.2.crop.circle")
                .font(.system(size: 48, weight: .semibold))
                .foregroundColor(.blue)

            Text("No facility records yet.")
                .font(.headline)

            Text("Tap below to add your first facility usage record.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            NavigationLink {
                AddEditView(store: store)
            } label: {
                Text("Add Record")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 4)
        }
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
        .padding()
    }
}

private struct FacilityCardView: View {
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
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Color.blue.opacity(0.12))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
            }

            Text(record.purpose.isEmpty ? "No purpose specified" : record.purpose)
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
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        .padding(.vertical, 6)
    }
}

struct DetailView: View {
    let recordID: UUID
    @ObservedObject var store: FacilityStore

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false

    private var record: FacilityRecord? {
        store.records.first(where: { $0.id == recordID })
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                if let record {
                    VStack(alignment: .leading, spacing: 16) {
                        FacilityCardView(record: record)

                        VStack(alignment: .leading, spacing: 12) {
                            DetailRow(label: "Facility", value: record.name)
                            DetailRow(label: "Type", value: record.type.rawValue)
                            DetailRow(label: "Duration", value: "\(record.durationMinutes) minutes")
                            DetailRow(label: "Date", value: record.date.formatted(date: .abbreviated, time: .omitted))

                            if !record.purpose.isEmpty {
                                DetailRow(label: "Purpose", value: record.purpose)
                            }
                        }
                        .padding(16)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)

                        NavigationLink {
                            AddEditView(store: store, recordToEdit: record)
                        } label: {
                            Text("Edit Record")
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {
                            Text("Delete Record")
                        }
                        .buttonStyle(DestructiveButtonStyle())
                    }
                    .padding()
                } else {
                    Text("Record not found.")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
        .navigationTitle("Record Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Record?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.delete(id: recordID)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone.")
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

struct AddEditView: View {
    @ObservedObject var store: FacilityStore
    var recordToEdit: FacilityRecord? = nil

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var duration = ""
    @State private var type: FacilityType = .library
    @State private var date = Date()
    @State private var purpose = ""
    @State private var showValidationAlert = false
    @State private var validationMessage = ""

    private var isEditMode: Bool {
        recordToEdit != nil
    }

    private var durationValue: Int? {
        Int(duration)
    }

    var body: some View {
        Form {
            Section(header: Text("Facility Information")) {
                TextField("Facility Name", text: $name)
                    .textInputAutocapitalization(.words)

                TextField("Purpose (optional)", text: $purpose)
                    .textInputAutocapitalization(.sentences)

                TextField("Duration in minutes", text: $duration)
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
                Button(isEditMode ? "Update Record" : "Save Record") {
                    saveRecord()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .navigationTitle(isEditMode ? "Edit Record" : "Add Record")
        .onAppear(perform: loadData)
        .alert("Check your input", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(validationMessage)
        }
    }

    private func loadData() {
        guard let record = recordToEdit else { return }
        name = record.name
        duration = "\(record.durationMinutes)"
        type = record.type
        date = record.date
        purpose = record.purpose
    }

    private func saveRecord() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPurpose = purpose.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            validationMessage = "Facility name is required."
            showValidationAlert = true
            return
        }

        guard let minutes = durationValue, minutes > 0 else {
            validationMessage = "Please enter a valid duration in minutes."
            showValidationAlert = true
            return
        }

        let record = FacilityRecord(
            id: recordToEdit?.id ?? UUID(),
            name: trimmedName,
            durationMinutes: minutes,
            type: type,
            date: date,
            purpose: trimmedPurpose
        )

        if isEditMode {
            store.update(record)
        } else {
            store.add(record)
        }

        dismiss()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isEnabled ? Color.blue : Color.gray.opacity(0.6))
            .foregroundColor(.white)
            .cornerRadius(10)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.red.opacity(configuration.isPressed ? 0.7 : 0.9))
            .foregroundColor(.white)
            .cornerRadius(10)
    }
}

#Preview {
    ContentView()
}
