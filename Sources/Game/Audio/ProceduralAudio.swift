import AVFoundation
import Foundation

/// All sound is synthesized at runtime: engine hum, pickup chime,
/// scan sweep, and impact noise. No external audio assets are required.
@MainActor
final class ProceduralAudio {
    private let engine = AVAudioEngine()
    private let engineNode = AVAudioPlayerNode()
    private let effectsNode = AVAudioPlayerNode()
    private let engineGain = AVAudioMixerNode()
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var started = false

    init() {
        engine.attach(engineNode)
        engine.attach(effectsNode)
        engine.attach(engineGain)
        engine.connect(engineNode, to: engineGain, format: nil)
        engine.connect(engineGain, to: engine.mainMixerNode, format: nil)
        engine.connect(effectsNode, to: engine.mainMixerNode, format: nil)
        engineGain.outputVolume = 0
        buffers["engine"] = makeEngineBuffer()
        buffers["pickup"] = makeTone(start: 880, end: 1_760, duration: 0.22, noise: 0)
        buffers["scan"] = makeTone(start: 320, end: 1_280, duration: 0.7, noise: 0.04)
        buffers["hit"] = makeTone(start: 120, end: 38, duration: 0.38, noise: 0.85)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func start() {
        guard !started else { return }
        started = true
        engine.prepare()
        try? engine.start()
        if let buffer = buffers["engine"] {
            engineNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
            engineNode.play()
        }
    }

    func update(throttle: Float, boosting: Bool, playing: Bool) {
        let volume: Float = playing ? 0.025 + throttle * 0.05 + (boosting ? 0.045 : 0) : 0
        engineGain.outputVolume = volume
    }

    func playPickup() { play("pickup", volume: 0.3) }
    func playScan() { play("scan", volume: 0.2) }
    func playHit() { play("hit", volume: 0.4) }

    private func play(_ name: String, volume: Float) {
        guard let buffer = buffers[name] else { return }
        effectsNode.volume = volume
        effectsNode.scheduleBuffer(buffer, at: nil, options: [])
    }

    private func format(sampleRate: Double = 44_100) -> AVAudioFormat {
        AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
    }

    private func makeEngineBuffer() -> AVAudioPCMBuffer {
        let format = format()
        let count = AVAudioFrameCount(format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buffer.frameLength = count
        let data = buffer.floatChannelData![0]
        for index in 0..<Int(count) {
            let time = Double(index) / format.sampleRate
            let pulse = sin(2 * .pi * 55 * time) * 0.5 + sin(2 * .pi * 110 * time) * 0.24 + sin(2 * .pi * 165 * time) * 0.1
            data[index] = Float(pulse * 0.32)
        }
        return buffer
    }

    private func makeTone(start: Double, end: Double, duration: Double, noise: Double) -> AVAudioPCMBuffer {
        let format = format()
        let count = AVAudioFrameCount(format.sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buffer.frameLength = count
        let data = buffer.floatChannelData![0]
        var seed: UInt64 = 0x5f3759df
        let fade = min(1, duration * 20)
        for index in 0..<Int(count) {
            let t = Double(index) / format.sampleRate
            let ratio = t / duration
            let frequency = start + (end - start) * ratio
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            let randomNoise = (Double(seed >> 40) / Double(1 << 24)) * 2 - 1
            let envelope = min(1, t / fade) * min(1, (duration - t) / fade)
            data[index] = Float((sin(2 * .pi * frequency * t) * (1 - noise) + randomNoise * noise) * envelope * 0.35)
        }
        return buffer
    }
}
