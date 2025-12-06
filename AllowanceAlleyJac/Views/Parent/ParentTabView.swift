//
//  ParentTabView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ParentTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ParentDashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)

            ParentChoresView()
                .tabItem {
                    Label("Chores", systemImage: "checklist")
                }
                .tag(1)

            ParentRewardsView()
                .tabItem {
                    Label("Rewards", systemImage: "gift.fill")
                }
                .tag(2)

            ParentSettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
    }
}

#Preview {
    ParentTabView()
}
