import SwiftUI

struct ChecklistView: View {
    @ObservedObject var model: ChecklistModel
    @State private var newItemText = ""
    @State private var showingImportDialog = false
    @State private var showingExportDialog = false
    @State private var editingItemIndex: Int? = nil
    @State private var editText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            
            if model.isLoading {
                loadingView
            } else {
                checklistView
            }
            
            Divider()
            footerView
        }
        .frame(minWidth: 300, maxWidth: 500, minHeight: 400, maxHeight: 800)
        .background(Color(NSColor.windowBackgroundColor))
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "checklist")
                .foregroundColor(.accentColor)
                .font(.title2)
            
            Text("Pocket Checklist")
                .font(.headline)
                .fontWeight(.medium)
            
            Spacer()
            
            // Compact profile selector
            Picker("", selection: $model.currentProfile) {
                ForEach(model.availableProfiles, id: \.self) { profileKey in
                    Text(model.profileDisplayNames[profileKey] ?? profileKey)
                        .tag(profileKey)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .frame(maxWidth: 120)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    
    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(0.8)
            Text("Loading...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var checklistView: some View {
        VStack(spacing: 0) {
            // Add new item - moved to top for better visibility
            addItemView
                .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(Array(model.currentProfileItems.enumerated()), id: \.element.id) { index, item in
                        checklistItemView(item: item, index: index)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }
    
    private func checklistItemView(item: ChecklistItem, index: Int) -> some View {
        HStack(spacing: 12) {
            Button(action: {
                model.toggleItem(at: index)
            }) {
                Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.checked ? .green : .secondary)
                    .font(.system(size: 18))
            }
            .buttonStyle(PlainButtonStyle())
            
            if editingItemIndex == index {
                TextField("Item label", text: $editText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onSubmit {
                        finishEditing()
                    }
                
                Button("Done") {
                    finishEditing()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            } else {
                Text(item.label)
                    .font(.body)
                    .strikethrough(item.checked)
                    .foregroundColor(item.checked ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        startEditing(index: index, currentText: item.label)
                    }
                
                Spacer()
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.3))
        .cornerRadius(6)
        .contextMenu {
            Button("Edit") {
                startEditing(index: index, currentText: item.label)
            }
            
            Button("Delete", role: .destructive) {
                model.removeItem(at: index)
            }
        }
    }
    
    private var addItemView: some View {
        HStack(alignment: .center, spacing: 8) {
            TextField("Add new item...", text: $newItemText, axis: .vertical)
                .font(.title3)
                .lineLimit(1...3)
                .textFieldStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(minHeight: 44)
                .frame(maxWidth: .infinity)
                .background(Color(NSColor.textBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                )
                .onSubmit {
                    addNewItem()
                }
            
            Button("Add") {
                addNewItem()
            }
            .font(.title3)
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(minHeight: 44)
            .frame(maxHeight: 44)
            .disabled(newItemText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 44)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.blue.opacity(0.1))
    }
    
    private var footerView: some View {
        HStack {
            // Primary action - Clear (more prominent)
            Button("Clear All") {
                model.clearAllChecks()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            
            Spacer()
            
            // Secondary actions - more subtle
            HStack(spacing: 8) {
                Button("Open File…") {
                    showImportDialog()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                
                Button("Save As…") {
                    showExportDialog()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
    }
    
    private func addNewItem() {
        let trimmedText = newItemText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }
        
        let newItem = ChecklistItem(label: trimmedText)
        model.addItem(newItem)
        newItemText = ""
    }
    
    private func startEditing(index: Int, currentText: String) {
        editingItemIndex = index
        editText = currentText
    }
    
    private func finishEditing() {
        guard let index = editingItemIndex else { return }
        
        let trimmedText = editText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedText.isEmpty {
            model.updateItemLabel(at: index, newLabel: trimmedText)
        }
        
        editingItemIndex = nil
        editText = ""
    }
    
    private func showImportDialog() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try Data(contentsOf: url)
                if model.importProfiles(from: data) {
                    // Success - model will reload automatically
                } else {
                    // TODO: Show error alert
                    print("Failed to import profiles")
                }
            } catch {
                // TODO: Show error alert
                print("Failed to read file: \(error)")
            }
        }
    }
    
    private func showExportDialog() {
        guard let data = model.exportProfiles() else {
            // TODO: Show error alert
            print("Failed to export profiles")
            return
        }
        
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "checklist-profiles.json"
        
        if panel.runModal() == .OK, let url = panel.url {
            do {
                try data.write(to: url)
            } catch {
                // TODO: Show error alert
                print("Failed to write file: \(error)")
            }
        }
    }
}
