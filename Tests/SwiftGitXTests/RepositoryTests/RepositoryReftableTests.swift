import Foundation
import SwiftGitX
import Testing

/// Repositories migrated with `git refs migrate --ref-format=reftable` (or created with
/// `git init --ref-format=reftable`) declare `extensions.refstorage = reftable`, which libgit2
/// before 2.0 refused to open.
@Suite("Repository - Reftable", .tags(.repository))
final class RepositoryReftableTests: SwiftGitXTest {
    @Test("Open and read a reftable repository", .enabled(if: RepositoryReftableTests.gitPath != nil))
    func openReftableRepository() throws {
        let directory = mockDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Self.git(["init", "--quiet", "--ref-format=reftable", "--initial-branch=main"], in: directory)
        try Self.git(["config", "user.name", "SwiftGitX Tests"], in: directory)
        try Self.git(["config", "user.email", "swiftgitx@tests.com"], in: directory)
        try "Hello\n".write(to: directory.appending(component: "file.txt"), atomically: true, encoding: .utf8)
        try Self.git(["add", "file.txt"], in: directory)
        try Self.git(["commit", "--quiet", "-m", "Initial commit"], in: directory)
        try Self.git(["branch", "feature"], in: directory)

        let config = try String(contentsOf: directory.appending(components: ".git", "config"), encoding: .utf8)
        #expect(config.contains("refstorage = reftable"))

        let repository = try Repository.open(at: directory)

        #expect(try repository.branch.current.name == "main")
        #expect(Set(repository.branch.local.map(\.name)) == ["main", "feature"])

        let commits = Array(try repository.log())
        #expect(commits.map(\.summary) == ["Initial commit"])

        try "Hello, reftable\n".write(
            to: directory.appending(component: "file.txt"), atomically: true, encoding: .utf8
        )
        let status = try repository.status()
        #expect(status.map(\.status) == [[.workingTreeModified]])

        let diff = try repository.diff(to: [.workingTree, .index])
        #expect(diff.changes.map(\.newFile.path) == ["file.txt"])
    }

    // MARK: - Helpers

    static let gitPath: String? = ["/usr/bin/git", "/opt/homebrew/bin/git", "/usr/local/bin/git"]
        .first { FileManager.default.isExecutableFile(atPath: $0) }

    private static func git(_ arguments: [String], in directory: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: try #require(gitPath))
        process.arguments = arguments
        process.currentDirectoryURL = directory
        try process.run()
        process.waitUntilExit()
        #expect(process.terminationStatus == 0, "git \(arguments.joined(separator: " ")) failed")
    }
}
