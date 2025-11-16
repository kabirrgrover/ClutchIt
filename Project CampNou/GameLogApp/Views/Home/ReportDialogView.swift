//
//  ReportDialogView.swift
//  CampNou
//
//  Report content dialog with comprehensive options
//  Created for App Store compliance - User safety
//

import SwiftUI

struct ReportDialogView: View {
    let title: String
    let subtitle: String
    let onReport: (ReportType, String) async -> Void
    let onBlock: (() async -> Void)?
    let onCancel: () -> Void
    
    @State private var selectedReportType: ReportType = .spam
    @State private var additionalDetails = ""
    @State private var isSubmitting = false
    @State private var showBlockOption = true
    
    // Character limit for additional details
    private let maxDetailsLength = 500
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Report Type Selection
                    reportTypeSection
                    
                    // Additional Details
                    additionalDetailsSection
                    
                    // Block Option
                    if let onBlock = onBlock {
                        blockOptionSection(onBlock: onBlock)
                    }
                    
                    // Community Guidelines Reminder
                    guidelinesSection
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .navigationTitle("Report Content")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Submit") {
                        Task {
                            await submitReport()
                        }
                    }
                    .foregroundColor(.brandBlue)
                    .fontWeight(.semibold)
                    .disabled(isSubmitting || additionalDetails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .background(Color.backgroundPrimary)
        }
        .disabled(isSubmitting)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.shield")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.indicatorInactive)
                }
                
                Spacer()
            }
            
            Divider()
                .background(Color.white.opacity(0.2))
        }
    }
    
    private var reportTypeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What's the issue?")
                .font(.headline)
                .foregroundColor(.white)
            
            LazyVStack(spacing: 12) {
                ForEach(ReportType.allCases, id: \.self) { reportType in
                    ReportTypeRow(
                        reportType: reportType,
                        isSelected: selectedReportType == reportType,
                        onSelect: {
                            selectedReportType = reportType
                        }
                    )
                }
            }
        }
    }
    
    private var additionalDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Additional details")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Please provide specific information about what happened. This helps our moderation team make better decisions.")
                .font(.subheadline)
                .foregroundColor(.indicatorInactive)
            
            TextField("Describe what happened...", text: $additionalDetails, axis: .vertical)
                .textFieldStyle(ReportTextFieldStyle())
                .lineLimit(6...10)
                .onChange(of: additionalDetails) { _, newValue in
                    if newValue.count > maxDetailsLength {
                        additionalDetails = String(newValue.prefix(maxDetailsLength))
                    }
                }
            
            HStack {
                Spacer()
                Text("\(additionalDetails.count)/\(maxDetailsLength)")
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
            }
        }
    }
    
    private func blockOptionSection(onBlock: @escaping () async -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Toggle("Also block this user", isOn: $showBlockOption)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
            }
            
            if showBlockOption {
                Text("You won't see content from this user anymore. They won't be notified.")
                    .font(.caption)
                    .foregroundColor(.indicatorInactive)
                    .padding(.leading, 16)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var guidelinesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Community Guidelines")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.brandBlue)
            
            Text("We don't allow harassment, hate speech, spam, or inappropriate content. Reports are reviewed within 24 hours and appropriate action is taken.")
                .font(.caption)
                .foregroundColor(.indicatorInactive)
                .lineSpacing(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.brandBlue.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.brandBlue.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private func submitReport() async {
        isSubmitting = true
        defer { isSubmitting = false }
        
        // Submit the report
        await onReport(selectedReportType, additionalDetails)
        
        // Block user if requested
        if showBlockOption, let onBlock = onBlock {
            await onBlock()
        }
    }
}

// MARK: - Report Type Row

private struct ReportTypeRow: View {
    let reportType: ReportType
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button {
            onSelect()
        } label: {
            HStack(spacing: 12) {
                // Selection indicator
                ZStack {
                    Circle()
                        .stroke(isSelected ? Color.brandBlue : Color.indicatorInactive, lineWidth: 2)
                        .frame(width: 20, height: 20)
                    
                    if isSelected {
                        Circle()
                            .fill(Color.brandBlue)
                            .frame(width: 12, height: 12)
                    }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(reportType.displayName)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(reportType.description)
                        .font(.caption)
                        .foregroundColor(.indicatorInactive)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.brandBlue.opacity(0.1) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isSelected ? Color.brandBlue : Color.white.opacity(0.1),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Custom Text Field Style

private struct ReportTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .foregroundColor(.white)
    }
}

#if DEBUG
struct ReportDialogView_Previews: PreviewProvider {
    static var previews: some View {
        ReportDialogView(
            title: "Report User",
            subtitle: "Report @johndoe for violating community guidelines",
            onReport: { type, details in
                print("Report: \(type.displayName) - \(details)")
            },
            onBlock: {
                print("Block user")
            },
            onCancel: {
                print("Cancel")
            }
        )
        .preferredColorScheme(.dark)
    }
}
#endif