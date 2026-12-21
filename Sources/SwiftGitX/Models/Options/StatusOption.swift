import libgit2

/// Options for the status operation.
public struct StatusOption: OptionSet, Sendable {
    // MARK: - Properties

    public let rawValue: UInt32

    // MARK: - Initializers

    init(_ statusFlag: git_status_option_t) {
        rawValue = statusFlag.rawValue
    }

    init(_ renames: git_status_renames_t) {
        rawValue = renames.rawValue
    }

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public static let `default`: StatusOption = [.includeUntracked, .recurseUntrackedDirectories]

    // TODO: Add documentation considering the libgit2 documentation of git_status_opt_t

    public static let includeUntracked = StatusOption(GIT_STATUS_INCLUDE_UNTRACKED)

    public static let includeIgnored = StatusOption(GIT_STATUS_INCLUDE_IGNORED)

    public static let includeUnmodified = StatusOption(GIT_STATUS_INCLUDE_UNMODIFIED)

    public static let excludeSubmodules = StatusOption(GIT_STATUS_EXCLUDE_SUBMODULES)

    public static let recurseUntrackedDirectories = StatusOption(GIT_STATUS_RECURSE_UNTRACKED_DIRS)

    public static let disablePathSpecMatch = StatusOption(GIT_STATUS_DISABLE_PATHSPEC_MATCH)

    public static let recurseIgnoredDirectories = StatusOption(GIT_STATUS_RECURSE_IGNORED_DIRS)

    public static let renamesIndex = StatusOption(GIT_STATUS_RENAMES_HEAD_TO_INDEX)

    public static let renamesWorkingTree = StatusOption(GIT_STATUS_RENAMES_INDEX_TO_WORKDIR)

    public static let sortCaseSensitively = StatusOption(GIT_STATUS_SORT_CASE_SENSITIVELY)

    public static let sortCaseInsensitively = StatusOption(GIT_STATUS_SORT_CASE_INSENSITIVELY)

    public static let renamesFromRewrites = StatusOption(GIT_STATUS_RENAMES_FROM_REWRITES)

    public static let noRefresh = StatusOption(GIT_STATUS_NO_RELOAD_INDEX)

    /// libgit2 2.0 moved this out of the flags into `git_status_options.update_index`; the bit keeps
    /// its old 1.x value so existing callers are unaffected. `Repository.status` translates it.
    public static let updateIndex = StatusOption(rawValue: 1 << 13)

    /// Options that libgit2 2.0 no longer accepts in `git_status_options.flags`.
    static let nonFlagOptions: StatusOption = [.renamesIndex, .renamesWorkingTree, .updateIndex]

    public static let includeUnreadable = StatusOption(GIT_STATUS_INCLUDE_UNREADABLE)

    public static let includeUnreadableAsUntracked = StatusOption(GIT_STATUS_INCLUDE_UNREADABLE_AS_UNTRACKED)
}
