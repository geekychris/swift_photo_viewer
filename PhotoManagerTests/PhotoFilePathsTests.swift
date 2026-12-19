import XCTest

final class PhotoFilePathsTests: XCTestCase {
    private let roots = [
        RootDirectory(id: 1, path: "/Other", name: "Other"),
        RootDirectory(id: 2, path: "/Photos", name: "Photos"),
    ]

    func testAbsoluteFullPathJoinsRootAndRelative() {
        let photo = makePhoto(rootId: 2, relativePath: "2020/a.jpg")
        XCTAssertEqual(photo.getAbsoluteFullPath(rootDirectories: roots), "/Photos/2020/a.jpg")
    }

    func testAbsoluteDirectoryPathDropsFileName() {
        let photo = makePhoto(rootId: 2, relativePath: "2020/a.jpg")
        XCTAssertEqual(photo.getAbsoluteDirectoryPath(rootDirectories: roots), "/Photos/2020")
    }

    func testUnknownRootReturnsNil() {
        let photo = makePhoto(rootId: 99)
        XCTAssertNil(photo.getAbsoluteFullPath(rootDirectories: roots))
        XCTAssertNil(photo.getAbsoluteDirectoryPath(rootDirectories: roots))
    }

    func testRelativeRootPathReturnsNil() {
        let relativeRoots = [RootDirectory(id: 5, path: "Photos", name: "Photos")]
        let photo = makePhoto(rootId: 5)
        XCTAssertNil(photo.getAbsoluteFullPath(rootDirectories: relativeRoots))
        XCTAssertNil(photo.getAbsoluteDirectoryPath(rootDirectories: relativeRoots))
    }
}
