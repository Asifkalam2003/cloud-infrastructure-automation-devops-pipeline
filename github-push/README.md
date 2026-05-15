# GitHub Push Kit

Use this folder when you are ready to push the complete project to your GitHub account.

## Option 1: Manual Commands

From the project root:

```bash
cd "/Users/asifkalam/Documents/CD Pipeline"
git status
git add .
git commit -m "Add cloud infrastructure automation DevOps project"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
git push -u origin main
```

Replace:

- `YOUR_USERNAME` with your GitHub username.
- `YOUR_REPOSITORY` with the repository name you created on GitHub.

## Option 2: Helper Script

Run:

```bash
cd "/Users/asifkalam/Documents/CD Pipeline"
./github-push/push-to-github.sh https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
```

The script will:

1. Check the current Git status.
2. Add all project files.
3. Create a commit if there are staged changes.
4. Set the branch to `main`.
5. Add or update the `origin` remote.
6. Push the code to GitHub.

## Before Running

Create an empty GitHub repository first. Do not initialize it with a README, `.gitignore`, or license because this project already includes those files.

If GitHub asks for authentication, use either:

- GitHub CLI login: `gh auth login`
- A GitHub personal access token when prompted for your password
- SSH remote URL instead of HTTPS, for example `git@github.com:YOUR_USERNAME/YOUR_REPOSITORY.git`
