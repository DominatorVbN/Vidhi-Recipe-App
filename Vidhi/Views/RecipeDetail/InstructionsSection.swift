//
//  InstructionsSection.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct InstructionsSection: View {
    let instructions: [Instruction]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Instructions")
                .font(.title2.bold())
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 16) {
                ForEach(instructions) { instruction in
                    HStack(alignment: .top, spacing: 12) {
                        // Step number circle
                        Text("\(instruction.stepNumber)")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(.tint, in: Circle())
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(instruction.description)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            if let duration = instruction.durationMinutes {
                                Label("\(duration) min", systemImage: "clock")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    if instruction.stepNumber != instructions.last?.stepNumber {
                        Divider()
                            .padding(.leading, 52)
                    }
                }
            }
            .padding(.vertical, 12)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
        }
    }
}
