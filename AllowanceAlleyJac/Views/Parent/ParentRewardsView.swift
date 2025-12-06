//
//  ParentRewardsView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ParentRewardsView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "gift.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("Rewards")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Coming in next MVP iteration")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Rewards")
        }
    }
}

#Preview {
    ParentRewardsView()
}
