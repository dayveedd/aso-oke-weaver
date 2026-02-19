import SwiftUI

// --- 1. GARMENT SHAPES ---
// Custom SwiftUI Paths to represent the silhouettes
struct AbetijaFilaShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        // --- 1. THE MAIN BODY (The Pentagon + V-Notch) ---
        // This is the "Head" part of the cap
        let peak = CGPoint(x: w * 0.5, y: 0)
        let rShoulderTop = CGPoint(x: w * 0.75, y: h * 0.45)
        let rShoulderBottom = CGPoint(x: w * 0.78, y: h * 0.52)
        let rBottom = CGPoint(x: w * 0.85, y: h)
        let vNotch = CGPoint(x: w * 0.5, y: h * 0.9)
        let lBottom = CGPoint(x: w * 0.15, y: h)
        let lShoulderBottom = CGPoint(x: w * 0.22, y: h * 0.52)
        let lShoulderTop = CGPoint(x: w * 0.25, y: h * 0.45)
        
        // Draw the central body
        path.move(to: peak)
        path.addLine(to: rShoulderTop)
        path.addLine(to: rShoulderBottom)
        path.addLine(to: rBottom)
        path.addLine(to: vNotch)
        path.addLine(to: lBottom)
        path.addLine(to: lShoulderBottom)
        path.addLine(to: lShoulderTop)
        path.closeSubpath() // This "blocks" the main head shape
        
        // --- 2. THE RIGHT EAR (A separate triangle) ---
        path.move(to: rShoulderTop)
        path.addLine(to: CGPoint(x: w, y: h * 0.3)) // Ear Tip
        path.addLine(to: rShoulderBottom)
        path.closeSubpath() // This "blocks" the right ear from the head
        
        // --- 3. THE LEFT EAR (A separate triangle) ---
        path.move(to: lShoulderTop)
        path.addLine(to: CGPoint(x: 0, y: h * 0.3)) // Ear Tip
        path.addLine(to: lShoulderBottom)
        path.closeSubpath() // This "blocks" the left ear from the head
        
        return path
    }
}

// A stylized, flared Yoruba women's headtie (Gele)
struct GeleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let centerX = w * 0.5
        
        // --- 1. THE BASE (Headband) ---
        let baseTopY = h * 0.88
        let baseBottomY = h * 0.98
        let baseHalfWidth = w * 0.22
        
        let baseTopLeft = CGPoint(x: centerX - baseHalfWidth, y: baseTopY)
        let baseTopRight = CGPoint(x: centerX + baseHalfWidth, y: baseTopY)
        
        path.move(to: baseTopLeft)
        path.addLine(to: CGPoint(x: centerX - baseHalfWidth * 0.9, y: baseBottomY))
        path.addLine(to: CGPoint(x: centerX + baseHalfWidth * 0.9, y: baseBottomY))
        path.addLine(to: baseTopRight)
        
        // FIX: Curve the top of the band UPWARDS to fill the gap
        path.addQuadCurve(to: baseTopLeft, control: CGPoint(x: centerX, y: baseTopY - h * 0.05))
        path.closeSubpath()
        
        // --- 2. THE PLEAT LAYERS ---
        // Start the first pleat slightly LOWER (overlapping the band) to seal the hole
        var currentLeftAnchor = CGPoint(x: baseTopLeft.x, y: baseTopY - h * 0.02)
        var currentRightAnchor = CGPoint(x: baseTopRight.x, y: baseTopY - h * 0.02)
        
        let layerCount = 5 
        
        for i in 0..<layerCount {
            let progress = CGFloat(i) / CGFloat(layerCount)
            let heightStep = h * 0.10 
            let widthMultiplier = 1.3 + (progress * 1.1) 
            
            let nextTopY = baseTopY - (heightStep * CGFloat(i + 1))
            let nextHalfWidth = baseHalfWidth * widthMultiplier
            
            let targetTopLeft = CGPoint(x: centerX - nextHalfWidth, y: nextTopY)
            let targetTopRight = CGPoint(x: centerX + nextHalfWidth, y: nextTopY)
            
            // --- DRAW THE PLEAT ---
            path.move(to: currentLeftAnchor)
            
            // Left Side: Soft upward flare
            path.addQuadCurve(to: targetTopLeft, control: CGPoint(x: targetTopLeft.x, y: currentLeftAnchor.y))
            
            // Top Rainbow Arch (The drooping curve logic)
            path.addQuadCurve(to: targetTopRight, control: CGPoint(x: centerX, y: nextTopY - h * 0.08))
            
            // Right Side: Soft downward flare
            path.addQuadCurve(to: currentRightAnchor, control: CGPoint(x: targetTopRight.x, y: currentRightAnchor.y))
            
            // Seam: Trace the arch of the layer below
            path.addQuadCurve(to: currentLeftAnchor, control: CGPoint(x: centerX, y: currentLeftAnchor.y - h * 0.08))
            
            path.closeSubpath()
            
            currentLeftAnchor = targetTopLeft
            currentRightAnchor = targetTopRight
        }
        
        return path
    }
}

