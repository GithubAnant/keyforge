import KeyforgeCore
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = KeyforgeViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header

            Divider()

            HStack(spacing: 0) {
                sidebar
                    .frame(width: 320)

                Divider()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        safetyPanel
                        modifierPanel
                        functionPanel
                        previewPanel
                    }
                    .padding(22)
                }
            }

            Divider()

            footer
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            viewModel.refresh()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: "keyboard")
                .font(.system(size: 28, weight: .semibold))
                .symbolRenderingMode(.hierarchical)

            VStack(alignment: .leading, spacing: 3) {
                Text("Keyforge")
                    .font(.title2.weight(.semibold))
                Text("Device-scoped RAPOO 9010M remaps through Karabiner-Elements")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(viewModel.karabinerVersion)
                    .font(.callout.weight(.medium))
                Text(viewModel.serviceMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Keyboard")
                    .font(.headline)
                Spacer()
                Button {
                    viewModel.refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("Refresh Karabiner device list")
            }

            if viewModel.devices.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("No devices available")
                        .font(.callout.weight(.medium))
                    Text("Open Karabiner-Elements, grant its permissions, and reconnect the RAPOO keyboard. Manual identifiers can be used if Karabiner already showed them.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            } else {
                List(selection: $viewModel.selectedDeviceID) {
                    ForEach(viewModel.devices) { device in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(device.displayName)
                                .font(.callout.weight(.medium))
                            Text(device.detailLine)
                                .font(.caption)
                                .foregroundStyle(device.isSafeExternalKeyboardTarget ? Color.secondary : Color.red)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 5)
                        .tag(device.id)
                    }
                }
                .listStyle(.inset)
                .frame(minHeight: 190)
            }

            Toggle("Manual device IDs", isOn: $viewModel.showManualEntry)
                .toggleStyle(.switch)

            if viewModel.showManualEntry {
                VStack(alignment: .leading, spacing: 10) {
                    labeledTextField("Vendor ID", text: $viewModel.manualVendorID)
                    labeledTextField("Product ID", text: $viewModel.manualProductID)
                    labeledTextField("Bluetooth address", text: $viewModel.manualDeviceAddress, placeholder: "optional")
                }
            }

            HStack {
                Button("Open Karabiner") {
                    viewModel.openKarabiner()
                }
                Button("EventViewer") {
                    viewModel.openEventViewer()
                }
            }

            Spacer()
        }
        .padding(18)
    }

    private func labeledTextField(_ label: String, text: Binding<String>, placeholder: String = "") -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var safetyPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Scoped by device", systemImage: "lock.shield")
                .font(.headline)
            Text("The generated rule includes vendor ID, product ID, keyboard-only matching, and a built-in-keyboard exclusion. Applying also creates a backup of karabiner.json before writing.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let selected = viewModel.selectedDevice {
                HStack {
                    Text(selected.displayName)
                        .font(.callout.weight(.medium))
                    Spacer()
                    Text(selected.isSafeExternalKeyboardTarget ? "External target" : "Blocked")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(selected.isSafeExternalKeyboardTarget ? Color.green : Color.red)
                }
            }
        }
        .panelStyle()
    }

    private var modifierPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Modifier Keys")
                .font(.headline)

            Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 12) {
                GridRow {
                    Toggle("Right Ctrl -> Right Option", isOn: $viewModel.configuration.rightControlToRightOption)
                    Toggle("Left Ctrl -> Left Option", isOn: $viewModel.configuration.leftControlToLeftOption)
                }
                GridRow {
                    Toggle("Right Command -> Right Option", isOn: $viewModel.configuration.rightCommandToRightOption)
                    Toggle("Right Option -> Right Command", isOn: $viewModel.configuration.rightOptionToRightCommand)
                }
            }
            .toggleStyle(.checkbox)
        }
        .panelStyle()
    }

    private var functionPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Function Row")
                .font(.headline)

            Picker("Mode", selection: $viewModel.configuration.functionRowMode) {
                ForEach(FunctionRowMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Text(viewModel.configuration.functionRowMode.detail)
                .font(.callout)
                .foregroundStyle(.secondary)

            Toggle("Also catch common RAPOO media hotkey events", isOn: $viewModel.configuration.includeRapooMediaHotkeys)
                .toggleStyle(.checkbox)

            Text("The physical Fn key on many non-Apple keyboards is firmware-level. If the keyboard never sends Fn by itself, macOS and Karabiner cannot remap Fn alone; this app remaps the events the keyboard actually emits.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .panelStyle()
    }

    private var previewPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Generated Rule")
                .font(.headline)

            ScrollView {
                Text(viewModel.previewJSON)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .frame(minHeight: 210, maxHeight: 260)
            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.quaternary)
            )
        }
        .panelStyle()
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Text(viewModel.statusMessage)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Spacer()

            Button("Remove Keyforge Rules") {
                viewModel.removeKeyforgeRules()
            }

            Button("Apply") {
                viewModel.apply()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canApply)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
    }
}

private extension View {
    func panelStyle() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(nsColor: .separatorColor).opacity(0.55))
            )
    }
}
