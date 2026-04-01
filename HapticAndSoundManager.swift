import SwiftUI

import AVFoundation

class HapticAndSoundManager {
    // Singleton instance so I can call it anywhere
    static let shared = HapticAndSoundManager()
    var player: AVAudioPlayer?
    
    // Using the macOS sounds dragged into Xcode
    enum SoundEffect: String {
        case tap = "Pop"       
        case switchTab = "Tink" 
        case drop = "Glass"    
        case success = "Hero" 
    }
    
    func playSound(_ effect: SoundEffect) {
        guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "aiff") else { return }
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }
    
    // --- HAPTIC VIBRATIONS ---
    func generateHaptic(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func generateSuccessHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
