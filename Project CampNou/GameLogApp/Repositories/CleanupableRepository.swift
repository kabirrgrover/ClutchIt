// Create a new file: CleanupableRepository.swift

import Foundation

/// Protocol for repositories that need cleanup when signing out
protocol CleanupableRepository {
    func cleanup()
}

// Now your repositories can conform to this protocol:

// In FirestoreSocialRepository.swift - add this line after the class declaration:
extension FirestoreSocialRepository: CleanupableRepository {}

// In FirestoreShareRepository.swift - add this line after the class declaration:  
extension FirestoreShareRepository: CleanupableRepository {}

// In FirestoreDiaryRepository.swift - add this line after the class declaration:
extension FirestoreDiaryRepository: CleanupableRepository {}

// In FirestoreListsRepository.swift - add this line after the class declaration:
extension FirestoreListsRepository: CleanupableRepository {}

// In FirestoreFollowRequestRepository.swift - add this line after the class declaration:
extension FirestoreFollowRequestRepository: CleanupableRepository {}