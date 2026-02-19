import SwiftUI

struct ContentView: View {
    // 1. Data Source
    let styles = asoOptions
    
    // 2. State
    @State private var currentIndex: Int = 0
    @State private var slideEdge: Edge = .leading
    
    // 3. Theme Color
    let creamColor = Color(red: 0.98, green: 0.96, blue: 0.90)
    
    var body: some View {
        ZStack {
            // Background
            creamColor.ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                // --- HEADER ---
                BrutalistHeader(
                    currentStyle: styles[currentIndex], 
                    index: currentIndex, 
                    total: styles.count
                )
                .padding(.top, 40)
                
                Spacer()
                
                // --- CAROUSEL AREA ---
                HStack(spacing: 20) {
                    
                    // LEFT ARROW (PREVIOUS)
                    BrutalistArrowButton(icon: "arrow.left", isDisabled: currentIndex == 0) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            slideEdge = .trailing
                            if currentIndex > 0 { currentIndex -= 1 }
                        }
                    }
                    
                    // CENTER CARD
                    ZStack {
                        BrutalistCard(style: styles[currentIndex], isSelected: true, cardBackground: creamColor)
                            .id(currentIndex)
                            .transition(
                                .asymmetric(
                                    insertion: .move(edge: slideEdge),
                                    removal: .opacity.combined(with: .scale(scale: 0.8))
                                )
                            )
                    }
                    // Ensure the container is big enough for the card + its shadow
                    .frame(maxWidth: 400, maxHeight: 460)
                    
                    // RIGHT ARROW (NEXT)
                    BrutalistArrowButton(icon: "arrow.right", isDisabled: currentIndex == styles.count - 1) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            slideEdge = .leading
                            if currentIndex < styles.count - 1 { currentIndex += 1 }
                        }
                    }
                }
                .padding(.horizontal, 10)
                
                Spacer()
                
                // --- ACTION BUTTON ---
                Button(action: {
                    print("Navigating with \(styles[currentIndex].name)")
                }) {
                    // We use a helper view for clean styling
                    NavigationLink(destination: WeaveView(style: styles[currentIndex])){
                        BrutalistPrimaryButton(text: "USE \(styles[currentIndex].name.uppercased())")
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            }
        }
    }
}

struct BrutalistCard: View {
    let style: AsoStyle
    let isSelected: Bool
    let cardBackground: Color
    
    var body: some View {
        // Use ZStack to separate Shadow layer from Content layer
        ZStack {
            // Layer 1: Hard Shadow (Offset Black Rectangle)
            Rectangle()
                .fill(Color.black)
                .offset(x: 8, y: 8)
            
            // Layer 2: Main Content + Border
            VStack(spacing: 0) {
                // Top Image Area
                ZStack {
                    Rectangle().fill(style.baseColor)
                    HStack(spacing: 20) {
                        ForEach(0..<5) { _ in Rectangle().fill(style.accentColor).frame(width: 4) }
                    }
                    Text(style.name.uppercased())
                        .font(.system(size: 32, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                    // Clean text shadow
                        .shadow(color: .black, radius: 0, x: 2, y: 2)
                }
                .frame(height: 200)
                .clipped()
                .overlay(Rectangle().stroke(Color.black, lineWidth: 4)) // Border Overlay
                .padding(12)
                
                // Bottom Description Area
                VStack(spacing: 15) {
                    Text(style.description)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                    
                    Spacer()
                    
                    // "Pick Me" Badge (Clean implementation)
                    HStack {
                        Spacer()
                        Text(isSelected ? "SELECTED" : "PICK ME")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(cardBackground)
                            .overlay(Rectangle().stroke(Color.black, lineWidth: 2))
                        // Clean mini-shadow underneath
                            .background(Color.black.offset(x: 4, y: 4))
                    }
                }
                .padding(16)
            }
            .background(Color.white) // Main white background
            .overlay(Rectangle().stroke(Color.black, lineWidth: 4)) // Main border overlay
        }
        // Ensure the frame wraps tightly around the content layer, ignoring shadow offset
        .padding(.bottom, 8).padding(.trailing, 8)
    }
}

// 2. Clean Arrow Buttons
struct BrutalistArrowButton: View {
    let icon: String
    let isDisabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Shadow Layer
                Rectangle().fill(Color.black).offset(x: 4, y: 4)
                // Content Layer
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 50, height: 50)
                    .background(Color.white)
                    .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
            }
            .frame(width: 54, height: 54) // Fixed frame to contain shadow
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.3 : 1.0)
    }
}

