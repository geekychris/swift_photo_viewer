import Foundation

// Compiled into the test bundle together with the app's pure-logic sources.
func makePhoto(
    id: Int64? = nil,
    rootId: Int64 = 1,
    relativePath: String = "2020/a.jpg",
    hash: String = "hash-a",
    size: Int64 = 100,
    rating: Int = 0,
    colorTag: String? = nil,
    description: String? = nil,
    tags: String? = nil
) -> PhotoFile {
    let date = Date(timeIntervalSince1970: 1_600_000_000)
    return PhotoFile(
        id: id,
        rootDirectoryId: rootId,
        relativePath: relativePath,
        fileName: (relativePath as NSString).lastPathComponent,
        fileExtension: (relativePath as NSString).pathExtension,
        fileSize: size,
        fileHash: hash,
        createdAt: date,
        modifiedAt: date,
        exifDateTaken: date,
        exifCameraModel: "TestCam",
        exifLensModel: "TestLens",
        exifFocalLength: 35.0,
        exifAperture: 2.8,
        exifIso: 400,
        exifShutterSpeed: "1/250",
        imageWidth: 4000,
        imageHeight: 3000,
        hasThumbnail: false,
        thumbnailPath: nil,
        userDescription: description,
        userTags: tags,
        rating: rating,
        colorTag: colorTag
    )
}
