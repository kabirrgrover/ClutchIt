//
//  TermsAcceptanceView.swift
//  CampNou
//
//  Simplified Terms of Service acceptance - users can read or just agree quickly
//  Updated: August 29, 2025
//

import SwiftUI

struct TermsAcceptanceView: View {
    let onAccept: () -> Void
    @State private var userAccepted = false
    @State private var showTermsDetail = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Header
            VStack(spacing: 24) {
                Image(systemName: "doc.text")
                    .font(.system(size: 70))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.brandBlue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                VStack(spacing: 16) {
                    Text("Terms & Conditions")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Please review and accept our terms to continue using ClutchIt")
                        .font(.body)
                        .foregroundColor(.indicatorInactive)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            }
            
            Spacer()
            
            // Quick Summary
            VStack(spacing: 20) {
                Text("Key Points:")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.white)
                
                VStack(spacing: 12) {
                    summaryPoint("Track sports, connect with fans, share your passion")
                    summaryPoint("Be respectful - no harassment or hate speech")
                    summaryPoint("Expressive sports language is welcome")
                    summaryPoint("Your data stays private and secure")
                    summaryPoint("Delete your account anytime")
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            // Actions
            VStack(spacing: 20) {
                // Read Full Terms Button
                Button {
                    showTermsDetail = true
                } label: {
                    HStack {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("Read Full Terms & Conditions")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.brandBlue)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 24)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.brandBlue.opacity(0.5), lineWidth: 1)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.brandBlue.opacity(0.1))
                            )
                    )
                }
                
                // Acceptance Section
                VStack(spacing: 16) {
                    // Checkbox with simplified text
                    HStack(alignment: .top, spacing: 16) {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                userAccepted.toggle()
                            }
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(userAccepted ? Color.brandBlue : Color.indicatorInactive, lineWidth: 2)
                                    .frame(width: 28, height: 28)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(userAccepted ? Color.brandBlue.opacity(0.2) : Color.clear)
                                    )
                                
                                if userAccepted {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.brandBlue)
                                        .scaleEffect(userAccepted ? 1.0 : 0.1)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: userAccepted)
                                }
                            }
                        }
                        
                        Text("I agree to the Terms of Service and Privacy Policy")
                            .font(.body.weight(.medium))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 32)
                    
                    // Continue Button
                    Button {
                        onAccept()
                    } label: {
                        HStack {
                            Text("Get Started")
                                .font(.headline.bold())
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title2)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(userAccepted ? Color.brandBlue : Color.indicatorInactive)
                        )
                        .shadow(
                            color: userAccepted ? Color.brandBlue.opacity(0.3) : Color.clear,
                            radius: 15,
                            y: 5
                        )
                    }
                    .disabled(!userAccepted)
                    .padding(.horizontal, 32)
                    .animation(.easeInOut(duration: 0.3), value: userAccepted)
                }
            }
            
            Spacer()
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
        .sheet(isPresented: $showTermsDetail) {
            FullTermsView()
        }
    }
    
    private func summaryPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.brandBlue)
                .font(.system(size: 16))
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.indicatorInactive)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
    }
}

// MARK: - Full Terms Detail View (unchanged)
struct FullTermsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("ClutchIt Terms of Service")
                            .font(.title.bold())
                            .foregroundColor(.white)
                        
                        Text("Effective Date: August 29, 2025")
                            .font(.caption)
                            .foregroundColor(.indicatorInactive)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        // Here you would embed the full terms content
                        Text("The complete terms of service document would be displayed here, including all sections about user accounts, content policies, privacy, AI features, account deletion rights, and more.")
                            .font(.body)
                            .foregroundColor(.indicatorInactive)
                            .italic()
                        
                        Text("Note: Implement full terms rendering from the markdown artifact")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(24)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("Terms of Service")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandBlue)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

#if DEBUG
struct TermsAcceptanceView_Previews: PreviewProvider {
    static var previews: some View {
        TermsAcceptanceView {
            print("Terms accepted")
        }
        .preferredColorScheme(.dark)
    }
}
#endif

// MARK: - Full Terms Detail View
struct FullTermsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // This would contain the full terms text
                    // For now, showing a placeholder that references the markdown artifact
                    VStack(alignment: .leading, spacing: 16) {
                        Text("ClutchIt Terms of Service")
                            .font(.title.bold())
                            .foregroundColor(.white)
                        
                        Text("Effective Date: August 29, 2025")
                            .font(.caption)
                            .foregroundColor(.indicatorInactive)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        // Here you would embed the full terms content
                        // from the markdown artifact above
                        Text("The complete terms of service document would be displayed here, including all sections about user accounts, content policies, privacy, AI features, account deletion rights, and more.")
                            .font(.body)
                            .foregroundColor(.indicatorInactive)
                            .italic()
                        
                        Text("Note: Implement full terms rendering from the markdown artifact")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding(24)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("Terms of Service")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.brandBlue)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

#if DEBUG
struct TermsAcceptanceView_Previews: PreviewProvider {
    static var previews: some View {
        TermsAcceptanceView {
            print("Terms accepted")
        }
        .preferredColorScheme(.dark)
    }
}
#endif