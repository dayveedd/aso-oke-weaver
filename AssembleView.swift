import SwiftUI
import UniformTypeIdentifiers

struct AssembleView: View {
    let style: AsoStyle
    let patternGrid: [[Bool]]
    
    // Navigation / App State
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedGender: String = "MALE"
    @State private var feedbackMessage: String = "Drag an item onto the mannequin to begin!"
    
    // Persistence
    @State private var maleDressed: Set<String> = []
    @State private var femaleDressed: Set<String> = []
    
    // Completion Modal State
    @State private var showCompletionModal: Bool = false
    
    let maleSet = ["FÌLÀ", "AGBÁDÁ", "SÒKÒTÒ"]
    let femaleSet = ["GÈLÈ", "BÙBÁ", "ÌRÓ"]
    
    var body: some View {
        ZStack {
            Color(red: 0.98, green: 0.96, blue: 0.90).ignoresSafeArea()
            
            VStack(spacing: 15) {
                // --- 1. GENDER TABS ---
                HStack(spacing: 0) {
                    ForEach(["MALE", "FEMALE"], id: \.self) { gender in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { 
                                selectedGender = gender 
                            }
                        }) {
                            Text(gender)
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(selectedGender == gender ? Color.black : Color.white)
                                .foregroundColor(selectedGender == gender ? .white : .black)
                                .border(Color.black, width: 3)
                        }
                    }
                }
                .frame(maxWidth: 350)
                .padding(.horizontal)
                .padding(.top, 10)
                
                // --- 2. CULTURAL INSIGHT ---
                VStack(alignment: .leading, spacing: 5) {
                    Text("HERITAGE NOTE:")
                        .font(.system(size: 10, weight: .black))
                        .opacity(0.6)
                    Text(feedbackMessage)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 90)
                .background(Color.yellow.opacity(0.3))
                .border(Color.black, width: 2)
                .padding(.horizontal)
                
                // --- 3. THE MANNEQUIN DROP ZONE ---
                VStack(spacing: 8) {
                    ZStack {
                        Image(systemName: "person.fill")
                            .resizable()
                            .scaledToFit()
                            .opacity(0.05)
                            .frame(width: 200, height: 350)
                        
                        VStack(spacing: 5) { 
                            let currentDressed = selectedGender == "MALE" ? maleDressed : femaleDressed
                            
                            Group {
                                if currentDressed.contains("FÌLÀ") { garmentLayer(AbetijaFilaShape(), w: 100, h: 75, name: "FÌLÀ") }
                                if currentDressed.contains("GÈLÈ") { garmentLayer(GeleShape(), w: 140, h: 110, name: "GÈLÈ") }
                            }
                            
                            Group {
                                if currentDressed.contains("BÙBÁ") {
                                    BubaAssembledView(grid: patternGrid, style: style)
                                        .onTapGesture { removeGarment("BÙBÁ") }
                                }
                                if currentDressed.contains("AGBÁDÁ") {
                                    AgbadaAssembledView(grid: patternGrid, style: style)
                                        .onTapGesture { removeGarment("AGBÁDÁ") }
                                }
                            }
                            
                            Group {
                                if currentDressed.contains("ÌRÓ") { garmentLayer(IroShape(), w: 140, h: 180, name: "ÌRÓ") }
                                if currentDressed.contains("SÒKÒTÒ") { garmentLayer(SokotoShape(), w: 120, h: 200, name: "SÒKÒTÒ") }
                            }
                        }
                        .animation(.spring(), value: maleDressed)
                        .animation(.spring(), value: femaleDressed)
                    }
                    .frame(maxWidth: .infinity, minHeight: 500, maxHeight: 650)
                    .background(Color.white.opacity(0.4))
                    .border(Color.black, width: 4)
                    .contentShape(Rectangle()) 
                    .onDrop(of: [UTType.plainText.identifier], isTargeted: nil) { providers in
                        handleDrop(providers: providers)
                    }
                    
                    Text("Tap an item to remove outfit")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .opacity(0.6)
                }
                .padding(.horizontal)
                
                Spacer()
                
                // --- 4. DRAGGABLE INVENTORY ---
                VStack(spacing: 10) {
                    Text("Drag outfit to canvas")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            let currentItems = selectedGender == "MALE" ? maleSet : femaleSet
                            ForEach(currentItems, id: \.self) { item in
                                VStack(spacing: 10) {
                                    garmentThumbnail(for: item)
                                        .frame(width: 80, height: 80)
                                        .background(Color.white)
                                        .border(Color.black, width: 2)
                                        .onDrag { NSItemProvider(object: item as NSString) }
                                    
                                    Text(item)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.05))
                
                // --- 5. FINISH PROJECT BUTTON ---
                Button(action: {
                    withAnimation(.easeInOut) {
                        showCompletionModal = true
                    }
                    
                    HapticAndSoundManager.shared.playSound(.success)
                    HapticAndSoundManager.shared.generateSuccessHaptic()
                }) {
                    Text("FINISH PROJECT")
                        .font(.system(size: 18, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black)
                        .overlay(Rectangle().stroke(Color.black, lineWidth: 2))
                        .background(Rectangle().fill(Color(white: 0.3)).offset(x: 4, y: 4))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 20)
                .disabled(maleDressed.isEmpty && femaleDressed.isEmpty)
                .opacity((maleDressed.isEmpty && femaleDressed.isEmpty) ? 0.5 : 1.0)
            }
            .blur(radius: showCompletionModal ? 5 : 0)
            
            // --- 6. COMPLETION POP-UP MODAL ---
            if showCompletionModal {
                Color.black.opacity(0.4).ignoresSafeArea()
                    .onTapGesture {
                        withAnimation { showCompletionModal = false }
                    }
                
                VStack(spacing: 25) {
                    Text("🎉 PROJECT COMPLETE!")
                        .font(.system(size: 22, weight: .black, design: .monospaced))
                        .multilineTextAlignment(.center)
                    
                    Text("You have successfully woven and styled traditional Aṣọ Oke garments. Through this algorithmic journey, you've experienced the intricate artistry and rich heritage of Yoruba culture.")
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                    
                    Text("Whether it's the regal Agbádá or the elegant Ìró and Bùbá, you've proven that culture and code can be seamlessly stitched together.")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                    
                    HStack(spacing: 15) {
                        // CLOSE BUTTON
                        Button(action: {
                            withAnimation { showCompletionModal = false }
                            HapticAndSoundManager.shared.playSound(.tap)
                            HapticAndSoundManager.shared.generateHaptic(style: .light)
                        }) {
                            Text("CLOSE")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .border(Color.black, width: 2)
                        }
                        
                        // RESTART BUTTON
                        Button(action: {
                            withAnimation { showCompletionModal = false }
                            presentationMode.wrappedValue.dismiss()
                            HapticAndSoundManager.shared.playSound(.tap)
                            HapticAndSoundManager.shared.generateHaptic(style: .light)
                        }) {
                            Text("RESTART")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.black)
                                .border(Color.black, width: 2)
                        }
                    }
                    .padding(.top, 10)
                }
                .padding(30)
                .background(Color(red: 0.98, green: 0.96, blue: 0.90))
                .border(Color.black, width: 4)
                .background(Rectangle().fill(Color.black).offset(x: 8, y: 8))
                .padding(.horizontal, 30)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    // --- HELPER VIEWS & LOGIC ---
    
    private func removeGarment(_ name: String) {
        if selectedGender == "MALE" { maleDressed.remove(name) }
        else { femaleDressed.remove(name) }
        feedbackMessage = "Removed the \(name). What will you add instead?"
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else { return false }
        
        provider.loadObject(ofClass: NSString.self) { item, _ in
            guard let itemName = item as? String else { return }
            DispatchQueue.main.async {
                let isMaleItem = maleSet.contains(itemName)
                let isFemaleItem = femaleSet.contains(itemName)
                
                if (selectedGender == "MALE" && isMaleItem) {
                    maleDressed.insert(itemName)
                    updateFeedback(for: itemName)
                    
                    HapticAndSoundManager.shared.playSound(.drop)
                    HapticAndSoundManager.shared.generateHaptic(style: .heavy)
                } else if (selectedGender == "FEMALE" && isFemaleItem) {
                    femaleDressed.insert(itemName)
                    updateFeedback(for: itemName)
                    
                    HapticAndSoundManager.shared.playSound(.drop)
                    HapticAndSoundManager.shared.generateHaptic(style: .heavy)
                } else {
                    feedbackMessage = "Incorrect! The \(itemName) is traditionally part of the \(isMaleItem ? "MALE" : "FEMALE") attire."
                }
            }
        }
        return true
    }
    
    private func updateFeedback(for item: String) {
        let currentDressed = selectedGender == "MALE" ? maleDressed : femaleDressed
        
        if selectedGender == "MALE" && currentDressed.count == 3 {
            feedbackMessage = "Agbádá Set Complete! This 'Grand Boubou' represents dignity and power. It's the ultimate ceremonial attire for Yoruba men."
            return
        } else if selectedGender == "FEMALE" && currentDressed.count == 3 {
            feedbackMessage = "Ìró and Bùbá Complete! This silhouette is the standard of elegance, with the Gèlè acting as a queenly crown."
            return
        }
        
        switch item {
        case "AGBÁDÁ": feedbackMessage = "Agbádá represents prestige. Its wide sleeves allow for air circulation—a clever design for the warm Nigerian climate."
        case "FÌLÀ": feedbackMessage = "The Fìlà is essential. It is worn with a deliberate tilt to the left or right, which can signal the wearer's marital status!"
        case "GÈLÈ": feedbackMessage = "The Gèlè is a symbol of celebration. The complexity and height of the pleats show off the skill of the weaver."
        case "BÙBÁ": feedbackMessage = "The Bùbá is the foundation top. It's designed to be loose and airy for maximum comfort."
        case "ÌRÓ": feedbackMessage = "The Ìró (wrapper) is all about the art of the tie, representing modesty and traditional grace."
        case "SÒKÒTÒ": feedbackMessage = "Sòkòtò are cut wide for mobility, reflecting the active, social nature of Yoruba community life."
        default: feedbackMessage = "Excellent choice! The \(item) complements the Aṣọ Oke pattern perfectly."
        }
    }
    
    @ViewBuilder
    func garmentThumbnail(for item: String) -> some View {
        switch item {
        case "FÌLÀ": AbetijaFilaShape().fill(style.baseColor).padding(5)
        case "GÈLÈ": GeleShape().fill(style.baseColor).padding(5)
        case "AGBÁDÁ": AgbadaShape().fill(style.baseColor).padding(5)
        case "BÙBÁ": Image(systemName: "tshirt.fill").resizable().scaledToFit().foregroundColor(style.baseColor).padding(5)
        case "ÌRÓ": IroShape().fill(style.baseColor).padding(5)
        case "SÒKÒTÒ": SokotoShape().fill(style.baseColor).padding(5)
        default: EmptyView()
        }
    }
    
    func garmentLayer<S: Shape>(_ shape: S, w: CGFloat, h: CGFloat, name: String) -> some View {
        StitchedFabric(grid: patternGrid, style: style)
            .mask(shape)
            .overlay(shape.stroke(Color.black, lineWidth: 2))
            .frame(width: w, height: h)
            .onTapGesture { removeGarment(name) }
    }
}

// Buba for the Dress-Up screen
struct BubaAssembledView: View {
    let grid: [[Bool]]
    let style: AsoStyle
    var body: some View {
        StitchedFabric(grid: grid, style: style)
            .mask(Image(systemName: "tshirt.fill").resizable().scaledToFit())
            .overlay(Image(systemName: "tshirt").resizable().scaledToFit().font(.system(size: 150, weight: .bold)))
            .frame(width: 150, height: 150)
            .drawingGroup()
    }
}

//AgbadaAssembledView uses lineWidth: 2 for the mannequin scale
struct AgbadaAssembledView: View {
    let grid: [[Bool]]
    let style: AsoStyle
    var body: some View {
        ZStack {
            StitchedFabric(grid: grid, style: style)
                .mask(AgbadaShape())
            LinearGradient(
                gradient: Gradient(colors: [Color(white: 0.15), Color.black, Color(white: 0.25)]),
                startPoint: .top, endPoint: .bottom
            ).mask(AgbadaChestShape())
            AgbadaShape().stroke(Color.black, lineWidth: 2)
        }
        .frame(width: 250, height: 250)
        .drawingGroup()
    }
}