// A new shape for the Agbada, a large flowing robe
// 1. The Grand Silhouette (Body + Flowing Sleeves)
struct AgbadaShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let centerX = w * 0.5
        
        // Defining key proportions
        let shoulderWidth = w * 0.25 // Narrow shoulders (25% from center on each side)
        let bodyHalfWidth = w * 0.35 // Wider central body
        let sleeveTipY = h * 0.6     // The sleeves hang low (60% down)
        let armpitJoinY = h * 0.75   // Where sleeve meets body (lower than tip)
        let neckDepth = h * 0.12
        
        // --- Start drawing from top center ---
        // 1. V-Neck Point
        path.move(to: CGPoint(x: centerX, y: neckDepth))
        
        // 2. Right Neck Edge
        path.addLine(to: CGPoint(x: centerX + w*0.08, y: 0))
        
        // 3. Right Shoulder Tip (Narrower now)
        path.addLine(to: CGPoint(x: centerX + shoulderWidth, y: 0))
        
        // 4. Right Sleeve Tip (Slopes OUTWARD and DOWN)
        // This creates that giant "hand" span.
        path.addLine(to: CGPoint(x: w, y: sleeveTipY))
        
        // 5. Right Armpit Join (Slopes INWARD and DOWN)
        path.addLine(to: CGPoint(x: centerX + bodyHalfWidth, y: armpitJoinY))
        
        // 6. Bottom Right Body Corner (Wider body, goes straight down)
        path.addLine(to: CGPoint(x: centerX + bodyHalfWidth, y: h))
        
        // 7. Bottom Left Body Corner
        path.addLine(to: CGPoint(x: centerX - bodyHalfWidth, y: h))
        
        // 8. Left Armpit Join (Slopes UP and OUT)
        path.addLine(to: CGPoint(x: centerX - bodyHalfWidth, y: armpitJoinY))
        
        // 9. Left Sleeve Tip (The widest point on the left)
        path.addLine(to: CGPoint(x: 0, y: sleeveTipY))
        
        // 10. Left Shoulder Tip (Slopes UP and IN)
        path.addLine(to: CGPoint(x: centerX - shoulderWidth, y: 0))
        
        // 11. Left Neck Edge
        path.addLine(to: CGPoint(x: centerX - w*0.08, y: 0))
        
        // 12. Close back to V-Neck Point
        path.closeSubpath()
        
        return path
    }
}

// 2. The Chest Embroidery Area (Flush with V-Neck)
struct AgbadaChestShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let centerX = w * 0.5
        
        // --- Crucial Dimensions (Must match AgbadaShape exactly) ---
        let neckDepth = h * 0.12      // The bottom tip of the V
        let neckHalfWidth = w * 0.08  // The width of the neck opening at the top
        
        // --- Panel Dimensions ---
        let panelHalfWidth = w * 0.2  // How wide the embroidery spreads across the chest
        let panelBottomY = h * 0.5    // How far down the chest it goes
        
        // --- Drawing the Path (Clockwise motion) ---
        
        // 1. Start exactly at the bottom tip of the V-neck
        path.move(to: CGPoint(x: centerX, y: neckDepth))
        
        // 2. Draw up the RIGHT side of the V-neck to the top edge
        path.addLine(to: CGPoint(x: centerX + neckHalfWidth, y: 0))
        
        // 3. Draw OUT along the top edge to define the panel's right shoulder width
        path.addLine(to: CGPoint(x: centerX + panelHalfWidth, y: 0))
        
        // 4. Draw straight DOWN to the bottom-right corner of the chest panel
        path.addLine(to: CGPoint(x: centerX + panelHalfWidth, y: panelBottomY))
        
        // 5. Draw straight ACROSS to the bottom-left corner
        path.addLine(to: CGPoint(x: centerX - panelHalfWidth, y: panelBottomY))
        
        // 6. Draw straight UP to the top edge on the left side
        path.addLine(to: CGPoint(x: centerX - panelHalfWidth, y: 0))
        
        // 7. Draw IN along the top edge to the LEFT side of the V-neck
        path.addLine(to: CGPoint(x: centerX - neckHalfWidth, y: 0))
        
        // 8. Close the path by drawing down the LEFT side of the V-neck back to start
        path.closeSubpath()
        
        return path
    }
}

