# Create the Florida Amphibious Drone repository

Run the script from the directory where you want the new project. It requires Bash, Git with `git init -b` support, and a configured commit identity. Keep the script alongside this repository's MIT license. The generated project inherits that file.

```bash
bash /path/to/init_florida_drone_repo.sh
```

This creates a local `FloridaAmphibiousDrone` directory with a first commit on `main`. It stops if the destination already exists. Inspect the commit with `git -C FloridaAmphibiousDrone show --stat`.

To create the remote during initialization, authenticate the GitHub CLI and choose **one** option on the first run.

- `--private` creates a private repository and pushes the first commit.
- `--public` publishes the first commit for anyone to see.

If publishing fails, inspect the local commit and remotes before retrying publication with the GitHub CLI. The initializer never reuses the directory.

Run `bash tests/test_init_florida.sh` from the source repository to exercise the local and publishing paths with a simulated GitHub CLI.
