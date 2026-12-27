// SPDX-License-Identifier: GPL-3.0-only
//! Matches a CoreDevice process entry against an app executable.

/// True when `executable` (a path or `file://` URL) is exactly `<bundle>/<name>`,
/// so `PosterBoard.app/PosterBoard` never matches an extension or another daemon
/// that merely has a similar name.
pub fn is_executable(executable: &str, bundle_and_name: &str) -> bool {
    match executable.strip_suffix(bundle_and_name) {
        Some(prefix) => !bundle_and_name.is_empty() && prefix.ends_with('/'),
        None => false,
    }
}

#[cfg(test)]
mod tests {
    use super::is_executable;
    const POSTER_BOARD: &str = "PosterBoard.app/PosterBoard";

    #[test]
    fn matches_paths_and_file_urls() {
        assert!(is_executable("/Applications/PosterBoard.app/PosterBoard", POSTER_BOARD));
        assert!(is_executable("file:///Applications/PosterBoard.app/PosterBoard", POSTER_BOARD));
    }

    #[test]
    fn rejects_other_processes() {
        for other in [
            "/System/Library/ExtensionKit/Extensions/CollectionsPoster.appex/CollectionsPoster",
            "/Applications/NotPosterBoard.app/PosterBoard",
            "/Applications/PosterBoard.app/PosterBoardHelper",
            "",
        ] {
            assert!(!is_executable(other, POSTER_BOARD), "{other}");
        }
        assert!(!is_executable("/Applications/PosterBoard.app/", ""));
    }
}
