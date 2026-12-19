import XCTest

final class DatabaseModelsTests: XCTestCase {
    func testPhotoFileEqualityAndHashUseFileHash() {
        let a = makePhoto(id: 1, relativePath: "x/a.jpg", hash: "same")
        let b = makePhoto(id: 2, relativePath: "y/b.jpg", hash: "same")
        let c = makePhoto(id: 1, relativePath: "x/a.jpg", hash: "other")
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.hashValue, b.hashValue)
        XCTAssertNotEqual(a, c)
        XCTAssertEqual(a.fullPath, "x/a.jpg")
    }

    func testRootDirectoryDefaults() {
        let root = RootDirectory(path: "/Photos", name: "Photos")
        XCTAssertTrue(root.isActive)
        XCTAssertNil(root.id)
        XCTAssertNil(root.lastScannedAt)
        XCTAssertNil(root.bookmarkData)
    }

    func testDuplicateGroupAndDirectoryInfo() {
        let files = [makePhoto(id: 1, hash: "h"), makePhoto(id: 2, hash: "h")]
        XCTAssertEqual(DuplicateGroup(fileHash: "h", files: files, totalSize: 200).duplicateCount, 2)
        let info = DirectoryDuplicateInfo(directoryPath: "d", fullPath: "/d", fileCount: 4, duplicateFileCount: 1,
                                          totalSize: 400, wastedSize: 100, files: files, rootDirectoryId: 1)
        XCTAssertEqual(info.duplicatePercentage, 25.0, accuracy: 0.001)
        let empty = DirectoryDuplicateInfo(directoryPath: "d", fullPath: "/d", fileCount: 0, duplicateFileCount: 0,
                                           totalSize: 0, wastedSize: 0, files: [], rootDirectoryId: 1)
        XCTAssertEqual(empty.duplicatePercentage, 0)
    }
}
