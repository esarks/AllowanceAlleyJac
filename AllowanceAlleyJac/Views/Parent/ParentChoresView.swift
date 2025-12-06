//
//  ParentChoresView.swift
//  AllowanceAlleyJac
//
//  Created by Claude Code on 12/6/25.
//

import SwiftUI

struct ParentChoresView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "checklist")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("Chores")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Coming in next MVP iteration")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Chores")
        }
    }
}

#Preview {
    ParentChoresView()
}
