import SwiftUI

// MARK: - Confetti Shape Types
enum ConfettiShape: CaseIterable {
    case circle
    case square
    case triangle
    case diamond
    
    var shape: AnyShape {
        switch self {
        case .circle:
            return AnyShape(Circle())
        case .square:
            return AnyShape(Rectangle())
        case .triangle:
            return AnyShape(Triangle())
        case .diamond:
            return AnyShape(Diamond())
        }
    }
}

// MARK: - Custom Shapes
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Confetti Particle Model
struct ConfettiParticle: Identifiable {
    let id = UUID()
    let shape: ConfettiShape
    let color: Color
    var position: CGPoint
    var velocity: CGVector
    var rotation: Double
    var rotationVelocity: Double
    var scale: Double
    var opacity: Double
    var life: Double // 0.0 to 1.0
    
    init(shape: ConfettiShape, color: Color, position: CGPoint) {
        self.shape = shape
        self.color = color
        self.position = position
        self.velocity = CGVector(
            dx: Double.random(in: -200...200),
            dy: Double.random(in: -300...(-100))
        )
        self.rotation = Double.random(in: 0...360)
        self.rotationVelocity = Double.random(in: -360...360)
        self.scale = Double.random(in: 0.5...1.2)
        self.opacity = 1.0
        self.life = 1.0
    }
}

// MARK: - Confetti Animation View
struct ConfettiAnimationView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var animationTimer: Timer?
    
    let colors: [Color] = [
        Color(red: 1.0, green: 0.58, blue: 0.0), // #FF9500
        Color(red: 0.16, green: 0.67, blue: 0.49), // #2AAC7E
        Color(red: 0.05, green: 0.05, blue: 0.5), // #0D0D80
        Color(red: 1.0, green: 0.23, blue: 0.19), // #FF3B30
        Color(red: 0.0, green: 0.48, blue: 0.65), // #007AFF
        Color(red: 0.55, green: 0.27, blue: 0.75), // #8E44AD
        Color(red: 0.95, green: 0.77, blue: 0.06), // #F39C12
    ]
    
    let particleCount: Int
    let duration: Double
    
    init(particleCount: Int = 50, duration: Double = 3.0) {
        self.particleCount = particleCount
        self.duration = duration
    }
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                particle.shape.shape
                    .fill(particle.color)
                    .frame(width: 8, height: 8)
                    .scaleEffect(particle.scale)
                    .opacity(particle.opacity)
                    .rotationEffect(.degrees(particle.rotation))
                    .position(particle.position)
            }
        }
        .onAppear {
            startAnimation()
        }
        .onDisappear {
            stopAnimation()
        }
    }
    
    private func startAnimation() {
        // Create initial particles
        createParticles()
        
        // Start animation timer
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
            updateParticles()
        }
        
        // Auto-remove after duration
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            stopAnimation()
        }
    }
    
    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
    
    private func createParticles() {
        particles = (0..<particleCount).map { _ in
            let shape = ConfettiShape.allCases.randomElement()!
            let color = colors.randomElement()!
            let position = CGPoint(
                x: Double.random(in: 0...UIScreen.main.bounds.width),
                y: -50
            )
            return ConfettiParticle(shape: shape, color: color, position: position)
        }
    }
    
    private func updateParticles() {
        let gravity: Double = 500
        let airResistance: Double = 0.99
        
        for i in particles.indices {
            // Update physics
            particles[i].velocity.dy += gravity * (1/60)
            particles[i].velocity.dx *= airResistance
            particles[i].velocity.dy *= airResistance
            
            // Update position
            particles[i].position.x += particles[i].velocity.dx * (1/60)
            particles[i].position.y += particles[i].velocity.dy * (1/60)
            
            // Update rotation
            particles[i].rotation += particles[i].rotationVelocity * (1/60)
            
            // Update life and opacity
            particles[i].life -= 1/60/duration
            particles[i].opacity = max(0, particles[i].life)
            
            // Add some wind effect
            particles[i].velocity.dx += Double.random(in: -20...20)
        }
        
        // Remove dead particles
        particles.removeAll { $0.life <= 0 }
    }
}

// MARK: - Confetti Overlay View
struct ConfettiOverlayView: View {
    @Binding var isPresented: Bool
    let particleCount: Int
    let duration: Double
    
    init(isPresented: Binding<Bool>, particleCount: Int = 50, duration: Double = 3.0) {
        self._isPresented = isPresented
        self.particleCount = particleCount
        self.duration = duration
    }
    
    var body: some View {
        if isPresented {
            ZStack {
                // Transparent background
                Color.clear
                    .ignoresSafeArea()
                
                // Confetti animation
                ConfettiAnimationView(particleCount: particleCount, duration: duration)
                    .ignoresSafeArea()
            }
            .onAppear {
                // Auto-dismiss after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    isPresented = false
                }
            }
        }
    }
}

// MARK: - Confetti Manager
@MainActor
class ConfettiManager: ObservableObject {
    static let shared = ConfettiManager()
    
    @Published var isConfettiActive = false
    @Published var particleCount = 50
    @Published var duration = 3.0
    
    private init() {}
    
    func triggerConfetti(particleCount: Int = 50, duration: Double = 3.0) {
        self.particleCount = particleCount
        self.duration = duration
        self.isConfettiActive = true
    }
    
    func stopConfetti() {
        self.isConfettiActive = false
    }
}

// MARK: - View Extension for Easy Confetti
extension View {
    func confettiOverlay() -> some View {
        self.overlay(
            ConfettiOverlayWrapper()
        )
    }
    
    func triggerConfetti(particleCount: Int = 50, duration: Double = 3.0) {
        ConfettiManager.shared.triggerConfetti(particleCount: particleCount, duration: duration)
    }
}

// MARK: - Confetti Overlay Wrapper
struct ConfettiOverlayWrapper: View {
    @StateObject private var confettiManager = ConfettiManager.shared
    
    var body: some View {
        ConfettiOverlayView(
            isPresented: $confettiManager.isConfettiActive,
            particleCount: confettiManager.particleCount,
            duration: confettiManager.duration
        )
    }
}