// 3. Clean Primary Action Button
struct BrutalistPrimaryButton: View {
    let text: String
    
    var body: some View {
        HStack {
            Text(text)
            Image(systemName: "arrow.right")
        }
        .font(.system(size: 18, weight: .heavy, design: .monospaced))
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding() // Internal padding for the button
        .background(Color.black) // The Button Color
        .overlay(Rectangle().stroke(Color.black, lineWidth: 2)) // The Border
        // THE FIX: Attach shadow directly to the background
        .background(
            Rectangle()
                .fill(Color(white: 0.3)) // The Grey Shadow
                .offset(x: 4, y: 4) // The minimal offset
        )
    }
}

struct BrutalistHeader: View {
    let currentStyle: AsoStyle
    let index: Int
    let total: Int
    
    var body: some View {
        HStack(alignment: .bottom) {
            // LEFT: Text + Loader
            VStack(alignment: .leading, spacing: 5) {
                Text("STEP 1") // CS "Flavor" text
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .opacity(0.6)
                
                Text("SELECT YOUR")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                
                // Text + Loader Row
                HStack(alignment: .center, spacing: 15) {
                    Text("BASE FABRIC")
                        .font(.system(size: 32, weight: .black, design: .default))
                    // No underline, no background
                    
                    // The Animated Loader
                    CMDLoader(tintColor: currentStyle.baseColor)
                        .padding(.bottom, 6) // Visual alignment correction
                }
            }
            
            Spacer()
            
            // RIGHT: Rotatable Star + Counter
            VStack(alignment: .trailing, spacing: 0) {
                // Rotating Asterisk (More "code-like" than a star)
                Image(systemName: "asterisk")
                    .font(.system(size: 28, weight: .black)) // Thicker
                    .foregroundColor(.black)
                    .rotationEffect(.degrees(Double(index) * 90))
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: index)
                    .padding(.bottom, 10)
                
                // The Industrial Counter
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("0\(index + 1)")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .id("counter\(index)") // Forces a crisp redraw
                        .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                    
                    Text("/0\(total)")
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .opacity(0.5)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
}

struct CMDLoader: View {
    let tintColor: Color
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Rectangle()
                    .fill(tintColor)
                    .frame(width: 8, height: 8)
                    .opacity(animate ? 1 : 0.2)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(0.2 * Double(i)),
                        value: animate
                    )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
        // Background Shadow
        .background(
            Rectangle()
                .fill(Color.black)
                .offset(x: 4, y: 4)
        )
        .onAppear {
            // THE FIX: We delay the animation start by one "tick"
            // This lets NavigationStack finish placing the view BEFORE we start animating.
            DispatchQueue.main.async {
                animate = true
            }
        }
    }
}

struct AsoStyle: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let baseColor: Color
    let accentColor: Color
    let patternName: String // Placeholder for asset name later
}

// 2. Our Mock Data
let asoOptions = [
    AsoStyle(
        name: "Sanyan",
        description: "The father of clothes. Natural wild silk in beige and brown.",
        baseColor: Color(red: 0.85, green: 0.78, blue: 0.65), // Beige
        accentColor: Color(red: 0.45, green: 0.35, blue: 0.25), // Brown
        patternName: "sanyan_pattern"
    ),
    AsoStyle(
        name: "Alaari",
        description: "The crimson dream. Deep red woven with vibrant threads.",
        baseColor: Color(red: 0.9, green: 0.2, blue: 0.25), // Crimson
        accentColor: Color.yellow,
        patternName: "alaari_pattern"
    ),
    AsoStyle(
        name: "Etu",
        description: "The dark indigo. A symbol of royalty and depth.",
        baseColor: Color(red: 0.1, green: 0.15, blue: 0.4), // Deep Indigo
        accentColor: Color.white,
        patternName: "etu_pattern"
    )
]
