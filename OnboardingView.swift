import SwiftUI

struct OnboardingView: View {
    // State to trigger the floating animation of the fabric cards
    @State private var isAnimating = false
    
    var body: some View {
        // NavigationStack is required here so the "Start Now" button can push to ContentView
        NavigationStack {
            ZStack {
                // Background
                Color(red: 0.98, green: 0.96, blue: 0.90).ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // --- 1. TITLE ---
                    VStack(spacing: 5) {
                        Text("THE ALGORITHMIC")
                            .font(.system(size: 28, weight: .black, design: .monospaced))
                            .foregroundColor(.black)
                        
                        Text("WEAVER")
                            .font(.system(size: 54, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                        // A brutalist text outline effect
                            .shadow(color: .black, radius: 0, x: 3, y: 3)
                            .shadow(color: .black, radius: 0, x: -1, y: -1)
                            .shadow(color: .black, radius: 0, x: 1, y: -1)
                            .shadow(color: .black, radius: 0, x: -1, y: 1)
                    }
                    
                    Spacer()
                    
                    // --- 2. ANIMATED HERO VISUAL (PATTERN CARDS) ---
                    ZStack {
                        // Left Card (Slightly behind and rotated)
                        PatternCard(baseColor: Color.red.opacity(0.8))
                            .rotationEffect(.degrees(isAnimating ? -15 : -5))
                            .offset(x: isAnimating ? -60 : -30, y: isAnimating ? 20 : 10)
                        
                        // Right Card (Slightly behind and rotated)
                        PatternCard(baseColor: Color.blue.opacity(0.8))
                            .rotationEffect(.degrees(isAnimating ? 15 : 5))
                            .offset(x: isAnimating ? 60 : 30, y: isAnimating ? 20 : 10)
                        
                        // Center Card (Front)
                        PatternCard(baseColor: Color.yellow.opacity(0.9))
                            .rotationEffect(.degrees(0))
                            .offset(y: isAnimating ? -10 : 0)
                    }
                    .frame(height: 220)
                    .onAppear {
                        // Triggers a smooth, endless floating animation when the screen loads
                        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                            isAnimating = true
                        }
                    }
                    
                    Spacer()
                    
                    // --- 3. DESCRIPTION TEXT ---
                    Text("Digitize the rich heritage of Yoruba Aṣọ Oke. Code your own traditional woven patterns and tailor them into authentic cultural garments.")
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 35)
                        .lineSpacing(6)
                        .opacity(0.8)
                    
                    Spacer()
                    
                    // --- 4. START NOW BUTTON ---
                    NavigationLink(destination: ContentView().navigationBarBackButtonHidden(true)) {
                        HStack {
                            Text("START WEAVING")
                            Image(systemName: "arrow.right")
                        }
                        .font(.system(size: 20, weight: .heavy, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.black)
                        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
                        .background(
                            Rectangle()
                                .fill(Color(white: 0.3))
                                .offset(x: 6, y: 6)
                        )
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

// --- HELPER VIEW: Stylized Pattern Card ---
// This acts as a visual teaser for the Aṣọ Oke patterns they will create later.
struct PatternCard: View {
    var baseColor: Color
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(baseColor)
                .border(Color.black, width: 4)
            
            // Abstract "Weave" lines to simulate the algorithmic thread logic
            VStack(spacing: 12) {
                ForEach(0..<8) { _ in
                    Rectangle().fill(Color.black.opacity(0.2)).frame(height: 6)
                }
            }
            HStack(spacing: 12) {
                ForEach(0..<6) { _ in
                    Rectangle().fill(Color.black.opacity(0.2)).frame(width: 6)
                }
            }
        }
        .frame(width: 130, height: 180)
        // Hard Neo-Brutalist shadow
        .background(Rectangle().fill(Color.black).offset(x: 8, y: 8))
    }
}
