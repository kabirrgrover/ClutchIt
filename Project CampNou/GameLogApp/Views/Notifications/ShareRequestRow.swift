//
//  ShareRequestRow.swift
//  CampNou
//
//  Share request row component
//  Created: July 15, 2025
//

import SwiftUI

struct ShareRequestRow: View {
    let request: ShareRequest
    let onAccept: () async -> Void
    let onDecline: () async -> Void
    
    @State private var isProcessing = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with list info
            ShareRequestHeader(request: request)
            
            // Action buttons
            ShareActionButtons(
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
                        .stroke(Color.purple.opacity(0.1), lineWidth: 1)
                )
        )
        .listRowBackground(Color.backgroundPrimary)
    }
}

// MARK: - Share Request Header
private struct ShareRequestHeader: View {
    let request: ShareRequest
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("List Share Request")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.purple)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(Color.purple.opacity(0.1))
                    )
                
                Spacer()
                
                Text(request.createdAt.dateValue(), style: .relative)
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
            }
            
            Text("\(request.fromUserName) wants to share")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("\"\(request.listTitle)\"")
                .font(.subheadline.weight(.medium))
                .foregroundColor(.brandBlue)
            
            HStack {
                Image(systemName: permissionIcon(for: request.permission))
                    .foregroundColor(.purple)
                Text("Permission: \(request.permission.displayName)")
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
            }
            
            if let message = request.message, !message.isEmpty {
                Text("\"\(message)\"")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .italic()
                    .padding(.top, 4)
            }
        }
    }
    
    private func permissionIcon(for permission: SharePermission) -> String {
        switch permission {
        case .view: return "eye"
        case .edit: return "pencil"
        case .admin: return "crown"
        }
    }
}

// MARK: - Share Action Buttons
private struct ShareActionButtons: View {
    let isProcessing: Bool
    let onAccept: () -> Void
    let onDecline: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button("Accept", action: onAccept)
                .buttonStyle(ShareAcceptButtonStyle(isProcessing: isProcessing))
                .disabled(isProcessing)
            
            Button("Decline", action: onDecline)
                .buttonStyle(ShareDeclineButtonStyle(isProcessing: isProcessing))
                .disabled(isProcessing)
        }
    }
}

// MARK: - Share Button Styles
private struct ShareAcceptButtonStyle: ButtonStyle {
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
        .background(Color.purple)
        .foregroundColor(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

private struct ShareDeclineButtonStyle: ButtonStyle {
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