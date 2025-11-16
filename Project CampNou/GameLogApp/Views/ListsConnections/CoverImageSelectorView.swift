//
//  CoverImageSelectorView.swift
//  CampNou
//
//  Sheet for selecting a custom cover image for a GameList.
//  Organized by categories with search functionality.
//
import SwiftUI

struct CoverImageSelectorView: View {
    @Binding var isPresented: Bool
    @Binding var selectedCover: CoverImage?
    
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)
    
    private var categories: [String] {
        let allCategories = CoverImage.predefinedCovers.map(\.category)
        return ["All"] + Array(Set(allCategories)).sorted()
    }
    
    private var filteredCovers: [CoverImage] {
        var covers = CoverImage.predefinedCovers
        
        // Filter by category
        if selectedCategory != "All" {
            covers = covers.filter { $0.category == selectedCategory }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            covers = covers.filter { 
                $0.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return covers
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.indicatorInactive)
                    
                    TextField("Search covers...", text: $searchText)
                        .foregroundColor(.white)
                        .tint(.brandBlue)
                }
                .padding()
                .background(Color.indicatorInactive.opacity(0.2))
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.bottom)
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(categories, id: \.self) { category in
                            CategoryChip(
                                title: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom)
                
                // Cover grid
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredCovers) { cover in
                            CoverImageCard(
                                cover: cover,
                                isSelected: selectedCover?.id == cover.id
                            ) {
                                selectedCover = cover
                                isPresented = false
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Choose Cover")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.backgroundPrimary.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Remove") {
                        selectedCover = nil
                        isPresented = false
                    }
                    .foregroundColor(.indicatorInactive)
                }
            }
        }
    }
}

// MARK: - Category Chip
fileprivate struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.brandBlue : Color.indicatorInactive.opacity(0.3))
                )
                .foregroundColor(isSelected ? .white : .indicatorInactive)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Cover Image Card
fileprivate struct CoverImageCard: View {
    let cover: CoverImage
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.indicatorInactive.opacity(0.2))
                        .frame(height: 120)
                        .overlay(
                            // Placeholder for actual image
                            Image(systemName: "photo")
                                .font(.system(size: 32))
                                .foregroundColor(.indicatorInactive)
                        )
                        .overlay(
                            // You would replace this with:
                            // Image(cover.imageName)
                            //     .resizable()
                            //     .aspectRatio(contentMode: .fill)
                            //     .clipped()
                            Text("IMG")
                                .font(.caption.bold())
                                .foregroundColor(.brandBlue)
                        )
                    
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.brandBlue, lineWidth: 3)
                        
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.brandBlue)
                                    .background(Circle().fill(Color.backgroundPrimary))
                                    .padding(8)
                            }
                            Spacer()
                        }
                    }
                }
                
                Text(cover.displayName)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
struct CoverImageSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        CoverImageSelectorView(
            isPresented: .constant(true),
            selectedCover: .constant(nil)
        )
        .preferredColorScheme(.dark)
    }
}
#endif