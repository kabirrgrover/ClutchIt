//
//  FollowRequestRow.swift
//  CampNou
//
//  Follow request row component
//  Created: July 15, 2025
//

import SwiftUI

struct FollowRequestRow: View {
    let request: FollowRequest
    let onAccept: () async -> Void
    let onDecline: () async -> Void
    let onTapProfile: () async -> Void
    
    @State private var isProcessing = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Profile header
            ProfileHeaderButton(
                request: request,
                onTap: { Task { await onTapProfile() } }
            )
            
            // Action buttons
            ActionButtonsRow(
                isProcessing: isProcessing,
                onAccept: {
                    Task {
                        isProcessing = true
                        await onAccept()
                        isProcessing = false
                    }
                },
                onDecline: {
                    Task {
                        isProcessing = true
                        await onDecline()
                        isProcessing = false
                    }
                }
            )
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.brandBlue.opacity(0.1), lineWidth: 1)
                )
        )
        .listRowBackground(Color.backgroundPrimary)
    }
}

// MARK: - Profile Header Button
private struct ProfileHeaderButton: View {
    let request: FollowRequest
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: request.fromUserAvatar ?? "")) { phase in
                    if let img = phase.image {
                        img.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundColor(.brandBlue)
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.brandBlue.opacity(0.3), lineWidth: 2)
                )
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Follow Request")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.brandBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.brandBlue.opacity(0.1))
                            )
                        
                        Spacer()
                        
                        Text(request.createdAt.dateValue(), style: .relative)
                            .font(.caption)
                            .foregroundColor(.indicatorInactive)
                    }
                    
                    Text(request.fromUserName)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                    
                    Text("Wants to follow you")
                        .font(.subheadline)
                        .foregroundColor(.indicatorInactive)
                    
                    Text("Tap to view profile")
                        .font(.caption)
                        .foregroundColor(.brandBlue)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.indicatorInactive)
                    .font(.caption.weight(.medium))
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Action Buttons Row
private struct ActionButtonsRow: View {
    let isProcessing: Bool
    let onAccept: () -> Void
    let onDecline: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button("Accept", action: onAccept)
                .buttonStyle(PrimaryActionButtonStyle(isProcessing: isProcessing))
                .disabled(isProcessing)
            
            Button("Decline", action: onDecline)
                .buttonStyle(SecondaryActionButtonStyle(isProcessing: isProcessing))
                .disabled(isProcessing)
        }
    }
}

// MARK: - Button Styles
private struct PrimaryActionButtonStyle: ButtonStyle {
    let isProcessing: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            if isProcessing {
                ProgressView()
                    .scaleEffect(0.8)
                    .tint(.white)
            } else {
                Image(systemName: "checkmark")
                configuration.label
            }
        }
        .font(.subheadline.weight(.semibold))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.brandBlue)
        .foregroundColor(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

private struct SecondaryActionButtonStyle: ButtonStyle {
    let isProcessing: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            if isProcessing {
                ProgressView()
                    .scaleEffect(0.8)
            } else {
                Image(systemName: "xmark")
                configuration.label
            }
        }
        .font(.subheadline.weight(.semibold))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.clear)
        .foregroundColor(.indicatorInactive)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.indicatorInactive.opacity(0.3), lineWidth: 1)
        )
        .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}