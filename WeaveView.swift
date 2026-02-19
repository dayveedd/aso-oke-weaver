import SwiftUI

struct WeaveView: View {
    let style: AsoStyle
    
    // The "Logic Block" - An 8x8 Grid of Booleans
    @State private var patternGrid: [[Bool]] = Array(repeating: Array(repeating: false, count: 8), count: 8)
    
    // FIX 1: Start at exactly 0 (the top of the container), not -200
    @State private var shuttleOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Background: Raw Cotton
            Color(red: 0.98, green: 0.96, blue: 0.90).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // --- HEADER ---
                HStack {
                    VStack(alignment: .leading) {
                        Text("SEQUENCE_EDITOR")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .opacity(0.6)
                        Text(style.name.uppercased())
                            .font(.system(size: 32, weight: .black, design: .monospaced))
                    }
                    Spacer()
                    // The "Save" or "Next" Action
                    NavigationLink(destination: TailorView(style: style, patternGrid: patternGrid)) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 20, weight: .bold))
                            .padding(12)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .clipShape(Circle())
                        // Brutalist shadow for the circular button
                            .background(
                                Circle()
                                    .fill(Color.black)
                                    .offset(x: 3, y: 3)
                            )
                    }
                }
                .padding(.horizontal)
                .padding(.top)
                
                // --- SPLIT VIEW: LOGIC vs RESULT ---
                HStack(spacing: 20) {
                    
                    // LEFT: THE LOGIC GRID (Input)
                    VStack {
                        Text("INPUT // 8x8 BLOCK")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // The Grid Container
                        VStack(spacing: 2) {
                            ForEach(0..<8, id: \.self) { row in
                                HStack(spacing: 2) {
                                    ForEach(0..<8, id: \.self) { col in
                                        PatternCell(
                                            isActive: $patternGrid[row][col],
                                            activeColor: style.accentColor,
                                            baseColor: style.baseColor
                                        )
                                    }
                                }
                            }
                        }
                        .padding(8)
                        .background(Color.white)
                        .border(Color.black, width: 3)
                        .shadow(color: .black, radius: 0, x: 6, y: 6) // Hard Shadow
                        
                        // "Randomize" Button
                        Button("GENERATE_RANDOM") {
                            randomizePattern()
                        }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .padding(.top, 10)
                        .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // RIGHT: THE CLOTH PREVIEW (Output)
                    VStack {
                        Text("OUTPUT // LOOM")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // The Infinite Strip
                        GeometryReader { geo in
                            // FIX 2: ZStack layers the Shuttle securely over the Cloth
                            ZStack(alignment: .top) {
                                
                                ScrollView(.vertical, showsIndicators: false) {
                                    VStack(spacing: 0) {
                                        // Repeat the block 10 times to simulate cloth
                                        ForEach(0..<10) { _ in
                                            ClothBlockRenderer(grid: patternGrid, style: style)
                                        }
                                    }
                                }
                                .background(style.baseColor)
                                
                                // Visual: The Shuttle Passing Through
                                Rectangle()
                                    .fill(Color.black)
                                    .frame(height: 4)
                                    .overlay(
                                        Image(systemName: "arrow.left.and.right")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                        // Added background to icon so it doesn't get lost in complex patterns
                                            .background(Color.black) 
                                    )
                                    .offset(y: shuttleOffset)
                            }
                            // FIX 3: .clipped() prevents anything from showing outside the box
                            .clipped() 
                            .border(Color.black, width: 3)
                            .onAppear {
                                // FIX 4: Delay the animation so NavigationStack doesn't drag it from the top
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation(.linear(duration: 2).repeatForever(autoreverses: true)) {
                                        // FIX 5: Dynamically calculate the bottom based on the screen
                                        shuttleOffset = geo.size.height - 4
                                    }
                                }
                            }
                        }
                    }
                    .frame(width: 120) // Narrow strip like real Aso Oke
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
    }
    
    func randomizePattern() {
        withAnimation {
            for r in 0..<8 {
                for c in 0..<8 {
                    patternGrid[r][c] = Bool.random()
                }
            }
        }
    }
}

// --- SUBVIEWS ---

struct PatternCell: View {
    @Binding var isActive: Bool
    let activeColor: Color
    let baseColor: Color
    
    var body: some View {
        Rectangle()
            .fill(isActive ? activeColor : Color.white)
            .border(Color.black.opacity(0.2), width: 1)
            .frame(height: 35) // Square size
            .overlay(
                // Visual feedback for "Thread"
                isActive ? Image(systemName: "circle.fill").font(.caption2).foregroundColor(.black.opacity(0.5)) : nil
            )
            .onTapGesture {
                withAnimation(.spring()) {
                    isActive.toggle()
                }
            }
    }
}

// Renders the grid as a solid block (non-interactive) for the preview
struct ClothBlockRenderer: View {
    let grid: [[Bool]]
    let style: AsoStyle
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { col in
                        Rectangle()
                            .fill(grid[row][col] ? style.accentColor : style.baseColor)
                            .frame(height: 10) // Tighter packing for cloth look
                    }
                }
            }
        }
    }
}
