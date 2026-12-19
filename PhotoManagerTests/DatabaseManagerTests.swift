import XCTest

final class DatabaseManagerTests: XCTestCase {
    private var tempDir: URL!
    private var db: DatabaseManager!
    private var rootId: Int64 = 0

    override func setUpWithError() throws {
        tempDir = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("PhotoManagerTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        db = DatabaseManager(databasePath: tempDir.appendingPathComponent("test.sqlite").path)
        rootId = try db.addRootDirectory(RootDirectory(path: "/Photos", name: "Photos"))
    }

    override func tearDownWithError() throws {
        db = nil
        try? FileManager.default.removeItem(at: tempDir)
    }

    func testAddAndListRootDirectories() throws {
        let roots = try db.getRootDirectories()
        XCTAssertEqual(roots.count, 1)
        XCTAssertEqual(roots.first?.id, rootId)
        XCTAssertEqual(roots.first?.path, "/Photos")
        XCTAssertEqual(roots.first?.name, "Photos")
        try db.deleteRootDirectory(rootId)
        XCTAssertTrue(try db.getRootDirectories().isEmpty)
    }

    func testAddPhotoRoundTrip() throws {
        let id = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "2020/a.jpg", hash: "h1", size: 1234))
        let listed = try db.getPhotosForDirectory(rootId)
        XCTAssertEqual(listed.count, 1)
        let photo = try XCTUnwrap(try db.getPhotoById(id))
        XCTAssertEqual(photo.fileHash, "h1")
        XCTAssertEqual(photo.fileSize, 1234)
        XCTAssertEqual(photo.relativePath, "2020/a.jpg")
        XCTAssertEqual(photo.fileName, "a.jpg")
        XCTAssertEqual(photo.exifCameraModel, "TestCam")
        XCTAssertEqual(photo.exifIso, 400)
        XCTAssertEqual(photo.exifShutterSpeed, "1/250")
        XCTAssertEqual(photo.imageWidth, 4000)
    }

    func testFindDuplicatesGroupsByHash() throws {
        _ = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "a/1.jpg", hash: "dup", size: 10))
        _ = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "b/2.jpg", hash: "dup", size: 10))
        _ = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "c/3.jpg", hash: "unique", size: 5))
        let groups = try db.findDuplicates()
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.fileHash, "dup")
        XCTAssertEqual(groups.first?.files.count, 2)
        XCTAssertEqual(groups.first?.totalSize, 20)
    }

    func testRatingAndColorTagUpdates() throws {
        let a = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "a.jpg", hash: "a"))
        let b = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "b.jpg", hash: "b"))
        try db.updatePhotoRating(a, rating: 4)
        try db.updatePhotoRating(b, rating: 99) // clamped to 5
        try db.updatePhotoColorTag(a, colorTag: "red")
        XCTAssertEqual(try db.getPhotoById(a)?.rating, 4)
        XCTAssertEqual(try db.getPhotoById(b)?.rating, 5)
        XCTAssertEqual(try db.getPhotosByRating(minRating: 5).map(\.id), [b])
        XCTAssertEqual(Set(try db.getPhotosByRating(minRating: 4).compactMap(\.id)), [a, b])
        XCTAssertEqual(try db.getPhotosByColorTag("red").map(\.id), [a])
        XCTAssertTrue(try db.getPhotosByColorTag("blue").isEmpty)
    }

    func testSearchPhotosByQueryAndMetadata() throws {
        let a = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "a.jpg", hash: "a"))
        _ = try db.addPhotoFile(makePhoto(rootId: rootId, relativePath: "b.jpg", hash: "b"))
        try db.updatePhotoMetadata(a, description: "sunset at the beach", tags: "vacation,family")
        XCTAssertEqual(try db.searchPhotos(query: "vacation").map(\.id), [a])
        XCTAssertEqual(try db.searchPhotos(query: "beach").map(\.id), [a])
        XCTAssertTrue(try db.searchPhotos(query: "nomatch").isEmpty)
        XCTAssertEqual(try db.searchPhotos(query: "b.jpg").count, 1)
    }

    func testDeletePhoto() throws {
        let id = try db.addPhotoFile(makePhoto(rootId: rootId))
        XCTAssertNotNil(try db.getPhotoById(id))
        try db.deletePhoto(id)
        XCTAssertNil(try db.getPhotoById(id))
    }
}
