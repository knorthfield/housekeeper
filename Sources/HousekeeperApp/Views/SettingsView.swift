// Housekeeper - A native macOS file-automation app, a fork of Forel
// Copyright (C) 2026  Lab421
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

import SwiftUI
import HousekeeperCore

/// The Settings window: a toolbar of tabs, each a grouped form, as in other macOS apps.
struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettings()
                .tabItem { Label("General", systemImage: "gearshape") }
            PermissionsSettings()
                .tabItem { Label("Permissions", systemImage: "lock.shield") }
            AboutSettings()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
    }
}

extension View {
    /// A tab of the Settings window: a fixed width, and a height that fits its content.
    func settingsTab() -> some View {
        formStyle(.grouped)
            .scrollDisabled(true)
            .frame(width: 520)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct GeneralSettings: View {
    @EnvironmentObject var model: AppModel
    @State private var launchAtLogin = LoginItem.isEnabled

    var body: some View {
        Form {
            Section {
                LabeledContent("Accent color") {
                    AccentColorPicker(selection: accentBinding)
                        .fixedSize()
                }
            }

            Section {
                Toggle(isOn: watchingBinding) {
                    Text("Automatic watching")
                    Text(model.paused ? "Paused — new files are ignored" : "Watching folders — rules run automatically")
                }
                Toggle(isOn: launchAtLoginBinding) {
                    Text("Start at login")
                    Text("Open Housekeeper automatically when you log in")
                }
                Toggle(isOn: hideDockIconBinding) {
                    Text("Hide Dock icon")
                    Text("Show Housekeeper in the menu bar. The Dock icon shows only while a window is open")
                }
            }

            Section {
                LabeledContent("Keep history for") {
                    HStack {
                        Slider(value: historyMaxDaysBinding, in: 1...30, step: 1)
                            .frame(width: 180)
                        Text("\(model.historyMaxDays) day\(model.historyMaxDays > 1 ? "s" : "")")
                            .monospacedDigit()
                            .frame(width: 56, alignment: .trailing)
                    }
                }
            }
        }
        .settingsTab()
        .onAppear {
            let storedLogin = (try? model.db.getSetting("launch_at_login")) ?? nil
            launchAtLogin = LoginItem.isEnabled || storedLogin == "1"
        }
    }

    private var accentBinding: Binding<AccentPreset> {
        Binding(get: { model.accentPreset }, set: { model.setAccentPreset($0) })
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(get: { launchAtLogin }, set: { enabled in
            launchAtLogin = enabled
            try? model.db.setSetting("launch_at_login", enabled ? "1" : "0")
            // In a signed .app this registers/unregisters the login item; in an
            // unsigned dev build it fails silently — the preference is still
            // saved and applies once running from a packaged build.
            LoginItem.setEnabled(enabled)
        })
    }

    private var hideDockIconBinding: Binding<Bool> {
        Binding(get: { model.hideDockIcon }, set: { model.setHideDockIcon($0) })
    }

    private var watchingBinding: Binding<Bool> {
        Binding(get: { !model.paused }, set: { enabled in
            if enabled == model.paused {
                model.togglePaused()
            }
        })
    }

    private var historyMaxDaysBinding: Binding<Double> {
        Binding(get: { Double(model.historyMaxDays) }, set: { model.setHistoryMaxDays(Int($0)) })
    }
}

private struct PermissionsSettings: View {
    var body: some View {
        Form {
            PermissionsSection()
        }
        .settingsTab()
    }
}

private struct AboutSettings: View {
    var body: some View {
        Form {
            Section {
                LabeledContent {
                    EmptyView()
                } label: {
                    Text(AppInfo.name)
                    Text(AppInfo.tagline)
                }
                LabeledContent("Version") { Text(AppInfo.version).textSelection(.enabled) }
                LabeledContent("Build") { Text(AppInfo.build).textSelection(.enabled) }
                if let copyright = AppInfo.copyright {
                    LabeledContent("Copyright") { Text(copyright).textSelection(.enabled) }
                }
                LabeledContent("GitHub Repository") {
                    Link("knorthfield/housekeeper", destination: AppInfo.repositoryURL)
                }
            }
        }
        .settingsTab()
    }
}
