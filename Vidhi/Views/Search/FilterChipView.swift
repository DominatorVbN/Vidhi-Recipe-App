//
//  FilterChipView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct FilterChipView: View {
    let text: String
    let style: ChipStyle
    let onRemove: () -> Void
    
    enum ChipStyle {
        case include
        case exclude
        case dietary
        
        var color: Color {
            switch self {
            case .include: return .green
            case .exclude: return .red
            case .dietary: return .blue
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.caption)
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(style.color.opacity(0.15), in: Capsule())
        .foregroundStyle(style.color)
    }
}

#Preview {
    HStack {
        FilterChipView(text: "+tomato", style: .include) {}
        FilterChipView(text: "-nuts", style: .exclude) {}
        FilterChipView(text: "Vegetarian", style: .dietary) {}
    }
}