// 1. ÌRÓ: A women's wrapper, simplified here into a stylized skirt shape
struct IroShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        // A classic trapezoid silhouette representing a wrapped skirt
        path.move(to: CGPoint(x: w * 0.2, y: 0)) // Top left waist
        path.addLine(to: CGPoint(x: w * 0.8, y: 0)) // Top right waist
        path.addLine(to: CGPoint(x: w, y: h)) // Bottom right flare
        path.addLine(to: CGPoint(x: 0, y: h)) // Bottom left flare
        path.closeSubpath()
        
        return path
    }
}

// 2. SÒKÒTÒ: Men's trousers, styled with a blocky, industrial look
struct SokotoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let centerX = w * 0.5
        
        // Waistline
        path.move(to: CGPoint(x: w * 0.2, y: 0))
        path.addLine(to: CGPoint(x: w * 0.8, y: 0))
        
        // Right Leg
        path.addLine(to: CGPoint(x: w * 0.9, y: h))
        path.addLine(to: CGPoint(x: w * 0.55, y: h))
        
        // Crotch
        path.addLine(to: CGPoint(x: centerX, y: h * 0.4))
        
        // Left Leg
        path.addLine(to: CGPoint(x: w * 0.45, y: h))
        path.addLine(to: CGPoint(x: w * 0.1, y: h))
        
        path.closeSubpath()
        
        return path
    }
}

// --- 2. MAIN TAILOR VIEW ---
struct TailorView: View {
    let style: AsoStyle
    let patternGrid: [[Bool]]
    
