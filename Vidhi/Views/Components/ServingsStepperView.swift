//
//  ServingsStepperView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct ServingsAdjusterView: View {
    let currentServings: Int
    let originalServings: Int
    let onIncrement: () -> Void
    let onDecrement: () -> Void
    let onReset: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Servings")
                    .font(.headline)
                
                Spacer()
                
                if currentServings != originalServings {
                    Button("Reset") {
                        onReset()
                    }
                    .font(.caption)
                    .foregroundStyle(.tint)
                }
            }
            
            HStack(spacing: 16) {
                Button(action: onDecrement) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                }
                .disabled(currentServings <= 1)
                
                Text("\(currentServings)")
                    .font(.title2.bold())
                    .frame(minWidth: 40)
                    .contentTransition(.numericText())
                
                Button(action: onIncrement) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .disabled(currentServings >= 24)
                
                if currentServings != originalServings {
                    Text("(scaled from \(originalServings))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
