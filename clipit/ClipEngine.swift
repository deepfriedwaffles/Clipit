//
//  ClipEngine.swift
//  clipit
//
//  Created by Vasili Dallas on 7/16/26.
//  Last modified on 12/19/26

import AVFoundation
import Observation
let audioEngine = AVAudioEngine()

@Observable final class ClipEngine {
    public var isTapInstalled = false
    public var isListening = false
    
    func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker, /*.allowBluetoothHFP*/])
            try session.setActive(true)
        } catch {
            fatalError("Failed to configure and activate session.")
        }
    }
    //https://developer.apple.com/documentation/AVFAudio/capturing-stereo-audio-from-built-in-microphones
    
    func startListening(clipDurationInSecs: Int) async {
        guard !isListening else { return }
        // bug: accidentally starting the engine twice crashes. this guard should stop that from happening
        // need a checklist so in order do these thinfs:
        // 1. perm check
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            break
        case .denied:
            // TODO: prompt the user to open settings
            return
        case .undetermined:
            let granted = await AVAudioApplication.requestRecordPermission()
            guard granted else { return }
        @unknown default:
            <#fatalError()#>
        }
        // 2. activate session
        setupAudioSession()
        enableBuiltInMic()
        // 3. define inputnode and format
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        /* !!! */ let sampleRate = format.sampleRate //whatever it may be...
        // 4. install tap and start engine
        installInputTap(on: inputNode, format: format)
        isTapInstalled = true
        do {
            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
        } catch {
            stopListening()
            print("audio engine still cannot start: \(error)")
        }
    }
    
    // some more functions ⬇️⬇️⬇️⬇️⬇️⬇️⬇️
    func stopListening() {
        if isTapInstalled {
            audioEngine.inputNode.removeTap(onBus: 0)
            isTapInstalled = false
        }
        
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        isListening = false
    }
    
    nonisolated func installInputTap(on inputNode: AVAudioInputNode, format: AVAudioFormat) {
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { buffer, _ in
            // Audio buffers arrive here i think
        }
    }
    private func enableBuiltInMic() {
        // Get the shared audio session.
        let session = AVAudioSession.sharedInstance()
        
        // Find the built-in microphone input.
        guard let availableInputs = session.availableInputs,
              let builtInMicInput = availableInputs.first(where: { $0.portType == .builtInMic }) else {
            print("WHERE IS THE MICROPHONE???")
            return
        }
        
        // Make the built-in microphone input the preferred input.
        do {
            try session.setPreferredInput(builtInMicInput)
        } catch {
            print("cannot set the built-in mic as the preferred input.")
        }
        
        // the rolling buffer
        var bufferQueue: [AVAudioPCMBuffer] = []
        var totalFrameCount: AVAudioFrameCount = 0
    }
}