    @State private var selectedGarment: String = "FÌLÀ"
    let garments = ["FÌLÀ", "GÈLÈ", "BÙBÁ", "AGBÁDÁ", "ÌRÓ", "SÒKÒTÒ"]
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.98, green: 0.96, blue: 0.90).ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                // --- HEADER ---
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("STAGE 02: THE TAILOR")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .opacity(0.6)
                        Text("STITCH & CUT")
                            .font(.system(size: 32, weight: .black, design: .monospaced))
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                // --- GARMENT SELECTOR ---
                GeometryReader { geometry in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(garments, id: \.self) { garment in
                                Button(action: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                        selectedGarment = garment
                                    }
                                }) {
                                    Text(garment)
                                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 15)
                                        .background(selectedGarment == garment ? style.baseColor : Color.white)
                                        .foregroundColor(selectedGarment == garment ? .white : .black)
                                        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
                                        .background(
                                            Rectangle()
                                                .fill(Color.black)
                                                .offset(x: selectedGarment == garment ? 4 : 0, 
                                                        y: selectedGarment == garment ? 4 : 0)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal)
                        // This is the magic line: it forces the HStack to be at least the width of the screen,
                        // which triggers the alignment to center if the buttons don't fill the space.
                        .frame(minWidth: geometry.size.width, alignment: .center)
                    }
                }
                // Set a fixed height for the selector area so it doesn't expand to fill the screen
                .frame(height: 60)
                
                Spacer()
                
                // --- THE CANVAS (TEXTURE MAPPING) ---
                ZStack {
                    // Stable Shadow Box
                    Rectangle()
                        .fill(Color.black)
                        .offset(x: 8, y: 8)
                    
                    Rectangle()
                        .fill(Color.white)
                        .overlay(Rectangle().stroke(Color.black, lineWidth: 4))
                    
                    // Animated Content Container
                    ZStack {
                        if selectedGarment == "FÌLÀ" {
                            garmentView(shape: AbetijaFilaShape(), width: 240, height: 180)
                                .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        } else if selectedGarment == "GÈLÈ" {
                            garmentView(shape: GeleShape(), width: 300, height: 240)
                                .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        } else if selectedGarment == "AGBÁDÁ" {
                            ZStack {
                                StitchedFabric(grid: patternGrid, style: style)
                                    .mask(AgbadaShape())
                                
                                LinearGradient(
                                    gradient: Gradient(colors: [Color(white: 0.15), Color.black, Color(white: 0.25)]),
                                    startPoint: .top, endPoint: .bottom
                                )
                                .mask(AgbadaChestShape())
                                .overlay(AgbadaChestShape().stroke(Color.black, lineWidth: 3))
                                
                                AgbadaShape().stroke(Color.black, lineWidth: 4)
                            }
                            .frame(width: 340, height: 380)
                            .drawingGroup()
                            .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        } else if selectedGarment == "ÌRÓ" {
                            garmentView(shape: IroShape(), width: 220, height: 280)
                                .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        } else if selectedGarment == "SÒKÒTÒ" {
                            garmentView(shape: SokotoShape(), width: 200, height: 320)
                                .transition(.asymmetric(insertion: .scale(scale: 0.95).combined(with: .opacity), removal: .opacity))
                        } else {
                            // BÙBÁ (SF Symbol)
                            StitchedFabric(grid: patternGrid, style: style)
                                .mask(Image(systemName: "tshirt.fill").resizable().scaledToFit())
                                .overlay(
                                    Image(systemName: "tshirt")
                                        .resizable().scaledToFit().foregroundColor(.black)
                                        .font(.system(size: 240, weight: .bold))
                                )
                                .frame(width: 240, height: 240)
                                .drawingGroup()
                                .transition(.opacity)
                        }
                    }
                    .id(selectedGarment) // Forces clean view replacement
                    .rotationEffect(.degrees(selectedGarment == "FÌLÀ" ? -3 : (selectedGarment == "GÈLÈ" ? 3 : 0)))
                }
                .frame(maxWidth: 360, maxHeight: 440)
                .padding(.horizontal)
                
                Spacer()
                
                // --- FINAL ACTION BUTTON ---
                NavigationLink(destination: AssembleView(style: style, patternGrid: patternGrid)) {
                    HStack {
                        Text("DRESS UP")
                        Image(systemName: "tshirt.fill")
                    }
                    .font(.system(size: 18, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .overlay(Rectangle().stroke(Color.black, lineWidth: 2))
                    .background(Rectangle().fill(Color(white: 0.3)).offset(x: 4, y: 4))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(false)
    }
    
    // --- HELPER FOR OPTIMIZED RENDERING ---
    func garmentView<S: Shape>(shape: S, width: CGFloat, height: CGFloat) -> some View {
        StitchedFabric(grid: patternGrid, style: style)
            .mask(shape)
            .overlay(shape.stroke(Color.black, lineWidth: 4))
            .frame(width: width, height: height)
            .drawingGroup() // Flattens complex pattern to GPU for smooth animation
    }
}

// --- 3. THE TILING ENGINE ---
// This takes your 8x8 block and tiles it horizontally and vertically
// to simulate wide, stitched Aso Oke fabric.
struct StitchedFabric: View {
    let grid: [[Bool]]
    let style: AsoStyle
    
    var body: some View {
        GeometryReader { geo in
            let cols = Int(geo.size.width / 40) + 1
            let rows = Int(geo.size.height / 40) + 1
            
            VStack(spacing: 0) {
                ForEach(0..<rows, id: \.self) { _ in
                    HStack(spacing: 0) {
                        ForEach(0..<cols, id: \.self) { _ in
                            // Reuse the ClothBlockRenderer from WeaveView
                            ClothBlockRenderer(grid: grid, style: style)
                                .frame(width: 40, height: 40)
                            // Simulate the stitched seam between strips
                                .border(Color.black.opacity(0.3), width: 0.5) 
                        }
                    }
                }
            }
        }
        .background(style.baseColor)
    }
}
