//
//  HomeView.swift
//  clipit
//
//  Created by Vasili Dallas on 7/12/26.
//  Last modified on 7/19/26

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var clipEngine = ClipEngine()
    var body: some View {
        VStack {
            //clip button
            if #available(iOS 26.0, *) {
                Button {
                    print("Clip!")
                } label: {
                    Image(systemName: "movieclapper.fill")
                        .font(.system(size: 60))
                        .frame(width: 180, height: 180)
                }
                .buttonStyle(.glass)
                .clipShape(Circle())
            } else {
                // Fallback on earlier versions
                // why is everything blue??
                Button {
                    print("Clip!")
                } label: {
                    Image(systemName: "movieclapper.fill")
                        .font(.system(size: 60))
                        .frame(width: 180, height: 180)
                }
                .clipShape(Circle())
                .buttonStyle(.automatic)
            }
            
            // mic on off button
            if #available(iOS 26.0, *) {
                micToggleButton
                    .buttonStyle(.glass)
                    .clipShape(Capsule())
            } else {
                micToggleButton
                    .buttonStyle(.automatic)
                    .clipShape(Capsule())
                // Fallback on earlier versions
            }
            /* Text("Home") .offset(y: -300) */
            
        }
    }

    private var micToggleButton: some View {
        Button {
            Task {
                if clipEngine.isListening {
                    clipEngine.stopListening()
                } else {
                    await clipEngine.startListening(clipDurationInSecs: 30)
                }
            }
        } label: {
            HStack {
                Image(systemName: clipEngine.isListening ? "microphone.fill" : "microphone.slash.fill")
                Text(clipEngine.isListening ? "Microphone On" : "Microphone Off")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}
