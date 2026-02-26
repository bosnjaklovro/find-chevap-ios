//
//  FilterChip.swift
//  FindChevap
//
//  Created by Lovro Bošnjak on 07.12.2025..
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected
                    ? Color.accentColor
                    : Color.gray.opacity(0.15)
                )
                .foregroundColor(
                    isSelected ? .white : .primary
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.accentColor.opacity(isSelected ? 0 : 0.4), lineWidth: 1)
                )


                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}
