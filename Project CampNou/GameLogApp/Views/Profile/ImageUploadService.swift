//
//  ImageUploadService.swift
//  CampNou
//
//  Service for uploading and managing user profile images
//  Created: July 14, 2025
//

import UIKit
import FirebaseStorage
import FirebaseAuth

@MainActor
final class ImageUploadService {
    static let shared = ImageUploadService()
    private init() {}
    
    private let storage = Storage.storage()
    
    enum ImageUploadError: Error, LocalizedError {
        case noUser
        case compressionFailed
        case uploadFailed(String)
        case noDownloadURL
        
        var errorDescription: String? {
            switch self {
            case .noUser:
                return "No authenticated user found"
            case .compressionFailed:
                return "Failed to compress image"
            case .uploadFailed(let message):
                return "Upload failed: \(message)"
            case .noDownloadURL:
                return "Failed to get download URL"
            }
        }
    }
    
    /// Upload a profile image and return the download URL
    func uploadProfileImage(_ image: UIImage) async throws -> URL {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw ImageUploadError.noUser
        }
        
        // Compress image to JPEG with 80% quality
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw ImageUploadError.compressionFailed
        }
        
        // Create storage reference
        let imageRef = storage.reference()
            .child("profile_images")
            .child(userId)
            .child("\(UUID().uuidString).jpg")
        
        do {
            // Upload the image
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            
            _ = try await imageRef.putDataAsync(imageData, metadata: metadata)
            
            // Get download URL
            let downloadURL = try await imageRef.downloadURL()
            
            print("✅ Profile image uploaded successfully: \(downloadURL)")
            return downloadURL
            
        } catch {
            print("❌ Failed to upload profile image: \(error)")
            throw ImageUploadError.uploadFailed(error.localizedDescription)
        }
    }
    
    /// Delete a profile image from storage
    func deleteProfileImage(url: URL) async throws {
        let imageRef = storage.reference(forURL: url.absoluteString)
        try await imageRef.delete()
        print("✅ Profile image deleted successfully")
    }
    
    /// Resize image to a maximum size while maintaining aspect ratio
    func resizeImage(_ image: UIImage, maxSize: CGSize) -> UIImage {
        let size = image.size
        let aspectRatio = size.width / size.height
        
        var newSize: CGSize
        if aspectRatio > 1 {
            // Landscape
            newSize = CGSize(width: min(maxSize.width, size.width), 
                           height: min(maxSize.width / aspectRatio, size.height))
        } else {
            // Portrait or square
            newSize = CGSize(width: min(maxSize.height * aspectRatio, size.width), 
                           height: min(maxSize.height, size.height))
        }
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage ?? image
    }
}