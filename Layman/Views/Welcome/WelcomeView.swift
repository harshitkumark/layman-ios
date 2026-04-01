//
//  WelcomeView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct WelcomeView: View {

    // MARK: - State

    @State private var showAuth = false
    @State private var dragOffset: CGFloat = 0
    @State private var logoScale: CGFloat = 0.7
    @State private var sloganOpacity: Double = 0
    @State private var pillOpacity: Double = 0
    @State private var arrowBounce: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                // ── Background gradient ──
                LinearGradient.welcomeGradient
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    Spacer()
                        .frame(height: 80)

                    // ── Logo — top area ──
                    Text("Layman")
                        .font(.system(size: 50, weight: .black))
                        .foregroundColor(.black)
                        .scaleEffect(logoScale)
                        .onAppear {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                                logoScale = 1.0
                            }
                        }

                    Spacer()

                    // ── Slogan block — center ──
                    VStack(spacing: 4) {
                        Text("Business,")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.black)

                        Text("tech & startups")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.black)

                        Text("made simple")
                            .font(.system(size: 38, weight: .bold))
                            .italic()
                            .foregroundColor(Color.accentOrange)
                    }
                    .opacity(sloganOpacity)
                    .onAppear {
                        withAnimation(.easeIn(duration: 0.8).delay(0.3)) {
                            sloganOpacity = 1.0
                        }
                    }

                    Spacer()
                    Spacer()

                    // ── Swipe pill — bottom 15% ──
                    swipePill
                        .opacity(pillOpacity)
                        .onAppear {
                            withAnimation(.easeIn(duration: 0.6).delay(0.6)) {
                                pillOpacity = 1.0
                            }
                        }

                    Spacer()
                        .frame(height: 60)
                }
                .padding(.horizontal, 32)
            }
            .navigationDestination(isPresented: $showAuth) {
                AuthView()
            }
            .navigationBarHidden(true)
            .onAppear {
                // Reset state when returning from sign-out
                dragOffset = 0
                showAuth = false
            }
        }
    }

    // MARK: - Swipe Pill Component

    private var swipePill: some View {
        ZStack {
            // Pill background — solid burnt orange
            Capsule()
                .fill(Color(hex: "C4653A"))
                .frame(height: 56)

            HStack(spacing: 12) {
                // Arrow circle
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 40, height: 40)

                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                        .offset(x: arrowBounce ? 4 : 0)
                        .onAppear {
                            withAnimation(
                                .easeInOut(duration: 0.8)
                                .repeatForever(autoreverses: true)
                            ) {
                                arrowBounce = true
                            }
                        }
                }
                .offset(x: dragOffset)

                Text("Swipe to get started")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .opacity(1 - Double(dragOffset / 120))

                Spacer()
            }
            .padding(.horizontal, 8)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.translation.width > 0 {
                        dragOffset = min(value.translation.width, 200)
                    }
                }
                .onEnded { value in
                    if value.translation.width > 100 {
                        // Threshold met → navigate
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            dragOffset = 200
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            HapticManager.success()
                            showAuth = true
                        }
                    } else {
                        // Snap back
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            dragOffset = 0
                        }
                    }
                }
        )
    }
}

#Preview {
    WelcomeView()
}
