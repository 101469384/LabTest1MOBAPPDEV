//
//  ContentView.swift
//  LabTest1_Sofiia_Beliak
//
//  Created by Sofiia Beliak on 2026-02-18.
//

import SwiftUI
import Combine


struct ContentView: View {
    // Game state
    @State private var currentNumber: Int = Int.random(in: 2...200)
    @State private var correctCount: Int = 0
    @State private var wrongCount: Int = 0
    @State private var attempts: Int = 0
    
    // UI feedback
    @State private var showTick: Bool = false
    @State private var showCross: Bool = false
    @State private var locked: Bool = false
    
    // Dialog every 10 attempts
    @State private var showSummaryDialog: Bool = false
    
    // Timer: fires every 5 seconds
    private let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 28) {
                Spacer()
                
                Text("\(currentNumber)")
                    .font(.system(size: 72, weight: .regular, design: .serif))
                    .foregroundStyle(.teal)
                    .padding(.top, 30)
                
                VStack(spacing: 18) {
                    Button {
                        userAnswered(isPrimeSelected: true)
                    } label: {
                        Text("Prime")
                            .font(.system(size: 28, weight: .regular, design: .serif))
                            .foregroundStyle(.teal)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(locked)
                    
                    Button {
                        userAnswered(isPrimeSelected: false)
                    } label: {
                        Text("not Prime")
                            .font(.system(size: 28, weight: .regular, design: .serif))
                            .foregroundStyle(.teal)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(locked)
                }
                .padding(.horizontal, 40)
                //correct
                Spacer()
              
                HStack {
                    Text("Correct: \(correctCount)")
                    Spacer()
                    Text("Wrong: \(wrongCount)")
                }
                .font(.system(size: 14))
                .foregroundStyle(.gray)
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
            }
            

            VStack {
                Spacer()
                if showCross {
                    Image(systemName: "xmark")
                        .font(.system(size: 90, weight: .bold))
                        .foregroundStyle(.red)
                        .padding(.bottom, 140)
                        .transition(.scale)
                }
                if showTick {
                    Image(systemName: "checkmark")
                        .font(.system(size: 90, weight: .bold))
                        .foregroundStyle(.green)
                        .padding(.bottom, 140)
                        .transition(.scale)
                }
                Spacer()
            }
        }
  
        .onReceive(timer) { _ in
            if locked == false {
            //when user did not tap on time
                recordAttempt(isCorrect: false)
                showFeedback(isCorrect: false)
                nextRound()
            } else {
                //when user answered
                locked = false
                nextRound()
            }
        }
        //every 10 atempts
  
        .alert("Summary (10 attempts)", isPresented: $showSummaryDialog) {
            Button("ok") { }
        } message: {
            Text("Correct: \(correctCount)\nWrong: \(wrongCount)")
        }
    }
    
    private func userAnswered(isPrimeSelected: Bool) {
        guard locked == false else { return }
        locked = true
        
        let actualIsPrime = isPrime(currentNumber)
        let isCorrect = (isPrimeSelected == actualIsPrime)
        
        recordAttempt(isCorrect: isCorrect)
        showFeedback(isCorrect: isCorrect)
        
    }
    
    private func recordAttempt(isCorrect: Bool) {
        attempts += 1
        if isCorrect { correctCount += 1 } else { wrongCount += 1 }
        
        if attempts % 10 == 0 {
            showSummaryDialog = true
        }
    }
    
    private func showFeedback(isCorrect: Bool) {
        withAnimation(.easeInOut(duration: 0.15)) {
            showTick = isCorrect
            showCross = !isCorrect
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeInOut(duration: 0.15)) {
                showTick = false
                showCross = false
            }
        }
    }
    
    private func nextRound() {
        currentNumber = Int.random(in: 2...200)
    }
    
    private func isPrime(_ n: Int) -> Bool {
        if n < 2 { return false }
        if n == 2 { return true }
        if n % 2 == 0 { return false }
        var i = 3
        while i * i <= n {
            if n % i == 0 { return false }
            i += 2
        }
        return true
    }
}

#Preview {
    ContentView()
}

