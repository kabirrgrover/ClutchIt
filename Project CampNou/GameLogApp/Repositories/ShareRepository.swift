//
//  FirestoreShareRepository.swift
//  CampNou
//
//  Repository for managing shared lists and share requests
//
import Foundation
import Combine
import FirebaseFirestore

protocol ShareRepository {
    var sharedWithMePublisher: AnyPublisher<[SharedList], Never> { get }
    var shareRequestsPublisher: AnyPublisher<[ShareRequest], Never> { get }
    
    func shareList(_ list: GameList, with friendId: String, friendName: String, 
                   permission: SharePermission, message: String?) async throws
    func acceptShareRequest(_ request: ShareRequest) async throws
    func declineShareRequest(_ request: ShareRequest) async throws
    func removeSharedList(_ sharedList: SharedList) async throws
}

final class FirestoreShareRepository: ShareRepository {
    private let db = Firestore.firestore()
    private let currentUserId: String
    
    // Publishers
    private let sharedWithMeSubject = CurrentValueSubject<[SharedList], Never>([])
    private let shareRequestsSubject = CurrentValueSubject<[ShareRequest], Never>([])
    
    // Listeners
    private var sharedWithMeListener: ListenerRegistration?
    private var shareRequestsListener: ListenerRegistration?
    
    var sharedWithMePublisher: AnyPublisher<[SharedList], Never> {
        sharedWithMeSubject.eraseToAnyPublisher()
    }
    
    var shareRequestsPublisher: AnyPublisher<[ShareRequest], Never> {
        shareRequestsSubject.eraseToAnyPublisher()
    }
    
    init(currentUserId: String) {
        self.currentUserId = currentUserId
        setupListeners()
    }
    
    deinit {
        sharedWithMeListener?.remove()
        shareRequestsListener?.remove()
    }
    
    // MARK: - Share List
    func shareList(_ list: GameList, with friendId: String, friendName: String,
                   permission: SharePermission, message: String?) async throws {
        
        // Create share request
        let request = ShareRequest(
            fromUserId: currentUserId,
            fromUserName: getCurrentUserName(),
            toUserId: friendId,
            listId: list.id.uuidString,
            listTitle: list.title,
            permission: permission,
            message: message
        )
        
        // Save to friend's share requests collection
        try await db.collection("users")
            .document(friendId)
            .collection("shareRequests")
            .addDocument(from: request)
        
        print("✅ Share request sent to \(friendName)")
    }
    
    // MARK: - Accept Share Request
    func acceptShareRequest(_ request: ShareRequest) async throws {
        // 1. Create shared list entry
        let sharedList = SharedList(
            originalListId: request.listId,
            ownerId: request.fromUserId,
            ownerName: request.fromUserName,
            sharedWithId: currentUserId,
            permission: request.permission,
            listSnapshot: try await fetchOriginalList(request.listId, ownerId: request.fromUserId)
        )
        
        // 2. Add to my shared lists
        try await db.collection("users")
            .document(currentUserId)
            .collection("sharedLists")
            .addDocument(from: sharedList)
        
        // 3. Update request status
        try await db.collection("users")
            .document(currentUserId)
            .collection("shareRequests")
            .document(request.id!)
            .updateData(["status": ShareRequestStatus.accepted.rawValue])
        
        print("✅ Share request accepted")
    }
    
    // MARK: - Decline Share Request
    func declineShareRequest(_ request: ShareRequest) async throws {
        try await db.collection("users")
            .document(currentUserId)
            .collection("shareRequests")
            .document(request.id!)
            .updateData(["status": ShareRequestStatus.declined.rawValue])
        
        print("✅ Share request declined")
    }
    
    // MARK: - Remove Shared List
    func removeSharedList(_ sharedList: SharedList) async throws {
        guard let id = sharedList.id else { return }
        
        try await db.collection("users")
            .document(currentUserId)
            .collection("sharedLists")
            .document(id)
            .delete()
        
        print("✅ Shared list removed")
    }
    
    // MARK: - Private Methods
    private func setupListeners() {
        // Listen for shared lists
        sharedWithMeListener = db.collection("users")
            .document(currentUserId)
            .collection("sharedLists")
            .order(by: "sharedAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                let lists = snapshot?.documents.compactMap {
                    try? $0.data(as: SharedList.self)
                } ?? []
                self?.sharedWithMeSubject.send(lists)
            }
        
        // Listen for share requests
        shareRequestsListener = db.collection("users")
            .document(currentUserId)
            .collection("shareRequests")
            .whereField("status", isEqualTo: ShareRequestStatus.pending.rawValue)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                let requests = snapshot?.documents.compactMap {
                    try? $0.data(as: ShareRequest.self)
                } ?? []
                self?.shareRequestsSubject.send(requests)
            }
    }
    
    private func fetchOriginalList(_ listId: String, ownerId: String) async throws -> GameList {
        let snapshot = try await db.collection("users")
            .document(ownerId)
            .collection("gameLists")
            .whereField("id", isEqualTo: listId)
            .getDocuments()
        
        guard let document = snapshot.documents.first else {
            throw NSError(domain: "ShareRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Original list not found"])
        }
        
        // Decode the GameList
        let data = try JSONEncoder().encode(document.data())
        return try JSONDecoder().decode(GameList.self, from: data)
    }
    
    private func getCurrentUserName() -> String {
        // You could get this from Auth.auth().currentUser?.displayName
        // or from your ProfileStore
        return Auth.auth().currentUser?.displayName ?? "Someone"
    }
}