// xcode: set sdk=iOS

//
//  MainActivity.swift
//  
//
//  Created by Yaroslav Nyko on 19.12.2026..
//
import SwiftUI


struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 60))
                .foregroundStyle(.brown)

            Text("Hello, SwiftUI!")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("My first iOS application")
                .foregroundStyle(.secondary)

            Button("Get Started") {
                print("Button clicked")
            }
            .padding()
            .background(.brown)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
